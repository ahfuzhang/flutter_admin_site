#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Menu.Rpc;

using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.Menu;

class AddMenuContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyAddMenuRequest Request;
    public AddMenuResponse Response;
    //todo: 在这里定义业务处理中的局部变量，从而最终做到 0 alloc

    public new void Reset()
    {
        base.Reset();
        Request.Reset();
        Response.Reset();
        //todo: 局部变量的 reset 写在这里
    }

    // public TRequest GetRequest<TRequest>() where TRequest : struct
    // {
        
    // }

    public async ValueTask<Error> RunAsync()
    {
        ref readonly var req = ref Request;
        ref var rsp = ref Response;
        // todo: write your bussiness logic code here
        rsp.Code = 0;
        var buf = new RentedBuffer(1024);  // bad case, should move to class memeber
        string j;
        try
        {
            AddMenuRequest temp = default;
            req.Clone(ref temp);
            temp.ToJSON(ref buf);
            j = Encoding.UTF8.GetString(buf.AsSpan());
        }
        finally
        {
            buf.Dispose();
        }
        rsp.Message = $"success. req={j}";
        return default;
    }
}
