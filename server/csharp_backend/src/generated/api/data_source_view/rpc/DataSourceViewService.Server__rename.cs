#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSourceView.Rpc;

using System.Diagnostics;
using System.Runtime.CompilerServices;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.ConsoleLogger;
using QiWa.KestrelWrap;
using QiWa.Metrics;

using Generated.CSharpBackend.API.V1.DataSourceView;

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
public class DataSourceViewServiceCounters : QiWa.Metrics.IMetricFormatter
{

    public APICounters AddDataSourceView = new APICounters("DataSourceViewService", "AddDataSourceView");
    public APICounters ListDataSourceView = new APICounters("DataSourceViewService", "ListDataSourceView");
    public APICounters ModifyDataSourceView = new APICounters("DataSourceViewService", "ModifyDataSourceView");
    public APICounters RemoveDataSourceView = new APICounters("DataSourceViewService", "RemoveDataSourceView");
    public APICounters QueryTableMeta = new APICounters("DataSourceViewService", "QueryTableMeta");
    public APICounters QueryView = new APICounters("DataSourceViewService", "QueryView");
    public APICounters InsertToView = new APICounters("DataSourceViewService", "InsertToView");
    public APICounters UpdateToView = new APICounters("DataSourceViewService", "UpdateToView");
    public APICounters DeleteToView = new APICounters("DataSourceViewService", "DeleteToView");

    public void ToPrometheusText(ref RentedBuffer buf)
    {
        AddDataSourceView.ToPrometheusText(ref buf);
        ListDataSourceView.ToPrometheusText(ref buf);
        ModifyDataSourceView.ToPrometheusText(ref buf);
        RemoveDataSourceView.ToPrometheusText(ref buf);
        QueryTableMeta.ToPrometheusText(ref buf);
        QueryView.ToPrometheusText(ref buf);
        InsertToView.ToPrometheusText(ref buf);
        UpdateToView.ToPrometheusText(ref buf);
        DeleteToView.ToPrometheusText(ref buf);
    }

    public void Sum(DataSourceViewServiceCounters dst)
    {
        AddDataSourceView.Sum(dst.AddDataSourceView);
        ListDataSourceView.Sum(dst.ListDataSourceView);
        ModifyDataSourceView.Sum(dst.ModifyDataSourceView);
        RemoveDataSourceView.Sum(dst.RemoveDataSourceView);
        QueryTableMeta.Sum(dst.QueryTableMeta);
        QueryView.Sum(dst.QueryView);
        InsertToView.Sum(dst.InsertToView);
        UpdateToView.Sum(dst.UpdateToView);
        DeleteToView.Sum(dst.DeleteToView);
    }
}

