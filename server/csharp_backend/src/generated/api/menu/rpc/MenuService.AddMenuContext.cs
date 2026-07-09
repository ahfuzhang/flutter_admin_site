#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Menu.Rpc;

using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.Menu;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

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

    public async ValueTask<Error> RunAsync()
    {
        ref readonly var req = ref Request;
        // 鉴权：只允许管理员添加数据源
        (bool isAdmin, global::CSharpBackend.Global.User? _adminUser) = OnlineUsers.GetAdminUser(req.SessionId);
        if (!isAdmin)
        {
            Response.Code = 3;
            Response.Message = "permission denied: admin only";
            L!.Warn(
                Field.String("error_message"u8, "AddDataSource denied: not admin session")
            );
            return default;
        }
        //ref var rsp = ref Response;
        // ref var 不能跨越 async 方法中的 await 边界使用。
        //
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
            sql:"insert into menus(menu_name, parent_id, role_id, link, `target`, bit_flags) " + 
                "values(@menu_name, @parent_id, @role_id, @link, @target, @bit_flags)",
            parameters:
            [
                new SqlParam{Name="@menu_name", DataType= MySqlDbType.VarChar, Value=Request.Menu.MenuName},
                new SqlParam{Name="@parent_id", DataType= MySqlDbType.UInt64, Value=Request.Menu.ParentId},
                new SqlParam{Name="@role_id", DataType= MySqlDbType.UInt64, Value=Request.Menu.RoleId},
                new SqlParam{Name="@link", DataType= MySqlDbType.VarChar, Value=Request.Menu.Link},
                new SqlParam{Name="@target", DataType= MySqlDbType.VarChar, Value=Request.Menu.Target},
                new SqlParam{Name="@bit_flags", DataType= MySqlDbType.UInt64, Value=Request.Menu.BitFlags},
            ]
        );
        if (err1.Err())
        {
            Response.Code = 2;
            Response.Message = err1.Message;
            L!.Warn(
                Field.Int64("error_code"u8, err.Code),
                Field.String("error_message"u8, err.Message)
            );
            return default;
        }
        Response.Message = $"affectedRows={affectedRows}, lastInsertId={lastInsertId}";
        return default;
    }
}
