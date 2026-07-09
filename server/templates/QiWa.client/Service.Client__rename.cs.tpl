#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace {{.CsharpNamespace}}.Client;

using System.Text;
using Microsoft.Extensions.ObjectPool;
using QiWa.Common;
using QiWa.KestrelWrap;
using QiWa.Clients;


using {{.CsharpNamespace}};

public class {{.ServiceName}}Clients
{
    public HttpClientBase http1;
    public HttpClientBase http2;
    public HttpClientBase grpc;

    public const int MaxConcurrentCount = 10000;

    // 对象池
{{- range .Methods}}    
    internal static readonly DefaultObjectPool<{{.MethodName}}ClientContext> {{.MethodName}}ClientContextPool = new DefaultObjectPool<{{.MethodName}}ClientContext>(
        new QiWa.KestrelWrap.ContextObjectPolicy<{{.MethodName}}ClientContext>(),
        maximumRetained: MaxConcurrentCount
    );
{{- end}}

    public static {{.ServiceName}}Clients Singleton = new();

    // 构造全局的客户端
    public {{.ServiceName}}Clients()
    {
        HttpClientConfig cfg = HttpClientConfig.New(4);
        Uri target = new Uri("http://192.168.3.69:8079/flutter_admin_site/");
        http1 = HttpClientBase.NewHttp1Client(in cfg, target, "");
        http2 = HttpClientBase.NewHttp2Client(in cfg, target, "");
        Uri grpcTarget = new Uri("http://192.168.3.69:8079");
        grpc = HttpClientBase.NewGrpcClient(in cfg, grpcTarget, "");
    }

    public const int DefaultHttpTimeoutMs = 100;

{{- range .Methods}}  
    public async ValueTask<Error> {{.MethodName}}Async()
    {
        {{.MethodName}}ClientContext ctx = {{.MethodName}}ClientContextPool.Get();
        using var _ = new QiWa.Helper.ScopeGuard(() =>
        {
            {{.MethodName}}ClientContextPool.Return(ctx);
            //todo: 上报处理时间
        });
        using var cts = new CancellationTokenSource(TimeSpan.FromMilliseconds(DefaultHttpTimeoutMs));
        // ctx.Request.UserAgent = "abc";
        Error err = await ctx.{{.MethodName}}Async(this.http1, cts.Token).ConfigureAwait(true);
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
{{- end}}    
}
