#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSource.Rpc;

using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSource;

using MySqlConnector;

class TestDataSourceContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyTestDataSourceRequest Request;
    public TestDataSourceResponse Response;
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
        // 鉴权：只允许管理员添加数据源
        (bool isAdmin, global::CSharpBackend.Global.User? _adminUser) = global::CSharpBackend.Global.OnlineUsers.GetAdminUser(req.SessionId);
        if (!isAdmin)
        {
            Response.Code = 3;
            Response.Message = "permission denied: admin only";
            L!.Warn(
                Field.String("error_message"u8, "AddDataSource denied: not admin session")
            );
            return default;
        }
        var builder = new MySqlConnectionStringBuilder
        {
            Server = req.DataSource.DataSourceHost,
            Port = (uint)req.DataSource.DataSourcePort,
            Database = req.DataSource.DataSourceDb,
            UserID = req.DataSource.DataSourceUser,
            Password = req.DataSource.DataSourcePwd,
            CharacterSet = req.DataSource.Charset,
            MaximumPoolSize = (uint)req.DataSource.MaxPoolSize,
            ConnectionReset = req.DataSource.ConnectionReset,
            ConnectionTimeout = (uint)req.DataSource.ConnectionTimeOutSeconds,
            DefaultCommandTimeout = (uint)req.DataSource.CommandTimeoutSeconds,
            Keepalive = 60,
        };

        await using var conn = new MySqlConnection(builder.ConnectionString);
        try
        {
            await conn.OpenAsync();
            bool ok = await conn.PingAsync();
            if (!ok)
            {
                Response.Code = 1;
                Response.Message = "ping database failed";
                return default;
            }
            Response.Code = 0;
            Response.Message = "connection test succeeded";
        }
        catch (MySqlException ex)
        {
            Response.Code = 2;
            Response.Message = $"connection test failed: {ex.Message}";
            L!.Warn(
                Field.Int64("error_code"u8, ex.Number),
                Field.String("error_message"u8, ex.Message)
            );
        }
        return default;
    }
}