public partial class DataSourceViewService // 这里是 service 的名字
{
    internal static readonly DefaultObjectPool<AddDataSourceViewContext> AddDataSourceViewContextPool = new DefaultObjectPool<AddDataSourceViewContext>(
        new ContextObjectPolicy<AddDataSourceViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ListDataSourceViewContext> ListDataSourceViewContextPool = new DefaultObjectPool<ListDataSourceViewContext>(
        new ContextObjectPolicy<ListDataSourceViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ModifyDataSourceViewContext> ModifyDataSourceViewContextPool = new DefaultObjectPool<ModifyDataSourceViewContext>(
        new ContextObjectPolicy<ModifyDataSourceViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<RemoveDataSourceViewContext> RemoveDataSourceViewContextPool = new DefaultObjectPool<RemoveDataSourceViewContext>(
        new ContextObjectPolicy<RemoveDataSourceViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<QueryTableMetaContext> QueryTableMetaContextPool = new DefaultObjectPool<QueryTableMetaContext>(
        new ContextObjectPolicy<QueryTableMetaContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<QueryViewContext> QueryViewContextPool = new DefaultObjectPool<QueryViewContext>(
        new ContextObjectPolicy<QueryViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<InsertToViewContext> InsertToViewContextPool = new DefaultObjectPool<InsertToViewContext>(
        new ContextObjectPolicy<InsertToViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<UpdateToViewContext> UpdateToViewContextPool = new DefaultObjectPool<UpdateToViewContext>(
        new ContextObjectPolicy<UpdateToViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<DeleteToViewContext> DeleteToViewContextPool = new DefaultObjectPool<DeleteToViewContext>(
        new ContextObjectPolicy<DeleteToViewContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );

    // ThreadLocal
    internal static readonly ThreadLocal<DataSourceViewServiceCounters> _threadLocal =
        new ThreadLocal<DataSourceViewServiceCounters>(() => new DataSourceViewServiceCounters(), trackAllValues: true);
    public static DataSourceViewServiceCounters Counters => _threadLocal.Value!;

    public static DataSourceViewServiceCounters SumCounters(DataSourceViewServiceCounters? dst)
    {
        if (dst == null)
        {
            dst = new DataSourceViewServiceCounters();
        }
        foreach (DataSourceViewServiceCounters c in _threadLocal.Values)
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
    public static async Task<(byte[]?, Error)> AddDataSourceView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.AddDataSourceView.RequestTotal);
        AddDataSourceViewContext ctx = AddDataSourceViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            AddDataSourceViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<AddDataSourceViewContext, ReadonlyAddDataSourceViewRequest>(
            context,
            ctx,
            Counters.AddDataSourceView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyAddDataSourceViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<AddDataSourceViewResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ListDataSourceView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ListDataSourceView.RequestTotal);
        ListDataSourceViewContext ctx = ListDataSourceViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ListDataSourceViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ListDataSourceViewContext, ReadonlyListDataSourceViewRequest>(
            context,
            ctx,
            Counters.ListDataSourceView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyListDataSourceViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ListDataSourceViewResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ModifyDataSourceView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ModifyDataSourceView.RequestTotal);
        ModifyDataSourceViewContext ctx = ModifyDataSourceViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ModifyDataSourceViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ModifyDataSourceViewContext, ReadonlyModifyDataSourceViewRequest>(
            context,
            ctx,
            Counters.ModifyDataSourceView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyModifyDataSourceViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ModifyDataSourceViewResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> RemoveDataSourceView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.RemoveDataSourceView.RequestTotal);
        RemoveDataSourceViewContext ctx = RemoveDataSourceViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            RemoveDataSourceViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<RemoveDataSourceViewContext, ReadonlyRemoveDataSourceViewRequest>(
            context,
            ctx,
            Counters.RemoveDataSourceView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyRemoveDataSourceViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<RemoveDataSourceViewResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> QueryTableMeta(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.QueryTableMeta.RequestTotal);
        QueryTableMetaContext ctx = QueryTableMetaContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            QueryTableMetaContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<QueryTableMetaContext, ReadonlyQueryTableMetaRequest>(
            context,
            ctx,
            Counters.QueryTableMeta,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyQueryTableMetaRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<QueryTableMetaResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> QueryView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.QueryView.RequestTotal);
        QueryViewContext ctx = QueryViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            QueryViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<QueryViewContext, ReadonlyQueryViewRequest>(
            context,
            ctx,
            Counters.QueryView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyQueryViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<QueryViewResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> InsertToView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.InsertToView.RequestTotal);
        InsertToViewContext ctx = InsertToViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            InsertToViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<InsertToViewContext, ReadonlyInsertToViewRequest>(
            context,
            ctx,
            Counters.InsertToView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyInsertToViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<InsertToViewResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> UpdateToView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.UpdateToView.RequestTotal);
        UpdateToViewContext ctx = UpdateToViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            UpdateToViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<UpdateToViewContext, ReadonlyUpdateToViewRequest>(
            context,
            ctx,
            Counters.UpdateToView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyUpdateToViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<UpdateToViewResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> DeleteToView(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.DeleteToView.RequestTotal);
        DeleteToViewContext ctx = DeleteToViewContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            DeleteToViewContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<DeleteToViewContext, ReadonlyDeleteToViewRequest>(
            context,
            ctx,
            Counters.DeleteToView,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyDeleteToViewRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<DeleteToViewResponse>(ref ctx.Response);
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
        { "/DataSourceViewService/AddDataSourceView", AddDataSourceView },
        { "/api/v1/add_data_source_view", AddDataSourceView },
        { "/DataSourceViewService/ListDataSourceView", ListDataSourceView },
        { "/api/v1/list_data_source_view", ListDataSourceView },
        { "/DataSourceViewService/ModifyDataSourceView", ModifyDataSourceView },
        { "/api/v1/modify_data_source_view", ModifyDataSourceView },
        { "/DataSourceViewService/RemoveDataSourceView", RemoveDataSourceView },
        { "/api/v1/remove_data_source_view", RemoveDataSourceView },
        { "/DataSourceViewService/QueryTableMeta", QueryTableMeta },
        { "/api/v1/query_table_meta", QueryTableMeta },
        { "/DataSourceViewService/QueryView", QueryView },
        { "/api/v1/query_view", QueryView },
        { "/DataSourceViewService/InsertToView", InsertToView },
        { "/api/v1/insert_to_view", InsertToView },
        { "/DataSourceViewService/UpdateToView", UpdateToView },
        { "/api/v1/update_to_view", UpdateToView },
        { "/DataSourceViewService/DeleteToView", DeleteToView },
        { "/api/v1/delete_to_view", DeleteToView },
    };

    public static string? PathPrefix;

    public static async Task<(byte[]?, Error)> Route(HttpContext context, string path)
    {
        switch (path)
        {
            case "/DataSourceViewService/AddDataSourceView":
            case "/api/v1/add_data_source_view":
                return await AddDataSourceView(context);
            case "/DataSourceViewService/ListDataSourceView":
            case "/api/v1/list_data_source_view":
                return await ListDataSourceView(context);
            case "/DataSourceViewService/ModifyDataSourceView":
            case "/api/v1/modify_data_source_view":
                return await ModifyDataSourceView(context);
            case "/DataSourceViewService/RemoveDataSourceView":
            case "/api/v1/remove_data_source_view":
                return await RemoveDataSourceView(context);
            case "/DataSourceViewService/QueryTableMeta":
            case "/api/v1/query_table_meta":
                return await QueryTableMeta(context);
            case "/DataSourceViewService/QueryView":
            case "/api/v1/query_view":
                return await QueryView(context);
            case "/DataSourceViewService/InsertToView":
            case "/api/v1/insert_to_view":
                return await InsertToView(context);
            case "/DataSourceViewService/UpdateToView":
            case "/api/v1/update_to_view":
                return await UpdateToView(context);
            case "/DataSourceViewService/DeleteToView":
            case "/api/v1/delete_to_view":
                return await DeleteToView(context);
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
