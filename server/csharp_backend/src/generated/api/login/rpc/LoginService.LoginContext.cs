#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Login.Rpc;

using System.Security.Cryptography;
using System.Text;
using Microsoft.AspNetCore.Http;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.Login;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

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
        // 连续失败次数过多的用户名，10 分钟内禁止登录，避免密码被暴力破解
        if (LoginFailures.IsBlocked(req.UserName))
        {
            rsp.Code = 2;
            rsp.Message = "too many failed attempts, login is disabled for 10 minutes";
            return default;
        }

        string adminPasswdHash = Convert.ToHexString(
            SHA256.HashData(Encoding.UTF8.GetBytes($"{cfg.Salt}{cfg.Admin.Passwd}"))
        ).ToLowerInvariant();
        if (req.UserName == cfg.Admin.Name && req.Passwd == adminPasswdHash)
        {
            return LoginSuccess(ref rsp, req.UserName);
        }

        // 普通用户登录：从 users 表查询
        string userName = req.UserName;
        string passwd = req.Passwd;
        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            Response.Code = 3;
            Response.Message = err.Message;
            return default;
        }
        using var _ = db;
        string? storedPasswd = null;
        var (_, err1) = await db!.ExecuteReaderAsync(
            sql: "select passwd from users where user_name = @user_name limit 1",
            parameters:
            [
                new SqlParam{Name="@user_name", DataType=MySqlDbType.VarChar, Value=userName},
            ],
            eachRowFunc: (reader) =>
            {
                storedPasswd = reader.GetString(0);
                return default;
            }
        );
        if (err1.Err())
        {
            Response.Code = 4;
            Response.Message = err1.Message;
            return default;
        }
        if (!string.IsNullOrEmpty(storedPasswd) && storedPasswd == passwd)
        {
            LoginFailures.Clear(userName);
            return LoginSuccess(ref Response, userName);
        }

        LoginFailures.RecordFailure(userName);
        Response.Code = 1;
        Response.Message = "invalid username or password";
        return default;
    }

    private Error LoginSuccess(ref LoginResponse rsp, string userName)
    {
        string sessionId = OnlineUsers.Store(userName);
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
}
