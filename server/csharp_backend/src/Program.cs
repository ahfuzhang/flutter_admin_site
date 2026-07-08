namespace CSharpBackend;

using CmdlineArgs;
using Metrics;
using Microsoft.AspNetCore.Connections;
using QiWa.DebugUtils;
//using Generated.CSharpBackend;
using CSharpBackend.Config;

/// <summary>
/// 程序入口，负责调用命令行配置、服务初始化、Kestrel 配置和 graceful shutdown。
/// 提示词意图：实现基于 Kestrel 的登录服务器，支持 http1/http2/grpc 多端口，mysql + redis 登录和 session 管理。
/// </summary>
internal static class Program
{
    /// <summary>
    /// 经典 Main 入口，只负责触发命令行解析并启动服务。
    /// </summary>
    public static async Task<int> Main(string[] args)
    {
        // 提示词意图：在服务启动最早期注册全局异常捕获，确保任何未处理异常都能被结构化日志记录并退出进程。
        GlobalExceptionHandler.Configure();
        return await ServerCommandLineOptions.InvokeAsync(args, RunServerAsync);
    }

    private static void InitLogger(ServerCommandLineOptions options)
    {
        var logLevelEnum = Logger.ParseLogLevel(options.LogLevel);
        var (logBufferLong, bufErr) = QiWa.StringUtils.Utils.ParseBufferSize(options.LogBufferSize);
        if (bufErr.Err())
        {
            Console.Error.WriteLine(bufErr.Message);
            Environment.Exit(1);
        }
        var logBufferBytes = (int)logBufferLong;
        var (tags, tagsErr) = Logger.ParseTags(options.LogGlobalTags);
        if (tagsErr.Err())
        {
            Console.Error.WriteLine(tagsErr.Message);
            Environment.Exit(1);
        }
        Logger.Init(
            level: logLevelEnum,
            flushIntervalMs: options.LogFlushIntervalMs,
            tags: tags,
            logBufferSize: logBufferBytes,
            jsonlineUrl: options.LogPushAddr ?? "");
    }

