namespace CSharpBackend;

using System.Collections.Concurrent;
using System.Reflection;
using CmdlineArgs;
using Metrics;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.AspNetCore.Server.Kestrel.Core;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.FileProviders;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Primitives;

/// <summary>
/// 负责构建并配置 Kestrel WebApplication，包括端口监听、OpenTelemetry Metrics 和路由注册。
/// </summary>
internal static class KestrelInit
{
    private const string FlutterWebResourcePrefix = "flutter_web/";

    /// <summary>
    /// 构建并配置 WebApplication。
    /// </summary>
    /// <param name="http1Port">HTTP/1.1 监听端口（必须）。</param>
    /// <param name="http2Port">HTTP/2 监听端口（可选）。</param>
    /// <param name="grpcPort">gRPC 监听端口（可选，基于 HTTP/2）。</param>
    /// <param name="callback">Task HandleAsync(HttpContext context)</param>
    /// <returns>已注册路由、尚未启动的 WebApplication 实例。</returns>
    public static WebApplication Build(ServerCommandLineOptions options, System.Type res, Func<HttpContext, Task> callback, string? staticFilePathPrefix = null)
    {
        var builder = WebApplication.CreateBuilder();

        // 关闭 ASP.NET Core 内置日志，避免干扰自定义日志库；启用 JSON 格式控制台输出
        builder.Services.AddLogging(logging =>
        {
            logging.ClearProviders();
            logging.SetMinimumLevel(Microsoft.Extensions.Logging.LogLevel.Warning);
            logging.AddJsonConsole(options =>
            {
                options.JsonWriterOptions = new System.Text.Json.JsonWriterOptions
                {
                    Indented = false,
                };
            });
        });

        // 配置监听端口
        builder.WebHost.ConfigureKestrel(kestrelOptions =>
        {
            // HTTP/1.1 端口（必须）
            kestrelOptions.ListenAnyIP(
                options.Http1Port,
                listenOptions => listenOptions.Protocols = HttpProtocols.Http1);
            Console.WriteLine($"listen http1 port {options.Http1Port}");

            // HTTP/2 端口（可选）
            if (options.Http2Port.HasValue)
            {
                kestrelOptions.ListenAnyIP(
                    options.Http2Port.Value,
                    listenOptions => listenOptions.Protocols = HttpProtocols.Http2);
                kestrelOptions.Limits.Http2.MaxStreamsPerConnection = 200;
                // todo: 这里的 200 做成可配置的
                Console.WriteLine($"listen http2 port {options.Http2Port.Value}");
            }

            // gRPC 端口（可选，gRPC 基于 HTTP/2）
            if (options.GrpcPort.HasValue)
            {
                kestrelOptions.ListenAnyIP(
                    options.GrpcPort.Value,
                    listenOptions => listenOptions.Protocols = HttpProtocols.Http2);
                Console.WriteLine($"listen grpc port {options.GrpcPort.Value}");
            }
        });

        // 配置响应压缩：对 Prometheus metrics 的两种内容类型启用 gzip
        builder.Services.AddResponseCompression(opts =>
        {
            opts.EnableForHttps = false;
            opts.Providers.Add<GzipCompressionProvider>();
            opts.MimeTypes = new[]
            {
                "text/plain",
                "application/openmetrics-text",
            };
        });
        builder.Services.Configure<GzipCompressionProviderOptions>(opts =>
        {
            opts.Level = System.IO.Compression.CompressionLevel.Fastest;
        });

        // 配置 OpenTelemetry Metrics（含 Kestrel/Runtime 指标上报）
        var err = SnapshotMetricExporter.Init(
            builder,
            exportIntervalMilliseconds: options.MetricIntervalMs,
            pushAddr: options.MetricPushAddr ?? ""
        );
        if (err.Err())
        {
            Console.WriteLine($"metrics init fail: code={err.Code}, message={err.Message}");
            Environment.Exit(-1);
        }

        var app = builder.Build();

        // 启用响应压缩中间件（需在静态文件和路由之前）
        app.UseResponseCompression();

        UseFlutterWebStaticFiles(app, options, res.Assembly, staticFilePathPrefix);

        // 必须显式调用，避免 macOS 下 WebApplication 自动插入时机偏后，
        // 导致 fallback 中间件里 ctx.GetEndpoint() 始终为 null，/healthz 返回 404。
        app.UseRouting();

        // 注册路由
        // /metrics - 自定义 Prometheus 格式输出，由 SnapshotMetricExporter 定期刷新
        //app.MapGet("/metrics", SnapshotMetricExporter.Singleton!.HandleMetricsAsync);

        // MapWhen, 精确的根据端口过滤
        // app.MapWhen(
        //     predicate: ctx => 
        //     {
        //         return ctx.Request.Path == "/metrcs"
        //            && ctx.Connection.LocalPort == options.Http1Port;
        //     },
        //     configuration: branch =>
        //     {
        //         branch.Run(async ctx =>
        //         {
        //             ctx.Response.ContentType = "text/plain";
        //             await SnapshotMetricExporter.Singleton!.HandleMetricsAsync(ctx);
        //         });
        //     }
        // );

        // todo: 配合内部逻辑，做得更复杂
        //app.MapGet("/healthz", () => "OK");
        // /ready - k8s 就绪检查
        //app.MapGet("/ready", () => "OK");

        // if (options.WithCpuProfiling)
        // {
        //     if (TraceMe.SupportsInProcessSpeedscope)
        //     {
        //         TraceMe.ConfigureSpeedscope(app, res);
        //     }

        //     var generatedArtifacts = new ConcurrentDictionary<string, TraceMe.TraceArtifact>(StringComparer.Ordinal);
        //     TraceMe.MapTraceMe(app, generatedArtifacts);
        //     TraceMe.MapTraceDownloads(app, generatedArtifacts);
        //     Console.WriteLine(
        //         TraceMe.SupportsInProcessSpeedscope
        //             ? "visit /traceme?seconds=30 will collect cpu profile"
        //             : "visit /traceme?seconds=30 will collect a .nettrace file (Native AOT safe mode)");
        // }

        // if (grpcPort.HasValue)
        // {
        //     // todo: 使用全局的拦截器
        //     //app.MapGrpcService<EchoService>().RequireHost($"*:{grpcPort.Value}");
        // }

        // MapFallback(Delegate) 在 AOT 下会触发 IL2026/IL3050/RDG002。
        // 改用 RequestDelegate 中间件：路由已匹配时继续，否则交给 callback 兜底。
        //app.Use(next => ctx => ctx.GetEndpoint() != null ? next(ctx) : callback(ctx));

        app.MapFallback(callback);

        return app;
    }

