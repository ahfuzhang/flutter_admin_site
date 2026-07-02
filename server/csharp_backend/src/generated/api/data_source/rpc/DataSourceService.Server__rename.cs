#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSource.Rpc;

using System.Diagnostics;
using System.Runtime.CompilerServices;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.ConsoleLogger;
using QiWa.KestrelWrap;
using QiWa.Metrics;

using Generated.CSharpBackend.API.V1.DataSource;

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

public class DataSourceServiceCounters : QiWa.Metrics.IMetricFormatter
{

    public APICounters AddDataSource = new APICounters("DataSourceService", "AddDataSource");
    public APICounters ListDataSource = new APICounters("DataSourceService", "ListDataSource");
    public APICounters ModifyDataSource = new APICounters("DataSourceService", "ModifyDataSource");
    public APICounters RemoveDataSource = new APICounters("DataSourceService", "RemoveDataSource");
    public APICounters TestDataSource = new APICounters("DataSourceService", "TestDataSource");

    public void ToPrometheusText(ref RentedBuffer buf)
    {
        AddDataSource.ToPrometheusText(ref buf);
        ListDataSource.ToPrometheusText(ref buf);
        ModifyDataSource.ToPrometheusText(ref buf);
        RemoveDataSource.ToPrometheusText(ref buf);
        TestDataSource.ToPrometheusText(ref buf);
    }

    public void Sum(DataSourceServiceCounters dst)
    {
        AddDataSource.Sum(dst.AddDataSource);
        ListDataSource.Sum(dst.ListDataSource);
        ModifyDataSource.Sum(dst.ModifyDataSource);
        RemoveDataSource.Sum(dst.RemoveDataSource);
        TestDataSource.Sum(dst.TestDataSource);
    }
}

public partial class DataSourceService // 这里是 service 的名字
{
    internal static readonly DefaultObjectPool<AddDataSourceContext> AddDataSourceContextPool = new DefaultObjectPool<AddDataSourceContext>(
        new ContextObjectPolicy<AddDataSourceContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ListDataSourceContext> ListDataSourceContextPool = new DefaultObjectPool<ListDataSourceContext>(
        new ContextObjectPolicy<ListDataSourceContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ModifyDataSourceContext> ModifyDataSourceContextPool = new DefaultObjectPool<ModifyDataSourceContext>(
        new ContextObjectPolicy<ModifyDataSourceContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<RemoveDataSourceContext> RemoveDataSourceContextPool = new DefaultObjectPool<RemoveDataSourceContext>(
        new ContextObjectPolicy<RemoveDataSourceContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<TestDataSourceContext> TestDataSourceContextPool = new DefaultObjectPool<TestDataSourceContext>(
        new ContextObjectPolicy<TestDataSourceContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );

    // ThreadLocal
    internal static readonly ThreadLocal<DataSourceServiceCounters> _threadLocal =
        new ThreadLocal<DataSourceServiceCounters>(() => new DataSourceServiceCounters(), trackAllValues: true);
    public static DataSourceServiceCounters Counters => _threadLocal.Value!;

    public static DataSourceServiceCounters SumCounters(DataSourceServiceCounters? dst)
    {
        if (dst == null)
        {
            dst = new DataSourceServiceCounters();
        }
        foreach (DataSourceServiceCounters c in _threadLocal.Values)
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
    public static async Task<(byte[]?, Error)> AddDataSource(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.AddDataSource.RequestTotal);
        AddDataSourceContext ctx = AddDataSourceContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            AddDataSourceContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<AddDataSourceContext, ReadonlyAddDataSourceRequest>(
            context,
            ctx,
            Counters.AddDataSource,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyAddDataSourceRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<AddDataSourceResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ListDataSource(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ListDataSource.RequestTotal);
        ListDataSourceContext ctx = ListDataSourceContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ListDataSourceContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ListDataSourceContext, ReadonlyListDataSourceRequest>(
            context,
            ctx,
            Counters.ListDataSource,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyListDataSourceRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ListDataSourceResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ModifyDataSource(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ModifyDataSource.RequestTotal);
        ModifyDataSourceContext ctx = ModifyDataSourceContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ModifyDataSourceContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ModifyDataSourceContext, ReadonlyModifyDataSourceRequest>(
            context,
            ctx,
            Counters.ModifyDataSource,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyModifyDataSourceRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ModifyDataSourceResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> RemoveDataSource(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.RemoveDataSource.RequestTotal);
        RemoveDataSourceContext ctx = RemoveDataSourceContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            RemoveDataSourceContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<RemoveDataSourceContext, ReadonlyRemoveDataSourceRequest>(
            context,
            ctx,
            Counters.RemoveDataSource,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyRemoveDataSourceRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<RemoveDataSourceResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> TestDataSource(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.TestDataSource.RequestTotal);
        TestDataSourceContext ctx = TestDataSourceContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            TestDataSourceContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<TestDataSourceContext, ReadonlyTestDataSourceRequest>(
            context,
            ctx,
            Counters.TestDataSource,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyTestDataSourceRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<TestDataSourceResponse>(ref ctx.Response);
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
        { "/DataSourceService/AddDataSource", AddDataSource },
        { "/api/v1/add_data_source", AddDataSource },
        { "/DataSourceService/ListDataSource", ListDataSource },
        { "/api/v1/list_data_source", ListDataSource },
        { "/DataSourceService/ModifyDataSource", ModifyDataSource },
        { "/api/v1/modify_data_source", ModifyDataSource },
        { "/DataSourceService/RemoveDataSource", RemoveDataSource },
        { "/api/v1/remove_data_source", RemoveDataSource },
        { "/DataSourceService/TestDataSource", TestDataSource },
        { "/api/v1/test_data_source", TestDataSource },
    };

    public static string? PathPrefix;

    public static async Task<(byte[]?, Error)> Route(HttpContext context, string path)
    {
        switch (path)
        {
            case "/DataSourceService/AddDataSource":
            case "/api/v1/add_data_source":
                return await AddDataSource(context);
            case "/DataSourceService/ListDataSource":
            case "/api/v1/list_data_source":
                return await ListDataSource(context);
            case "/DataSourceService/ModifyDataSource":
            case "/api/v1/modify_data_source":
                return await ModifyDataSource(context);
            case "/DataSourceService/RemoveDataSource":
            case "/api/v1/remove_data_source":
                return await RemoveDataSource(context);
            case "/DataSourceService/TestDataSource":
            case "/api/v1/test_data_source":
                return await TestDataSource(context);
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
