namespace route;

public sealed class Route
{
    public static CmdlineArgs.ServerCommandLineOptions? options;
    public static Func<HttpContext, Task>? HttpCallback;
    public static Func<HttpContext, Task>? GrpcCallback;
    public static Func<HttpContext, Task>? MetricsCallback;
    public static volatile bool IsShuttingDown = false;

    // [ThreadStatic]
    public static Int64 MaxConcurrentRequestPerCore = 0;

    internal static async Task PingPongAsync(HttpContext ctx, int port)
    {
        if (IsShuttingDown)
        {
            ctx.Response.StatusCode = 404;
            return;
        }
        ctx.Response.StatusCode = 200;
        var addr = ctx.Connection.LocalIpAddress;
        var localIp = addr == null ? "unknown"
            : addr.IsIPv4MappedToIPv6 ? addr.MapToIPv4().ToString()
            : addr.ToString();
        // 服务器返回自己的 ip:port，那么就算没有 headless service，客户端也可以通过多个 tcp 连接来探测到多个后端，并且做到负载均衡
        await ctx.Response.Body.WriteAsync(
            System.Text.Encoding.UTF8.GetBytes($"{localIp}:{port}"));
    }

    public static async Task CallbackAsync(HttpContext ctx)
    {
        // arm64 + thread local，会导致抛出异常
        Interlocked.Increment(ref MaxConcurrentRequestPerCore);  // System.DataMisalignedException: A datatype misalignment was detected in a load or store instruction.
        // MaxConcurrentRequestPerCore++;
        try
        {
            if (options!.Cores.HasValue && options!.MaxConcurrentRequestPerCore.HasValue)
            {
                // 当配置了最大的核数
                // 也配置了每个核的访问上限
                // 那么此处实现一个非常简单的过载保护功能
                if (MaxConcurrentRequestPerCore/options!.Cores.Value > options!.MaxConcurrentRequestPerCore.Value)
                {
                    ctx.Response.StatusCode = 503;
                    await ctx.Request.Body.CopyToAsync(Stream.Null, ctx.RequestAborted);  // 消耗掉 body，允许连接复用
                    return;
                }
            }
            if (ctx.Connection.LocalPort == options!.Http1Port)
            {
                // http1
                switch (ctx.Request.Path)
                {
                    case "/metrics":
                        //await SnapshotMetricExporter.Singleton!.HandleMetricsAsync(ctx);
                        await MetricsCallback!(ctx);
                        break;
                    case "/healthz":
                        ctx.Response.StatusCode = 200;
                        await ctx.Response.Body.WriteAsync("OK"u8.ToArray());
                        break;
                    case "/ready":
                        ctx.Response.StatusCode = 200;
                        await ctx.Response.Body.WriteAsync("OK"u8.ToArray());
                        break;
                    case "/ping":
                        await PingPongAsync(ctx, options!.Http1Port!);
                        break;
                    default:
                        await HttpCallback!(ctx);
                        break;
                }
            }
            else if (options.Http2Port.HasValue && ctx.Connection.LocalPort == options.Http2Port)
            {
                // http 2
                switch (ctx.Request.Path)
                {
                    case "/ping":
                        await PingPongAsync(ctx, options!.Http2Port.Value);
                        break;
                    default:
                        await HttpCallback!(ctx);
                        break;
                }
            }
            else if (options.GrpcPort.HasValue && ctx.Connection.LocalPort == options.GrpcPort)
            {
                // grpc
                switch (ctx.Request.Path)
                {
                    case "/ping":
                        await PingPongAsync(ctx, options!.GrpcPort.Value);
                        break;
                    default:
                        await GrpcCallback!(ctx);
                        break;
                }
            }
        }
        finally
        {
            Interlocked.Decrement(ref MaxConcurrentRequestPerCore);  // System.DataMisalignedException
            // MaxConcurrentRequestPerCore--;
        }
    }
}