    /// <summary>
    /// 根据命令行配置启动登录服务并负责关闭前清理。
    /// </summary>
    private static async Task RunServerAsync(ServerCommandLineOptions options)
    {
        // 设置线程池最大线程数
        if (options.Cores.HasValue)
        {
            ThreadPool.SetMinThreads(options.Cores.Value, options.Cores.Value);
            ThreadPool.SetMaxThreads(options.Cores.Value, options.Cores.Value);
        }

        // 初始化日志库（来自 QiWa.ConsoleLogger）
        InitLogger(options);

        if (string.IsNullOrEmpty(options.ConfigFile))
        {
            Console.Error.WriteLine("must set config file");
            Environment.Exit(1);
        }
        var configErr = AppConfig.Load(options.ConfigFile);
        if (configErr.Err())
        {
            Console.Error.WriteLine(configErr.Message);
            Environment.Exit(1);
        }
        // 初始化数据库
        Error err1 = CSharpBackend.Global.MySqlDb.InitMysql();
        if (err1.Err())
        {
            Console.Error.WriteLine($"init mysql error:{err1.Code}, {err1.Message}");
            Environment.Exit(1);
        }
        var dsn = AppConfig.Configs.AddminSiteBackend.Mysql.Dsn;
        var limit = AppConfig.Configs.AddminSiteBackend.Mysql.Limit;
        err1 = await CSharpBackend.Global.DbPool.Init(dsn, (int)limit);
        if (err1.Err())
        {
            Console.Error.WriteLine($"init mysql pool error:{err1.Code}, {err1.Message}");
            Environment.Exit(1);
        }
        // 初始化 http
        var httpPathPrefix = AppConfig.Configs.AddminSiteBackend.Http.Path;
        if (!string.IsNullOrEmpty(httpPathPrefix))
        {
            // 指定一个公共前缀
            //Generated.CSharpBackend.API.V1.Login.Rpc.LoginService.PathPrefix = httpPathPrefix;
            route.MultiServicesWrapper.PathPrefix = httpPathPrefix;
        }

        // 构建 Kestrel Web 应用（端口监听、OpenTelemetry Metrics、路由注册）
        route.Route.options = options;
        //route.Route.HttpCallback = Generated.CSharpBackend.API.V1.Login.Rpc.LoginService.HttpCallback;
        route.Route.HttpCallback = route.MultiServicesWrapper.HttpCallback;
        if (options.GrpcPort.HasValue)
        {
            throw new Exception("not support grpc protocol this version");
            //route.Route.GrpcCallback = Generated.CSharpBackend.API.V1.Login.Rpc.LoginService.GrpcCallback;
        }
        var app = KestrelInit.Build(options, typeof(Program), route.Route.CallbackAsync, httpPathPrefix);
        // SnapshotMetricExporter.Singleton 在 KestrelInit.Build 内部 Init 之后才可用
        route.Route.MetricsCallback = SnapshotMetricExporter.Singleton!.HandleMetricsAsync;
        // 把输出 metrics 的方法注册进去
        // todo: 考虑单独一个文件，避免要注册的 counter 太多了
        SnapshotMetricExporter.Singleton!.AddCountersGenerator<QiWa.KestrelWrap.Counters>(QiWa.KestrelWrap.ContextBase.SumCounters);
        // 每个 service 都要注册一次
        SnapshotMetricExporter.Singleton!.AddCountersGenerator<Generated.CSharpBackend.API.V1.Login.Rpc.LoginServiceCounters>(Generated.CSharpBackend.API.V1.Login.Rpc.LoginService.SumCounters);
        SnapshotMetricExporter.Singleton!.AddCountersGenerator<Generated.CSharpBackend.API.V1.Menu.Rpc.MenuServiceCounters>(Generated.CSharpBackend.API.V1.Menu.Rpc.MenuService.SumCounters);

        // WebApplication 内置的 ConsoleLifetime 统一处理 Ctrl+C(SIGINT)、
        // SIGQUIT 和 SIGTERM，并通过 ApplicationStopping 触发 graceful shutdown。
        // 不再额外注册 Console.CancelKeyPress/PosixSignalRegistration，避免两套
        // 信号处理与两套 cancellation state 之间发生竞态。
        route.Route.IsShuttingDown = false;
        app.Lifetime.ApplicationStopping.Register(() =>
        {
            route.Route.IsShuttingDown = true;
        });
        app.Lifetime.ApplicationStarted.Register(() =>
        {
            ThreadLocalLogger.Current.Info(
                Field.String("event"u8, "server_started"),
                Field.Int64("http1_port"u8, options.Http1Port)
            );
        });

        var exitBecauseAddressIsInUse = false;
        try
        {
            // RunAsync 等待 Host lifetime 的关闭信号，随后调用 StopAsync，
            // 等待 Kestrel 完成在途请求，并最终释放 WebApplication。
            await app.RunAsync();
        }
        catch (Exception ex) when (IsAddressInUseException(ex))
        {
            Console.Error.WriteLine($"server startup failed: {ex.Message}");
            exitBecauseAddressIsInUse = true;
        }
        finally
        {
            // 启动失败时 ApplicationStopping 可能不会触发，仍需进入清理路径。
            route.Route.IsShuttingDown = true;
            Shutdown(options);
        }

        if (exitBecauseAddressIsInUse)
        {
            Environment.Exit(1);
        }
    }

    private static bool IsAddressInUseException(Exception exception)
    {
        for (Exception? current = exception; current != null; current = current.InnerException)
        {
            if (current is AddressInUseException)
            {
                return true;
            }
        }
        return false;
    }

    private static void Shutdown(ServerCommandLineOptions options)
    {
        ThreadLocalLogger.Current.Info(
            Field.String("event"u8, "server_shutdown"),
            Field.Int64("http1_port"u8, options.Http1Port)
        );
        Logger.Shutdown();
    }
}
