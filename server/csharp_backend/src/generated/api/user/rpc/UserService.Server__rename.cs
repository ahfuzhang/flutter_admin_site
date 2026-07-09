#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.User.Rpc;

using System.Diagnostics;
using System.Runtime.CompilerServices;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.ConsoleLogger;
using QiWa.KestrelWrap;
using QiWa.Metrics;

using Generated.CSharpBackend.API.V1.User;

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

// todo: 支持多个 service
public class UserServiceCounters : QiWa.Metrics.IMetricFormatter
{

    public APICounters AddUser = new APICounters("UserService", "AddUser");
    public APICounters ListUser = new APICounters("UserService", "ListUser");
    public APICounters ModifyUser = new APICounters("UserService", "ModifyUser");
    public APICounters RemoveUser = new APICounters("UserService", "RemoveUser");

    public void ToPrometheusText(ref RentedBuffer buf)
    {
        AddUser.ToPrometheusText(ref buf);
        ListUser.ToPrometheusText(ref buf);
        ModifyUser.ToPrometheusText(ref buf);
        RemoveUser.ToPrometheusText(ref buf);
    }

    public void Sum(UserServiceCounters dst)
    {
        AddUser.Sum(dst.AddUser);
        ListUser.Sum(dst.ListUser);
        ModifyUser.Sum(dst.ModifyUser);
        RemoveUser.Sum(dst.RemoveUser);
    }
}

public partial class UserService // 这里是 service 的名字
{
    internal static readonly DefaultObjectPool<AddUserContext> AddUserContextPool = new DefaultObjectPool<AddUserContext>(
        new ContextObjectPolicy<AddUserContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ListUserContext> ListUserContextPool = new DefaultObjectPool<ListUserContext>(
        new ContextObjectPolicy<ListUserContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ModifyUserContext> ModifyUserContextPool = new DefaultObjectPool<ModifyUserContext>(
        new ContextObjectPolicy<ModifyUserContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<RemoveUserContext> RemoveUserContextPool = new DefaultObjectPool<RemoveUserContext>(
        new ContextObjectPolicy<RemoveUserContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );

    // ThreadLocal
    internal static readonly ThreadLocal<UserServiceCounters> _threadLocal =
        new ThreadLocal<UserServiceCounters>(() => new UserServiceCounters(), trackAllValues: true);
    public static UserServiceCounters Counters => _threadLocal.Value!;

    public static UserServiceCounters SumCounters(UserServiceCounters? dst)
    {
        if (dst == null)
        {
            dst = new UserServiceCounters();
        }
        foreach (UserServiceCounters c in _threadLocal.Values)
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
    public static async Task<(byte[]?, Error)> AddUser(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.AddUser.RequestTotal);
        AddUserContext ctx = AddUserContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            AddUserContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<AddUserContext, ReadonlyAddUserRequest>(
            context,
            ctx,
            Counters.AddUser,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyAddUserRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<AddUserResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ListUser(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ListUser.RequestTotal);
        ListUserContext ctx = ListUserContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ListUserContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ListUserContext, ReadonlyListUserRequest>(
            context,
            ctx,
            Counters.ListUser,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyListUserRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ListUserResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ModifyUser(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ModifyUser.RequestTotal);
        ModifyUserContext ctx = ModifyUserContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ModifyUserContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ModifyUserContext, ReadonlyModifyUserRequest>(
            context,
            ctx,
            Counters.ModifyUser,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyModifyUserRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ModifyUserResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> RemoveUser(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.RemoveUser.RequestTotal);
        RemoveUserContext ctx = RemoveUserContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            RemoveUserContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<RemoveUserContext, ReadonlyRemoveUserRequest>(
            context,
            ctx,
            Counters.RemoveUser,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyRemoveUserRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<RemoveUserResponse>(ref ctx.Response);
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
        { "/UserService/AddUser", AddUser },
        { "/api/v1/add_user", AddUser },
        { "/UserService/ListUser", ListUser },
        { "/api/v1/list_user", ListUser },
        { "/UserService/ModifyUser", ModifyUser },
        { "/api/v1/modify_user", ModifyUser },
        { "/UserService/RemoveUser", RemoveUser },
        { "/api/v1/remove_user", RemoveUser },
    };

    public static string? PathPrefix;

    public static async Task<(byte[]?, Error)> Route(HttpContext context, string path)
    {
        switch (path)
        {
            case "/UserService/AddUser":
            case "/api/v1/add_user":
                return await AddUser(context);
            case "/UserService/ListUser":
            case "/api/v1/list_user":
                return await ListUser(context);
            case "/UserService/ModifyUser":
            case "/api/v1/modify_user":
                return await ModifyUser(context);
            case "/UserService/RemoveUser":
            case "/api/v1/remove_user":
                return await RemoveUser(context);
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
