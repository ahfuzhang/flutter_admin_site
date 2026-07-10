#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Menu.Rpc;

using System.Diagnostics;
using System.Runtime.CompilerServices;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.ConsoleLogger;
using QiWa.KestrelWrap;
using QiWa.Metrics;

using Generated.CSharpBackend.API.V1.Menu;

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
public class MenuServiceCounters : QiWa.Metrics.IMetricFormatter
{

    public APICounters AddMenu = new APICounters("MenuService", "AddMenu");
    public APICounters ListMenu = new APICounters("MenuService", "ListMenu");
    public APICounters RemoveMenu = new APICounters("MenuService", "RemoveMenu");
    public APICounters ModifyMenu = new APICounters("MenuService", "ModifyMenu");
    public APICounters LoadMenuTree = new APICounters("MenuService", "LoadMenuTree");

    public void ToPrometheusText(ref RentedBuffer buf)
    {
        AddMenu.ToPrometheusText(ref buf);
        ListMenu.ToPrometheusText(ref buf);
        RemoveMenu.ToPrometheusText(ref buf);
        ModifyMenu.ToPrometheusText(ref buf);
        LoadMenuTree.ToPrometheusText(ref buf);
    }

    public void Sum(MenuServiceCounters dst)
    {
        AddMenu.Sum(dst.AddMenu);
        ListMenu.Sum(dst.ListMenu);
        RemoveMenu.Sum(dst.RemoveMenu);
        ModifyMenu.Sum(dst.ModifyMenu);
        LoadMenuTree.Sum(dst.LoadMenuTree);
    }
}

public partial class MenuService // 这里是 service 的名字
{
    internal static readonly DefaultObjectPool<AddMenuContext> AddMenuContextPool = new DefaultObjectPool<AddMenuContext>(
        new ContextObjectPolicy<AddMenuContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ListMenuContext> ListMenuContextPool = new DefaultObjectPool<ListMenuContext>(
        new ContextObjectPolicy<ListMenuContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<RemoveMenuContext> RemoveMenuContextPool = new DefaultObjectPool<RemoveMenuContext>(
        new ContextObjectPolicy<RemoveMenuContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<ModifyMenuContext> ModifyMenuContextPool = new DefaultObjectPool<ModifyMenuContext>(
        new ContextObjectPolicy<ModifyMenuContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );
    internal static readonly DefaultObjectPool<LoadMenuTreeContext> LoadMenuTreeContextPool = new DefaultObjectPool<LoadMenuTreeContext>(
        new ContextObjectPolicy<LoadMenuTreeContext>(),
        maximumRetained: ServerConfig.MaxCocurrentCount
    );

    // ThreadLocal
    internal static readonly ThreadLocal<MenuServiceCounters> _threadLocal =
        new ThreadLocal<MenuServiceCounters>(() => new MenuServiceCounters(), trackAllValues: true);
    public static MenuServiceCounters Counters => _threadLocal.Value!;

    public static MenuServiceCounters SumCounters(MenuServiceCounters? dst)
    {
        if (dst == null)
        {
            dst = new MenuServiceCounters();
        }
        foreach (MenuServiceCounters c in _threadLocal.Values)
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
    public static async Task<(byte[]?, Error)> AddMenu(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.AddMenu.RequestTotal);
        AddMenuContext ctx = AddMenuContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            AddMenuContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<AddMenuContext, ReadonlyAddMenuRequest>(
            context,
            ctx,
            Counters.AddMenu,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyAddMenuRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<AddMenuResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ListMenu(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ListMenu.RequestTotal);
        ListMenuContext ctx = ListMenuContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ListMenuContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ListMenuContext, ReadonlyListMenuRequest>(
            context,
            ctx,
            Counters.ListMenu,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyListMenuRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ListMenuResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> RemoveMenu(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.RemoveMenu.RequestTotal);
        RemoveMenuContext ctx = RemoveMenuContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            RemoveMenuContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<RemoveMenuContext, ReadonlyRemoveMenuRequest>(
            context,
            ctx,
            Counters.RemoveMenu,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyRemoveMenuRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<RemoveMenuResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> ModifyMenu(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.ModifyMenu.RequestTotal);
        ModifyMenuContext ctx = ModifyMenuContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            ModifyMenuContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<ModifyMenuContext, ReadonlyModifyMenuRequest>(
            context,
            ctx,
            Counters.ModifyMenu,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyModifyMenuRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<ModifyMenuResponse>(ref ctx.Response);
            }
        );
        if (err.Err())
        {
            return (responseBytes, err);
        }
        return (responseBytes, default);
    }
    public static async Task<(byte[]?, Error)> LoadMenuTree(HttpContext context)
    {
        byte[]? responseBytes;
        Error err;
        Interlocked.Increment(ref Counters.LoadMenuTree.RequestTotal);
        LoadMenuTreeContext ctx = LoadMenuTreeContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            LoadMenuTreeContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        (responseBytes, err) = await CallMethod<LoadMenuTreeContext, ReadonlyLoadMenuTreeRequest>(
            context,
            ctx,
            Counters.LoadMenuTree,
            (byte[] reqRequest) =>
            {
                return ctx.Decode<ReadonlyLoadMenuTreeRequest>(reqRequest, ref ctx.Request);
            },
            () =>
            {
                return ctx.Encode<LoadMenuTreeResponse>(ref ctx.Response);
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
        { "/MenuService/AddMenu", AddMenu },
        { "/api/v1/add_menu", AddMenu },
        { "/MenuService/ListMenu", ListMenu },
        { "/api/v1/list_menu", ListMenu },
        { "/MenuService/RemoveMenu", RemoveMenu },
        { "/api/v1/remove_menu", RemoveMenu },
        { "/MenuService/ModifyMenu", ModifyMenu },
        { "/api/v1/modify_menu", ModifyMenu },
        { "/MenuService/LoadMenuTree", LoadMenuTree },
        { "/api/v1/load_menu_tree", LoadMenuTree },
    };

    public static string? PathPrefix;

    public static async Task<(byte[]?, Error)> Route(HttpContext context, string path)
    {
        switch (path)
        {
            case "/MenuService/AddMenu":
            case "/api/v1/add_menu":
                return await AddMenu(context);
            case "/MenuService/ListMenu":
            case "/api/v1/list_menu":
                return await ListMenu(context);
            case "/MenuService/RemoveMenu":
            case "/api/v1/remove_menu":
                return await RemoveMenu(context);
            case "/MenuService/ModifyMenu":
            case "/api/v1/modify_menu":
                return await ModifyMenu(context);
            case "/MenuService/LoadMenuTree":
            case "/api/v1/load_menu_tree":
                return await LoadMenuTree(context);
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
