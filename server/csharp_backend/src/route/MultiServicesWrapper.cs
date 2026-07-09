namespace route;

using QiWa.KestrelWrap;

// 当存在多个 service 的时候，在这个类中，把请求先 route 到多个 service 中去

public sealed class MultiServicesWrapper
{
    public static string? PathPrefix;

    public static readonly Func<HttpContext, string, Task<(byte[]?, Error)>>[] routes = [
        // todo: 未来要提升这里遍历的性能
        Generated.CSharpBackend.API.V1.Login.Rpc.LoginService.Route,
        Generated.CSharpBackend.API.V1.User.Rpc.UserService.Route,
        Generated.CSharpBackend.API.V1.Menu.Rpc.MenuService.Route,
        Generated.CSharpBackend.API.V1.DataSource.Rpc.DataSourceService.Route,
        Generated.CSharpBackend.API.V1.DataSourceView.Rpc.DataSourceViewService.Route,
    ];

    // 当只有一个 service 的时候，直接调用这个函数
    // 当有多个 service 的时候，复制这个函数，把对 Route 函数的调用逻辑修改为循环
    public static async Task HttpCallback(HttpContext context)
    {
        long startTimer = Stopwatch.GetTimestamp();
        using var defer = new QiWa.Helper.ScopeGuard(() =>
        {
            ContextBase.Counters.Latency.ReportLatency(startTimer);
            //上报处理时间
        });
        Interlocked.Increment(ref ContextBase.Counters.HttpRequestTotal);
        // 判断请求路径
        byte[]? responseBytes = null;
        string path = context.Request.Path;
        if (!string.IsNullOrEmpty(PathPrefix))
        {
            if (!path.StartsWith(PathPrefix + "/", StringComparison.Ordinal))
            {
                context.Response.StatusCode = 404;
                Interlocked.Increment(ref ContextBase.Counters.HttpNotFoundErrorsTotal);
                return;
            }
            path = path.Substring(PathPrefix.Length);
        }
        Error err = ContextBase.Validate(context);
        if (err.Err())
        {
            // 打日志
            ThreadLocalLogger.Current.Warn(
                Field.String("path"u8, context.Request.Path.Value ?? ""),
                Field.String("method"u8, context.Request.Method),
                Field.String("protocol"u8, context.Request.Protocol),
                Field.String("ContentType"u8, context.Request.ContentType ?? ""),
                Field.String(
                    (context.Request.HttpContext.Connection.RemoteIpAddress?.AddressFamily == System.Net.Sockets.AddressFamily.InterNetworkV6)
                        ? "client_ipv6"u8 : "client_ipv4"u8,
                    context.Request.HttpContext.Connection.RemoteIpAddress?.ToString() ?? ""),
                Field.Int64("error_code"u8, err.Code),
                Field.String("message"u8, err.Message)
            );
            // metrics 上报
            Interlocked.Increment(ref ContextBase.Counters.HttpBadRequestTotal);
            return;
        }
        ThreadLocalLogger.Current.Info(
            Field.String("path"u8, path),
            Field.String("http_path"u8, context.Request.Path)
        );
        if (routes == null || routes.Length == 0)
        {
            throw new Exception("developer must add Route funcs");
        }
        // 遍历每个 service 的路由表. 此处的性能近似于所有 path 数量的 log2N
        foreach (var route in routes)
        {
            (responseBytes, err) = await route(context, path);
            if (err.Err() && err.Code == 404)
            {
                continue;
            }
            break;
        }
        if (err.Err())
        {
            if (err.Code == 404)
            {
                context.Response.StatusCode = 404;
                Interlocked.Increment(ref ContextBase.Counters.HttpNotFoundErrorsTotal);
            }
            return;
        }

        // 输出
        context.Response.StatusCode = 200;
        try
        {
            // ??? 网络发送的时间，是否需要记录
            await context.Response.Body.WriteAsync(responseBytes, context.RequestAborted).ConfigureAwait(false);
        }
        catch (OperationCanceledException ex)
        {
            ThreadLocalLogger.Current.Warn(
                Field.String("path"u8, context.Request.Path.Value ?? ""),
                Field.String("method"u8, context.Request.Method),
                Field.String("protocol"u8, context.Request.Protocol),
                Field.String(
                    (context.Request.HttpContext.Connection.RemoteIpAddress?.AddressFamily == System.Net.Sockets.AddressFamily.InterNetworkV6)
                        ? "client_ipv6"u8 : "client_ipv4"u8,
                    context.Request.HttpContext.Connection.RemoteIpAddress?.ToString() ?? ""),
                Field.Int64("error_code"u8, 65535),
                Field.String("message"u8, ex.Message),
                Field.String("exception"u8, "OperationCanceledException")
            );
            Interlocked.Increment(ref ContextBase.Counters.SendErrorsTotal);
            return;
        }
        // todo: 拦截器调用
    }
}
