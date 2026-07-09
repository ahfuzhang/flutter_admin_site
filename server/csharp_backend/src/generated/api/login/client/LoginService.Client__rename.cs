#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Login.Client;

using System.Text;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.KestrelWrap;
using QiWa.Clients;


using Generated.CSharpBackend.API.V1.Login;

public class LoginServiceClients
{
    public HttpClientBase http1;
    public HttpClientBase http2;
    public HttpClientBase grpc;

    public const int MaxConcurrentCount = 10000;

    // 对象池    
    internal static readonly DefaultObjectPool<GetGlobalConfigsClientContext> GetGlobalConfigsClientContextPool = new DefaultObjectPool<GetGlobalConfigsClientContext>(
        new QiWa.KestrelWrap.ContextObjectPolicy<GetGlobalConfigsClientContext>(),
        maximumRetained: MaxConcurrentCount
    );    
    internal static readonly DefaultObjectPool<LoginClientContext> LoginClientContextPool = new DefaultObjectPool<LoginClientContext>(
        new QiWa.KestrelWrap.ContextObjectPolicy<LoginClientContext>(),
        maximumRetained: MaxConcurrentCount
    );    
    internal static readonly DefaultObjectPool<LogoutClientContext> LogoutClientContextPool = new DefaultObjectPool<LogoutClientContext>(
        new QiWa.KestrelWrap.ContextObjectPolicy<LogoutClientContext>(),
        maximumRetained: MaxConcurrentCount
    );

    public static LoginServiceClients Singleton = new();

    // 构造全局的客户端
    public LoginServiceClients()
    {
        HttpClientConfig cfg = HttpClientConfig.New(4);
        Uri target = new Uri("http://192.168.3.69:8079/flutter_admin_site/");
        http1 = HttpClientBase.NewHttp1Client(in cfg, target, "");
        http2 = HttpClientBase.NewHttp2Client(in cfg, target, "");
        Uri grpcTarget = new Uri("http://192.168.3.69:8079");
        grpc = HttpClientBase.NewGrpcClient(in cfg, grpcTarget, "");
    }

    public const int DefaultHttpTimeoutMs = 100;  
    public async ValueTask<Error> GetGlobalConfigsAsync()
    {
        GetGlobalConfigsClientContext ctx = GetGlobalConfigsClientContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            GetGlobalConfigsClientContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        using var cts = new CancellationTokenSource(TimeSpan.FromMilliseconds(DefaultHttpTimeoutMs));
        // ctx.Request.UserAgent = "abc";
        Error err = await ctx.GetGlobalConfigsAsync(this.http1, cts.Token).ConfigureAwait(true);
        if (err.Err())
        {
            return err;
        }
        // todo:
        if (ctx.Response.Code!=0)
        {
            return Error.WithLoc(1, $"biz logic error: code={ctx.Response.Code}");
        }
        return default;
    }  
    public async ValueTask<Error> LoginAsync()
    {
        LoginClientContext ctx = LoginClientContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            LoginClientContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        using var cts = new CancellationTokenSource(TimeSpan.FromMilliseconds(DefaultHttpTimeoutMs));
        // ctx.Request.UserAgent = "abc";
        Error err = await ctx.LoginAsync(this.http1, cts.Token).ConfigureAwait(true);
        if (err.Err())
        {
            return err;
        }
        // todo:
        if (ctx.Response.Code!=0)
        {
            return Error.WithLoc(1, $"biz logic error: code={ctx.Response.Code}");
        }
        return default;
    }  
    public async ValueTask<Error> LogoutAsync()
    {
        LogoutClientContext ctx = LogoutClientContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            LogoutClientContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        using var cts = new CancellationTokenSource(TimeSpan.FromMilliseconds(DefaultHttpTimeoutMs));
        // ctx.Request.UserAgent = "abc";
        Error err = await ctx.LogoutAsync(this.http1, cts.Token).ConfigureAwait(true);
        if (err.Err())
        {
            return err;
        }
        // todo:
        if (ctx.Response.Code!=0)
        {
            return Error.WithLoc(1, $"biz logic error: code={ctx.Response.Code}");
        }
        return default;
    }    
}
