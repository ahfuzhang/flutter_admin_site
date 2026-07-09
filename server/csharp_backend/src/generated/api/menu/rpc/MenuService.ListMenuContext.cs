#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Menu.Rpc;

using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

using Generated.CSharpBackend.API.V1.Menu;

class ListMenuContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyListMenuRequest Request;
    public ListMenuResponse Response;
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
        ref var rsp = ref Response;          // ref var 不能跨越 async 方法中的 await 边界使用。
        // 
        if (rsp.Menus == null)
        {
            rsp.Menus = new List<Menu>(200);
        }
        var menus = rsp.Menus;
        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            rsp.Code = 1;
            rsp.Message = err.Message;
            return default;
        }
        using var _ = db;
        var (cnt, err1) = await db!.ExecuteReaderAsync(
            sql:"select menu_id,menu_name,parent_id,role_id,link,`target`,bit_flags from menus where menu_id>1 limit 500",
            parameters: [],
            eachRowFunc:(reader) =>
            {
                Menu m = new Menu
                {
                    MenuId = reader.GetUInt64(0),
                    MenuName = reader.GetString(1),
                    ParentId = reader.GetUInt64(2),
                    RoleId = reader.GetUInt64(3),
                    Link = reader.GetString(4),
                    Target = reader.GetString(5),
                    BitFlags = reader.GetUInt64(6),
                };
                menus.Add(m);
                return default;
            }
        );
        if (err1.Err())
        {
            Response.Code = 2;
            Response.Message = err1.Message;
            return default;
        }
        Response.Message = $"read count: {cnt}";
        return default;
    }
}
