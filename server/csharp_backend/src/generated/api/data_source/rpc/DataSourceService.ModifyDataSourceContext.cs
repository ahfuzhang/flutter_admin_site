#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSource.Rpc;

using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSource;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

class ModifyDataSourceContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyModifyDataSourceRequest Request;
    public ModifyDataSourceResponse Response;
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
        if (req.DataSource.DataSourceId == 0)
        {
            Response.Code = 1;
            Response.Message = "data_source_id is required";
            return default;
        }
        using var cts = new CancellationTokenSource(TimeSpan.FromMilliseconds(100));
        CancellationToken ct = cts.Token;
        (Connection? db, Error err) = await DbPool.Pool!.GetAsync(ct);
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
            sql:"update data_sources set data_source_name=@data_source_name, data_source_host=@data_source_host, data_source_port=@data_source_port, " +
                "data_source_user=@data_source_user, data_source_pwd=@data_source_pwd, data_source_db=@data_source_db, charset=@charset, " +
                "max_pool_size=@max_pool_size, connection_reset=@connection_reset, connection_time_out_seconds=@connection_time_out_seconds, " +
                "command_timeout_seconds=@command_timeout_seconds, options=@options where data_source_id=@data_source_id",
            parameters:
            [
                new SqlParam{Name="@data_source_name", DataType= MySqlDbType.VarChar, Value=Request.DataSource.DataSourceName},
                new SqlParam{Name="@data_source_host", DataType= MySqlDbType.VarChar, Value=Request.DataSource.DataSourceHost},
                new SqlParam{Name="@data_source_port", DataType= MySqlDbType.Int32, Value=Request.DataSource.DataSourcePort},
                new SqlParam{Name="@data_source_user", DataType= MySqlDbType.VarChar, Value=Request.DataSource.DataSourceUser},
                new SqlParam{Name="@data_source_pwd", DataType= MySqlDbType.VarChar, Value=Request.DataSource.DataSourcePwd},
                new SqlParam{Name="@data_source_db", DataType= MySqlDbType.VarChar, Value=Request.DataSource.DataSourceDb},
                new SqlParam{Name="@charset", DataType= MySqlDbType.VarChar, Value=Request.DataSource.Charset},
                new SqlParam{Name="@max_pool_size", DataType= MySqlDbType.Int32, Value=Request.DataSource.MaxPoolSize},
                new SqlParam{Name="@connection_reset", DataType= MySqlDbType.Bool, Value=Request.DataSource.ConnectionReset},
                new SqlParam{Name="@connection_time_out_seconds", DataType= MySqlDbType.Int32, Value=Request.DataSource.ConnectionTimeOutSeconds},
                new SqlParam{Name="@command_timeout_seconds", DataType= MySqlDbType.Int32, Value=Request.DataSource.CommandTimeoutSeconds},
                new SqlParam{Name="@options", DataType= MySqlDbType.VarChar, Value=Request.DataSource.Options},
                new SqlParam{Name="@data_source_id", DataType= MySqlDbType.UInt64, Value=Request.DataSource.DataSourceId},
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