    private static void UseFlutterWebStaticFiles(WebApplication app, ServerCommandLineOptions options, Assembly resourceAssembly, string? staticFilePathPrefix)
    {
        if (resourceAssembly.GetManifestResourceInfo($"{FlutterWebResourcePrefix}index.html") == null)
        {
            Console.WriteLine($"embedded flutter web static files not found: {resourceAssembly.GetName().Name}/{FlutterWebResourcePrefix}");
            return;
        }

        var requestPath = NormalizeStaticFilePathPrefix(staticFilePathPrefix);
        var fileProvider = new EmbeddedFlutterWebFileProvider(resourceAssembly, FlutterWebResourcePrefix);
        var mountPath = requestPath.HasValue ? requestPath.Value! : "/";
        Console.WriteLine($"serve embedded flutter web static files: {resourceAssembly.GetName().Name}/{FlutterWebResourcePrefix} -> {mountPath}");

        app.UseWhen(
            ctx => IsStaticFilePort(ctx, options) && IsStaticFileMethod(ctx) && IsUnderStaticFilePrefix(ctx.Request.Path, requestPath),
            branch =>
            {
                branch.Use((ctx, next) =>
                {
                    if (IsStaticFilePrefixRoot(ctx.Request.Path, requestPath))
                    {
                        ctx.Request.Path = new PathString(requestPath.HasValue
                            ? $"{requestPath.Value}/index.html"
                            : "/index.html");
                    }
                    return next(ctx);
                });

                branch.UseDefaultFiles(new DefaultFilesOptions
                {
                    FileProvider = fileProvider,
                    RequestPath = requestPath,
                });
                branch.UseStaticFiles(new StaticFileOptions
                {
                    FileProvider = fileProvider,
                    RequestPath = requestPath,
                });
            });
    }

    private static PathString NormalizeStaticFilePathPrefix(string? staticFilePathPrefix)
    {
        if (string.IsNullOrWhiteSpace(staticFilePathPrefix) || staticFilePathPrefix == "/")
        {
            return PathString.Empty;
        }

        var prefix = staticFilePathPrefix.Trim();
        if (!prefix.StartsWith('/'))
        {
            prefix = "/" + prefix;
        }
        return new PathString(prefix.TrimEnd('/'));
    }

