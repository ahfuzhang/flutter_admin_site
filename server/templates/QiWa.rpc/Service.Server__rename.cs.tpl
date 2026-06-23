#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace {{.CsharpNamespace}};

using System.Diagnostics;
using System.Runtime.CompilerServices;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.ConsoleLogger;
using QiWa.KestrelWrap;
using QiWa.Metrics;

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

public class {{.ServiceName}}Counters : QiWa.Metrics.IMetricFormatter
{
{{$root := .}}
{{- range .Methods}}
    public APICounters {{.MethodName}} = new APICounters("{{$root.ServiceName}}", "{{.MethodName}}");
{{- end}}

    public void ToPrometheusText(ref RentedBuffer buf)
    {
{{- range .Methods}}
        {{.MethodName}}.ToPrometheusText(ref buf);
{{- end}}
    }

    public void Sum({{.ServiceName}}Counters dst)
    {
{{- range .Methods}}
        {{.MethodName}}.Sum(dst.{{.MethodName}});
{{- end}}
    }
}

public partial class {{.ServiceName}} // 这里是 service 的名字
{
{{- range .Methods}}
    internal static readonly DefaultObjectPool<{{.MethodName}}Context> {{.MethodName}}ContextPool = new DefaultObjectPool<{{.MethodName}}Context>(
        new ContextObjectPolicy<{{.MethodName}}Context>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
{{- end}}

    // ThreadLocal
    internal static readonly ThreadLocal<{{.ServiceName}}Counters> _threadLocal =
        new ThreadLocal<{{.ServiceName}}Counters>(() => new {{.ServiceName}}Counters(), trackAllValues: true);
    public static {{.ServiceName}}Counters Counters => _threadLocal.Value!;

    public static {{.ServiceName}}Counters SumCounters({{.ServiceName}}Counters? dst)
    {
        if (dst == null)
        {
            dst = new {{.ServiceName}}Counters();
        }
        foreach ({{.ServiceName}}Counters c in _threadLocal.Values)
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
                Field.String("message"u8, ex.Message)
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

    public static string? PathPrefix;

    public static async Task HttpCallback(HttpContext context)
    {
        long startTimer = Stopwatch.GetTimestamp();
        using var defer = new QiWa.Helper.ScopeGuard(() =>
        {
            ContextBase.Counters.Latency.ReportLatency(startTimer);
            //上报处理时间
        });
        Interlocked.Increment(ref ContextBase.Counters.HttpRequestTotal);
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
        // 判断请求路径
        byte[]? responseBytes;
        string path = context.Request.Path;
        if (!string.IsNullOrEmpty(PathPrefix) && path.StartsWith(PathPrefix))
        {
            path = path.Substring(PathPrefix.Length);
            ThreadLocalLogger.Current.Info(Field.String("path"u8, path));
        }
        ThreadLocalLogger.Current.Info(
            Field.String("path"u8, path),
            Field.String("http_path"u8, context.Request.Path)
        );
        switch (path)
        {
{{- range .Methods}}
            case "/{{$.ServiceName}}/{{.MethodName}}":
{{- range .Paths}}
            case "{{.}}":
{{- end}}
                {
                    Interlocked.Increment(ref Counters.{{.MethodName}}.RequestTotal);
                    {{.MethodName}}Context ctx = {{.MethodName}}ContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        {{.MethodName}}ContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallMethod<{{.MethodName}}Context, Readonly{{.RequestType}}>(
                        context,
                        ctx,
                        Counters.{{.MethodName}},
                        (byte[] reqRequest) =>
                        {
                            return ctx.Decode<Readonly{{.RequestType}}>(reqRequest, ref ctx.Request);
                        },
                        () =>
                        {
                            return ctx.Encode<{{.ResponseType}}>(ref ctx.Response);
                        }
                    );
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
{{- end}}
            default:
                // 多个 service 如何处理?
                context.Response.StatusCode = 404;
                // 打日志  => 避免因为扫描路径而产生大量日志。此处避免输出太多日志
                // 数据上报  => 可以考虑使用 thread local
                Interlocked.Increment(ref ContextBase.Counters.HttpNotFoundErrorsTotal);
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
