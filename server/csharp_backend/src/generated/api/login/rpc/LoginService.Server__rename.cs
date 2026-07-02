#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Login.Rpc;

using System.Diagnostics;
using System.Runtime.CompilerServices;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.ConsoleLogger;
using QiWa.KestrelWrap;
using QiWa.Metrics;

using Generated.CSharpBackend.API.V1.Login;

public class APICounters : QiWa.Metrics.IMetricFormatter
{
    public APICounters(string service, string method)
    {
        _service = service;
        _method = method;
        Latency.MetricName = "api_latency_us";
        Latency.Labels = $"service=\"{service}\",method=\"{method}\"";
    }

    internal readonly string _service;
    internal readonly string _method;

    public UInt64 RequestTotal;
    public UInt64 DecodeErrorsTotal;
    public UInt64 ExceptionsTotal;
    public UInt64 LogicErrorsTotal;
    public UInt64 InternalErrorsTotal;
    public LatencyHistogram Latency;

    public void ToPrometheusText(ref RentedBuffer buf)
    {
        ToPrometheusTextForOne(ref buf, "http_request_total"u8, RequestTotal);
        ToPrometheusTextForError(ref buf, "decode"u8, DecodeErrorsTotal);
        ToPrometheusTextForError(ref buf, "exception"u8, ExceptionsTotal);
        ToPrometheusTextForError(ref buf, "logic error"u8, LogicErrorsTotal);
        ToPrometheusTextForError(ref buf, "internal error"u8, InternalErrorsTotal);
        Latency.ToPrometheusText(ref buf);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private void ToPrometheusTextForOne(ref RentedBuffer buf, ReadOnlySpan<byte> name, UInt64 value)
    {
        buf.Append(name);
        buf.Append("{service=\""u8);
        buf.Append(_service);
        buf.Append("\",method=\""u8);
        buf.Append(_method);
        buf.Append("\"} "u8);
        buf.Append(value);
        buf.Append((byte)'\n');
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private void ToPrometheusTextForError(ref RentedBuffer buf, ReadOnlySpan<byte> errType, UInt64 value)
    {
        buf.Append("errors_total{service=\""u8);
        buf.Append(_service);
        buf.Append("\",method=\""u8);
        buf.Append(_method);
        buf.Append("\",error_type=\""u8);
        buf.Append(errType);
        buf.Append("\"} "u8);
        buf.Append(value);
        buf.Append((byte)'\n');
    }

    public void Sum(APICounters dst)
    {
        Interlocked.Add(ref dst.RequestTotal, this.RequestTotal);
        Interlocked.Add(ref dst.DecodeErrorsTotal, this.DecodeErrorsTotal);
        Interlocked.Add(ref dst.ExceptionsTotal, this.ExceptionsTotal);
        Interlocked.Add(ref dst.LogicErrorsTotal, this.LogicErrorsTotal);
        Interlocked.Add(ref dst.InternalErrorsTotal, this.InternalErrorsTotal);
        Latency.Sum(ref dst.Latency);
    }
}

public class LoginServiceCounters : QiWa.Metrics.IMetricFormatter
{

    public APICounters GetGlobalConfigs = new APICounters("LoginService", "GetGlobalConfigs");
    public APICounters Login = new APICounters("LoginService", "Login");
    public APICounters Logout = new APICounters("LoginService", "Logout");

    public void ToPrometheusText(ref RentedBuffer buf)
    {
        GetGlobalConfigs.ToPrometheusText(ref buf);
        Login.ToPrometheusText(ref buf);
        Logout.ToPrometheusText(ref buf);
    }

    public void Sum(LoginServiceCounters dst)
    {
        GetGlobalConfigs.Sum(dst.GetGlobalConfigs);
        Login.Sum(dst.Login);
        Logout.Sum(dst.Logout);
    }
}

public partial class LoginService // 这里是 service 的名字
{
    internal static readonly DefaultObjectPool<GetGlobalConfigsContext> GetGlobalConfigsContextPool = new DefaultObjectPool<GetGlobalConfigsContext>(
        new ContextObjectPolicy<GetGlobalConfigsContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<LoginContext> LoginContextPool = new DefaultObjectPool<LoginContext>(
        new ContextObjectPolicy<LoginContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<LogoutContext> LogoutContextPool = new DefaultObjectPool<LogoutContext>(
        new ContextObjectPolicy<LogoutContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );

    // ThreadLocal
    internal static readonly ThreadLocal<LoginServiceCounters> _threadLocal =
        new ThreadLocal<LoginServiceCounters>(() => new LoginServiceCounters(), trackAllValues: true);
    public static LoginServiceCounters Counters => _threadLocal.Value!;

    public static LoginServiceCounters SumCounters(LoginServiceCounters? dst)
    {
        if (dst == null)
        {
            dst = new LoginServiceCounters();
        }
        foreach (LoginServiceCounters c in _threadLocal.Values)
        {
            c.Sum(dst);
        }
        return dst;
    }

    public static async ValueTask<(byte[]?, Error)> CallMethod<TMethodContext, TReadonlyMethodRequest>(
        HttpContext context,
        TMethodContext ctx,
        APICounters counters,
        Func<byte[], Error> decode,
        Func<(byte[]?, Error)> encode
        )
    where TMethodContext : ContextBase, QiWa.KestrelWrap.IRunnable
    where TReadonlyMethodRequest : struct
    {
        Error err = ctx.InitFromHttp(context);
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
            // 数据上报
            Interlocked.Increment(ref counters.InternalErrorsTotal);
            return (null, err);
        }
        // read http post body
        err = await ctx.ReadRequestAsync().ConfigureAwait(true);
        if (err.Err())
        {
            // 打日志
            ctx.L!.Warn(
                Field.Int64("error_code"u8, err.Code),
                Field.String("message"u8, err.Message)
            );
            // 数据上报
            // see: QiWa.KestrelWrap.Counters.ReadRequestErrorsTotal
            Interlocked.Increment(ref counters.InternalErrorsTotal);
            return (null, err);
        }
        // 解压缩
        byte[]? reqRequest;
        (reqRequest, err) = ctx.Decompress();
        if (err.Err())
        {
            // 打日志
            ctx.L!.Warn(
                Field.Int64("error_code"u8, err.Code),
                Field.String("message"u8, err.Message)
            );
            // 数据上报
            // see: QiWa.KestrelWrap.Counters.HttpInternalErrorsTotal
            Interlocked.Increment(ref counters.InternalErrorsTotal);
            return (null, err);
        }
        // 解码
        err = decode(reqRequest!);
        if (err.Err())
        {
            // 打日志
            ctx.L!.Warn(
                Field.Int64("error_code"u8, err.Code),
                Field.String("message"u8, err.Message)
            );
            // 数据上报
            // see: QiWa.KestrelWrap.Counters.HttpProtobufDecodeErrorsTotal
            // see: QiWa.KestrelWrap.Counters.HttpJsonDecodeErrorsTotal
            // see: QiWa.KestrelWrap.Counters.HttpUnknownFormatErrorsTotal
            Interlocked.Increment(ref counters.DecodeErrorsTotal);
            return (null, err);
        }
        // 调用业务
        try
        {
            long start = Stopwatch.GetTimestamp();
            err = await ctx.RunAsync().ConfigureAwait(true);
            counters.Latency.ReportLatency(start);
        }
        catch (Exception ex)
        {
            // 打日志
            ctx.L!.Warn(
                Field.Int64("error_code"u8, 65535),
                Field.String("message"u8, ex.Message),
                Field.String("stack_trace"u8, ex.StackTrace ?? "")
            );
            // 数据上报
            Interlocked.Increment(ref counters.ExceptionsTotal);
            context.Response.StatusCode = 500;
            return (null, Error.WithLoc(65535, "exception"));
        }
        if (err.Err())
        {
            // 打日志
            ctx.L!.Warn(
                Field.Int64("error_code"u8, err.Code),
                Field.String("message"u8, err.Message)
            );
            // 数据上报
            Interlocked.Increment(ref counters.LogicErrorsTotal);
            context.Response.StatusCode = 500;
            return (null, err);
        }
        byte[]? responseBytes;
        // 响应
        (responseBytes, err) = encode();
        if (err.Err())
        {
            // 打日志
            ctx.L!.Warn(
                Field.Int64("error_code"u8, err.Code),
                Field.String("message"u8, err.Message)
            );
            // 数据上报
            Interlocked.Increment(ref ContextBase.Counters.EncodeErrorsTotal);
            return (null, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> GetGlobalConfigs(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.GetGlobalConfigs.RequestTotal);
        GetGlobalConfigsContext ctx = GetGlobalConfigsContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            GetGlobalConfigsContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<GetGlobalConfigsContext, ReadonlyGetGlobalConfigsRequest>(
            context,
            ctx,
            Counters.GetGlobalConfigs,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyGetGlobalConfigsRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<GetGlobalConfigsResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> Login(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.Login.RequestTotal);
        LoginContext ctx = LoginContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            LoginContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<LoginContext, ReadonlyLoginRequest>(
            context,
            ctx,
            Counters.Login,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyLoginRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<LoginResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> Logout(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.Logout.RequestTotal);
        LogoutContext ctx = LogoutContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            LogoutContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<LogoutContext, ReadonlyLogoutRequest>(
            context,
            ctx,
            Counters.Logout,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyLogoutRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<LogoutResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }

    public static readonly Dictionary<string, Func<HttpContext, Task<(byte[]?, Error)>>> PathToMethodMap = new Dictionary<string, Func<HttpContext, Task<(byte[]?, Error)>>>()
    {
        { "/LoginService/GetGlobalConfigs", GetGlobalConfigs },
        { "/api/v1/get_global_configs", GetGlobalConfigs },
        { "/LoginService/Login", Login },
        { "/api/v1/login", Login },
        { "/LoginService/Logout", Logout },
        { "/api/v1/logout", Logout },
    };

    public static string? PathPrefix;

    public static async Task<(byte[]?, Error)> Route(HttpContext context, string path)
    {
        switch (path)
        {
            case "/LoginService/GetGlobalConfigs":
            case "/api/v1/get_global_configs":
                return await GetGlobalConfigs(context);
            case "/LoginService/Login":
            case "/api/v1/login":
                return await Login(context);
            case "/LoginService/Logout":
            case "/api/v1/logout":
                return await Logout(context);
            default:
                // 多个 service 的时候，直接连续调用多个 Route 函数。上层根据是否返回 404 来知道有没有命中路径
                return (null, new Error(code: 404, message:""));
        }
    }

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
        byte[]? responseBytes;
        string path = context.Request.Path;
        if (!string.IsNullOrEmpty(PathPrefix))
        {
            if (path.Equals(PathPrefix, StringComparison.Ordinal) ||
                path.StartsWith(PathPrefix + "/", StringComparison.Ordinal))
            {
                path = path.Substring(PathPrefix.Length);
                //ThreadLocalLogger.Current.Info(Field.String("path"u8, path));
            }
            else
            {
                context.Response.StatusCode = 404;
                Interlocked.Increment(ref ContextBase.Counters.HttpNotFoundErrorsTotal);
                return;
            }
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
        (responseBytes, err) = await Route(context, path);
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
