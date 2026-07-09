#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Login.Client;

using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;
using QiWa.Clients;


using Generated.CSharpBackend.API.V1.Login;

public class GetGlobalConfigsClientContext : QiWa.Clients.HttpClientContextBase, QiWa.Common.IResettable
{
    public static readonly string[] ApiPaths = [
        "/api/v1/get_global_configs",
        "/LoginService/GetGlobalConfigs"
    ];
    public static new readonly string Namespace = "csharp_backend";
    public static new readonly string Service = "LoginService";
    public static new readonly string Method = "GetGlobalConfigs";

    public GetGlobalConfigsRequest Request;
    public ReadonlyGetGlobalConfigsResponse Response;

    public GetGlobalConfigsClientContext() : base(ApiPaths[0], Namespace, Service, Method)
    {
    }

    public new void Reset()
    {
        Request.Reset();
        Response.Reset();
        base.Reset();
    }

    public async ValueTask<Error> GetGlobalConfigsAsync(HttpClientBase client, CancellationToken timeout)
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
