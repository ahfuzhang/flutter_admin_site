#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Menu.Rpc;

using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.Menu;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

class ModifyMenuContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyModifyMenuRequest Request;
    public ModifyMenuResponse Response;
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
        // 鉴权：只允许管理员修改菜单
        (bool isAdmin, global::CSharpBackend.Global.User? _adminUser) = OnlineUsers.GetAdminUser(req.SessionId);
        if (!isAdmin)
        {
            Response.Code = 3;
            Response.Message = "permission denied: admin only";
            L!.Warn(
                Field.String("error_message"u8, "ModifyMenu denied: not admin session")
            );
            return default;
        }
        if (Request.Menu.MenuId == 0)
        {
            Response.Code = 1;
            Response.Message = "menu_id is required";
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
            sql:"update menus set menu_name=@menu_name, parent_id=@parent_id, role_id=@role_id, link=@link, `target`=@target, bit_flags=@bit_flags " +
                "where menu_id=@menu_id",
            parameters:
            [
                new SqlParam{Name="@menu_name", DataType= MySqlDbType.VarChar, Value=Request.Menu.MenuName},
                new SqlParam{Name="@parent_id", DataType= MySqlDbType.UInt64, Value=Request.Menu.ParentId},
                new SqlParam{Name="@role_id", DataType= MySqlDbType.UInt64, Value=Request.Menu.RoleId},
                new SqlParam{Name="@link", DataType= MySqlDbType.VarChar, Value=Request.Menu.Link},
                new SqlParam{Name="@target", DataType= MySqlDbType.VarChar, Value=Request.Menu.Target},
                new SqlParam{Name="@bit_flags", DataType= MySqlDbType.UInt64, Value=Request.Menu.BitFlags},
                new SqlParam{Name="@menu_id", DataType= MySqlDbType.UInt64, Value=Request.Menu.MenuId},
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
