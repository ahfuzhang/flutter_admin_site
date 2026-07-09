#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSource.Rpc;

using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSource;

using global::CSharpBackend.Global;
using MySqlConnector;

class RemoveDataSourceContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyRemoveDataSourceRequest Request;
    public RemoveDataSourceResponse Response;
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
        // 鉴权：只允许管理员添加数据源
        (bool isAdmin, User? _adminUser) = OnlineUsers.GetAdminUser(req.SessionId);
        if (!isAdmin)
        {
            Response.Code = 3;
            Response.Message = "permission denied: admin only";
            L!.Warn(
                Field.String("error_message"u8, "AddDataSource denied: not admin session")
            );
            return default;
        }
        if (req.DataSourceId == 0)
        {
            Response.Code = 1;
            Response.Message = "data_source_id is required";
            return default;
        }
        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            Response.Code = 1;
            Response.Message = err.Message;
            L!.Warn(
                Field.Int64("error_code"u8, err.Code),
                Field.String("error_message"u8, err.Message)
            );
            return default;
        }
        using var _ = db;
        var (affectedRows, lastInsertId, err1) = await db!.ExecuteNonQueryAsync(
            sql: "delete from data_sources where data_source_id=@data_source_id",
            parameters:
            [
                new QiWa.Mysql.SqlParam{Name="@data_source_id", DataType=MySqlDbType.UInt64, Value=Request.DataSourceId},
            ]
        );
        if (err1.Err())
        {
            Response.Code = 2;
            Response.Message = err1.Message;
            L!.Warn(
                Field.Int64("error_code"u8, err1.Code),
                Field.String("error_message"u8, err1.Message)
            );
            return default;
        }
        Response.Message = $"affectedRows={affectedRows}";
        return default;
    }
}
