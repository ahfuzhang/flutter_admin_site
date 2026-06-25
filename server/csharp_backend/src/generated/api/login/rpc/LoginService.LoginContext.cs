#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Login.Rpc;

using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Http;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.Login;

class LoginContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyLoginRequest Request;
    public LoginResponse Response;
    //todo: 在这里定义业务处理中的局部变量，从而最终做到 0 alloc

    public new void Reset()
    {
        base.Reset();
        Request.Reset();
        Response.Reset();
        //todo: 局部变量的 reset 写在这里
    }

    public async ValueTask<Error> RunAsync()
    {
        ref readonly var req = ref Request;
        ref var rsp = ref Response;
        //
        var cfgBackend = global::CSharpBackend.Config.AppConfig.Configs;
        ref var cfg = ref cfgBackend.AddminSiteBackend;
        string adminPasswdHash = Convert.ToHexString(
            SHA256.HashData(Encoding.UTF8.GetBytes($"{cfg.Salt}{cfg.Admin.Passwd}"))
        ).ToLowerInvariant();
        if (req.UserName == cfg.Admin.Name && req.Passwd == adminPasswdHash)
        {
            string sessionId = global::CSharpBackend.Global.OnlineUsers.Store(req.UserName);
            HttpContext!.Response.Cookies.Append("session_id", sessionId, new CookieOptions
            {
                Path = "/",
                HttpOnly = true,
            });

            rsp.Code = 0;
            rsp.Message = "login success";
            rsp.Session = sessionId;
            return default;
        }

        rsp.Code = 1;
        rsp.Message = "invalid username or password";
        return default;
    }
}
