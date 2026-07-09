#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Login.Rpc;

using Microsoft.AspNetCore.Http;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.Login;

using global::CSharpBackend.Global;

class LogoutContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyLogoutRequest Request;
    public LogoutResponse Response;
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

    public ValueTask<Error> RunAsync()
    {
        ref readonly var req = ref Request;
        ref var rsp = ref Response;

        // session id 优先取请求体，其次取登录时写入的 cookie
        string sessionId = req.Session;
        if (string.IsNullOrEmpty(sessionId))
        {
            HttpContext!.Request.Cookies.TryGetValue("session_id", out sessionId!);
        }

        if (string.IsNullOrEmpty(sessionId) || !OnlineUsers.Remove(sessionId))
        {
            rsp.Code = 1;
            rsp.Message = "session not found";
            return ValueTask.FromResult<Error>(default);
        }

        HttpContext!.Response.Cookies.Delete("session_id", new CookieOptions
        {
            Path = "/",
            HttpOnly = true,
        });

        rsp.Code = 0;
        rsp.Message = "logout success";
        return ValueTask.FromResult<Error>(default);
    }
}
