#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace {{.CsharpNamespace}}.Client;

using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;
using QiWa.Clients;


using {{.CsharpNamespace}};

public class {{.MethodName}}ClientContext : QiWa.Clients.HttpClientContextBase, QiWa.Common.IResettable
{
    public static readonly string[] ApiPaths = [
{{- range .Paths}}
        "{{.}}",
{{- end}}
        "/{{$.ServiceName}}/{{.MethodName}}"
    ];
    public static new readonly string Namespace = "{{$.Generator.PackageName}}";
    public static new readonly string Service = "{{.ServiceName}}";
    public static new readonly string Method = "{{.MethodName}}";

    public {{.RequestType}} Request;
    public Readonly{{.ResponseType}} Response;

    public {{.MethodName}}ClientContext() : base(ApiPaths[0], Namespace, Service, Method)
    {
    }

    public new void Reset()
    {
        Request.Reset();
        Response.Reset();
        base.Reset();
    }

    public async ValueTask<Error> {{.MethodName}}Async(HttpClientBase client, CancellationToken timeout)
    {
        // client 对象已经决定了 protocol 是什么
        Error err;
        UInt64 flags = (UInt64)RequestFlags.UseJSON | (UInt64)RequestFlags.UseGzip;
        err = await client.RequestAsync(
            this,
            (RentedBuffer dst) =>
            {
                if ((flags&(UInt64)(RequestFlags.UseJSON))!=0)
                {
                    this.Request.ToJSON(ref dst);
                }
                else if ((flags&(UInt64)(RequestFlags.UseProtobuf))!=0)
                {
                    this.Request.ToProtobuf(ref dst);
                }
                else
                {
                    return (dst, Error.WithLoc(1, "unknown serialise type"));
                }
                return (dst, default);
            },
            (byte[] rspBytes, string contentType) =>
            {
                if (contentType.Contains("json"))
                {
                    return this.Response.FromJSON(rspBytes.AsSpan());
                }
                return this.Response.FromProtobuf(rspBytes.AsSpan());
            },
            flags,
            null,
            timeout
        ).ConfigureAwait(true);
        return err;
    }
}
