#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSourceView.Rpc;

using System.Diagnostics;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Features;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.ConsoleLogger;
using QiWa.KestrelWrap;
using QiWa.Metrics;

using Generated.CSharpBackend.API.V1.DataSourceView;

public partial class DataSourceViewService  // 这里是 service 的名字
{
    public static async ValueTask<(byte[]?, Error)> CallGrpcMethod<TMethodContext, TReadonlyMethodRequest>(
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
                Field.Utf8String("protocol"u8, "grpc"u8),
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
        ctx.IsGrpc = true;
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
        // 解析 grpc header，并解压缩
        byte[]? reqRequest;
        (reqRequest, err) = ctx.ParseGrpc();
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

            var trailersForErr = context.Features.Get<IHttpResponseTrailersFeature>();
            if (trailersForErr != null)
            {
                context.Response.StatusCode = 200;
                // see: grpc-dotnet_v2.71.0/src/Grpc.Core.Api/StatusCode.cs
                // code 13: inernal error
                trailersForErr.Trailers.Append("grpc-status", err.Code.ToString());
                trailersForErr.Trailers.Append("grpc-message", err.Message);
            }
            else
            {
                context.Response.StatusCode = 500;
            }
            return (null, err);
        }
        // 响应
        // 这时候，responseBytes 中，已经填充好了 5 字节的 grpc 头部
        (byte[]? responseBytes, err) = encode();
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

    public static async Task GrpcCallback(HttpContext context)
    {
        long startTimer = Stopwatch.GetTimestamp();
        using var defer = new QiWa.Helper.ScopeGuard(() =>
        {
            ContextBase.Counters.Latency.ReportLatency(startTimer);
            //上报处理时间
        });
        Interlocked.Increment(ref ContextBase.Counters.HttpRequestTotal);
        Error err = ContextBase.GrpcValidate(context);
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
        switch (context.Request.Path)
        {
            case "/csharp_backend.DataSourceViewService/AddDataSourceView":
                {
                    Interlocked.Increment(ref Counters.AddDataSourceView.RequestTotal);
                    AddDataSourceViewContext ctx = AddDataSourceViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        AddDataSourceViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<AddDataSourceViewContext, ReadonlyAddDataSourceViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/ListDataSourceView":
                {
                    Interlocked.Increment(ref Counters.ListDataSourceView.RequestTotal);
                    ListDataSourceViewContext ctx = ListDataSourceViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        ListDataSourceViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<ListDataSourceViewContext, ReadonlyListDataSourceViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/ModifyDataSourceView":
                {
                    Interlocked.Increment(ref Counters.ModifyDataSourceView.RequestTotal);
                    ModifyDataSourceViewContext ctx = ModifyDataSourceViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        ModifyDataSourceViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<ModifyDataSourceViewContext, ReadonlyModifyDataSourceViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/RemoveDataSourceView":
                {
                    Interlocked.Increment(ref Counters.RemoveDataSourceView.RequestTotal);
                    RemoveDataSourceViewContext ctx = RemoveDataSourceViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        RemoveDataSourceViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<RemoveDataSourceViewContext, ReadonlyRemoveDataSourceViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/QueryTableMeta":
                {
                    Interlocked.Increment(ref Counters.QueryTableMeta.RequestTotal);
                    QueryTableMetaContext ctx = QueryTableMetaContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        QueryTableMetaContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<QueryTableMetaContext, ReadonlyQueryTableMetaRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/QueryView":
                {
                    Interlocked.Increment(ref Counters.QueryView.RequestTotal);
                    QueryViewContext ctx = QueryViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        QueryViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<QueryViewContext, ReadonlyQueryViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/InsertToView":
                {
                    Interlocked.Increment(ref Counters.InsertToView.RequestTotal);
                    InsertToViewContext ctx = InsertToViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        InsertToViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<InsertToViewContext, ReadonlyInsertToViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/UpdateToView":
                {
                    Interlocked.Increment(ref Counters.UpdateToView.RequestTotal);
                    UpdateToViewContext ctx = UpdateToViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        UpdateToViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<UpdateToViewContext, ReadonlyUpdateToViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
            case "/csharp_backend.DataSourceViewService/DeleteToView":
                {
                    Interlocked.Increment(ref Counters.DeleteToView.RequestTotal);
                    DeleteToViewContext ctx = DeleteToViewContextPool.Get();
                    using var _ = new QiWa.Helper.ScopeGuard(() =>
                    {
                        DeleteToViewContextPool.Return(ctx);
                        //todo: 上报处理时间
                    });
                    (responseBytes, err) = await CallGrpcMethod<DeleteToViewContext, ReadonlyDeleteToViewRequest>(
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
                    ).ConfigureAwait(true);
                    if (err.Err())
                    {
                        return;
                    }
                }
                break;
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
        // context.Response.ContentType = "application/grpc+proto";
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
        var trailers = context.Features.Get<IHttpResponseTrailersFeature>();
        if (trailers != null)
        {
            trailers.Trailers.Append("grpc-status", "0");
            trailers.Trailers.Append("grpc-message", "");
        }

        // todo: 拦截器调用
    }
}
