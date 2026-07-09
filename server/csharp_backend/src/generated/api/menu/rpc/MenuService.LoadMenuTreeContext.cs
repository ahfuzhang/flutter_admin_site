#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.Menu.Rpc;

using System.Collections.Generic;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.Menu;

using global::CSharpBackend.Global;

class LoadMenuTreeContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyLoadMenuTreeRequest Request;
    public LoadMenuTreeResponse Response;

    public new void Reset()
    {
        base.Reset();
        Request.Reset();
        Response.Reset();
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
        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            Response.Code = 1;
            Response.Message = err.Message;
            return default;
        }
        using var _ = db;

        var allRows = new List<(ulong menuId, string menuName, ulong parentId, string link, string target, ulong bitFlags)>(64);

        var (_, err1) = await db!.ExecuteReaderAsync(
            sql: "SELECT menu_id, menu_name, parent_id, link, `target`, bit_flags FROM menus ORDER BY menu_id LIMIT 10000",
            parameters: [],
            eachRowFunc: reader =>
            {
                allRows.Add((
                    reader.GetUInt64("menu_id"),
                    reader.GetString("menu_name"),
                    reader.GetUInt64("parent_id"),
                    reader.GetString("link"),
                    reader.GetString("target"),
                    reader.GetUInt64("bit_flags")
                ));
                return default;
            }
        );
        if (err1.Err())
        {
            Response.Code = 2;
            Response.Message = err1.Message;
            return default;
        }

        var childrenOf = new Dictionary<ulong, List<(ulong menuId, string menuName, ulong parentId, string link, string target, ulong bitFlags)>>(allRows.Count);
        var idToRow = new Dictionary<ulong, (ulong menuId, string menuName, ulong parentId, string link, string target, ulong bitFlags)>(allRows.Count);

        foreach (var m in allRows)
        {
            idToRow[m.menuId] = m;
            if (!childrenOf.TryGetValue(m.parentId, out var kids))
            {
                kids = new List<(ulong, string, ulong, string, string, ulong)>();
                childrenOf[m.parentId] = kids;
            }
            kids.Add(m);
        }

        if (!idToRow.TryGetValue(1, out var root))
        {
            Response.Code = 5;
            Response.Message = "root menu not found";
            return default;
        }

        var visited = new HashSet<ulong>(allRows.Count);

        MenuTreeNode BuildNode((ulong menuId, string menuName, ulong parentId, string link, string target, ulong bitFlags) m)
        {
            visited.Add(m.menuId);
            var node = new MenuTreeNode
            {
                MenuId   = m.menuId,
                MenuName = m.menuName,
                Link     = m.link,
                Target   = m.target,
                BitFlags = m.bitFlags,
            };
            if (childrenOf.TryGetValue(m.menuId, out var children))
            {
                foreach (var child in children)
                {
                    if (visited.Contains(child.menuId))
                        continue;
                    if (node.Children == null)
                        node.Children = new List<MenuTreeNode>();
                    node.Children.Add(BuildNode(child));
                }
            }
            return node;
        }

        Response.Menus = BuildNode(root);
        Response.Code = 0;
        Response.Message = "success";
        return default;
    }
}