    private static bool IsStaticFilePort(HttpContext ctx, ServerCommandLineOptions options)
    {
        if (ctx.Connection.LocalPort == options.Http1Port)
        {
            return true;
        }
        return options.Http2Port.HasValue && ctx.Connection.LocalPort == options.Http2Port.Value;
    }

    private static bool IsStaticFileMethod(HttpContext ctx)
    {
        return HttpMethods.IsGet(ctx.Request.Method) || HttpMethods.IsHead(ctx.Request.Method);
    }

    private static bool IsUnderStaticFilePrefix(PathString requestPath, PathString requestPathPrefix)
    {
        return !requestPathPrefix.HasValue || requestPath.StartsWithSegments(requestPathPrefix);
    }

    private static bool IsStaticFilePrefixRoot(PathString requestPath, PathString requestPathPrefix)
    {
        if (!requestPathPrefix.HasValue)
        {
            return requestPath == "/" || !requestPath.HasValue;
        }
        if (requestPath.Equals(requestPathPrefix, StringComparison.OrdinalIgnoreCase))
        {
            return true;
        }

        var prefixWithSlash = requestPathPrefix.Value!.EndsWith('/')
            ? requestPathPrefix.Value
            : requestPathPrefix.Value + "/";
        return requestPath.Equals(new PathString(prefixWithSlash), StringComparison.OrdinalIgnoreCase);
    }

    private sealed class EmbeddedFlutterWebFileProvider : IFileProvider
    {
        private readonly Assembly assembly;
        private readonly string resourcePrefix;
        private readonly DateTimeOffset lastModified;

        public EmbeddedFlutterWebFileProvider(Assembly assembly, string resourcePrefix)
        {
            this.assembly = assembly;
            this.resourcePrefix = resourcePrefix;
            lastModified = GetAssemblyLastModified(assembly);
        }

        public IDirectoryContents GetDirectoryContents(string subpath)
        {
            return NotFoundDirectoryContents.Singleton;
        }

        public IFileInfo GetFileInfo(string subpath)
        {
            var resourceName = GetResourceName(subpath);
            if (resourceName == null || assembly.GetManifestResourceInfo(resourceName) == null)
            {
                return new NotFoundFileInfo(Path.GetFileName(subpath));
            }

            return new EmbeddedFlutterWebFileInfo(assembly, resourceName, Path.GetFileName(subpath), lastModified);
        }

        public IChangeToken Watch(string filter)
        {
            return NullChangeToken.Singleton;
        }

        private string? GetResourceName(string subpath)
        {
            if (string.IsNullOrWhiteSpace(subpath))
            {
                return null;
            }

            var relativePath = subpath.Replace('\\', '/').TrimStart('/');
            if (relativePath.Length == 0 || relativePath.Contains("..", StringComparison.Ordinal))
            {
                return null;
            }

            return resourcePrefix + relativePath;
        }

        private static DateTimeOffset GetAssemblyLastModified(Assembly assembly)
        {
            var location = assembly.Location;
            if (!string.IsNullOrEmpty(location) && File.Exists(location))
            {
                return File.GetLastWriteTimeUtc(location);
            }
            return DateTimeOffset.UtcNow;
        }
    }

    private sealed class EmbeddedFlutterWebFileInfo : IFileInfo
    {
        private readonly Assembly assembly;
        private readonly string resourceName;

        public EmbeddedFlutterWebFileInfo(Assembly assembly, string resourceName, string name, DateTimeOffset lastModified)
        {
            this.assembly = assembly;
            this.resourceName = resourceName;
            Name = name;
            LastModified = lastModified;
            Length = GetLength();
        }

        public bool Exists => true;

        public long Length { get; }

        public string? PhysicalPath => null;

        public string Name { get; }

        public DateTimeOffset LastModified { get; }

        public bool IsDirectory => false;

        public Stream CreateReadStream()
        {
            var stream = assembly.GetManifestResourceStream(resourceName);
            if (stream == null)
            {
                throw new FileNotFoundException($"embedded resource not found: {resourceName}", resourceName);
            }
            return stream;
        }

        private long GetLength()
        {
            using var stream = CreateReadStream();
            return stream.Length;
        }
    }
}
