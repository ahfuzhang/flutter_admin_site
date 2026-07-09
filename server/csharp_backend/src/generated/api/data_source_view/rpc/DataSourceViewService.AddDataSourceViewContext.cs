#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSourceView.Rpc;

using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSourceView;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

class AddDataSourceViewContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyAddDataSourceViewRequest Request;
    public AddDataSourceViewResponse Response;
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
        // 鉴权：检查 session 是否存在且未过期（不要求管理员）
        (bool sessionOk, User? _user) = OnlineUsers.GetValidUser(req.SessionId);
        if (!sessionOk)
        {
            Response.Code = 3;
            Response.Message = "permission denied: invalid or expired session";
            L!.Warn(
                Field.String("error_message"u8, "AddDataSourceView denied: invalid or expired session")
            );
            return default;
        }
        View defines = default;
        req.DataSourceView.Defines.Clone(ref defines);
        var buf = new RentedBuffer(1024);
        byte[] definesBytes;
        try
        {
            defines.ToProtobuf(ref buf);
            definesBytes = buf.AsSpan().ToArray();
        }
        finally
        {
            buf.Dispose();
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
            sql:"insert into data_source_views(view_name, data_source_id, role_id, defines) " +
                "values(@view_name, @data_source_id, @role_id, @defines)",
            parameters:
            [
                new SqlParam{Name="@view_name", DataType= MySqlDbType.VarChar, Value=Request.DataSourceView.ViewName},
                new SqlParam{Name="@data_source_id", DataType= MySqlDbType.UInt64, Value=Request.DataSourceView.DataSourceId},
                new SqlParam{Name="@role_id", DataType= MySqlDbType.UInt64, Value=Request.DataSourceView.RoleId},
                new SqlParam{Name="@defines", DataType= MySqlDbType.MediumBlob, Value=definesBytes},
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
        Response.Message = $"affectedRows={affectedRows}, lastInsertId={lastInsertId}";
        return default;
    }
}
