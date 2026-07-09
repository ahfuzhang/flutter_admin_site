#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSourceView.Rpc;

using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSourceView;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

class ListDataSourceViewContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyListDataSourceViewRequest Request;
    public ListDataSourceViewResponse Response;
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
        ulong dataSourceIdFilter = Request.DataSourceId;  // ref var 不能跨越 async 方法中的 await 边界使用，这里先拷贝出需要的值。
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
        ref var rsp = ref Response;          // ref var 不能跨越 async 方法中的 await 边界使用。
        //
        if (rsp.DataSourceViews == null)
        {
            rsp.DataSourceViews = new List<DataSourceView>(200);
        }
        var dataSourceViews = rsp.DataSourceViews;
        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            rsp.Code = 1;
            rsp.Message = err.Message;
            return default;
        }
        using var _ = db;
        // data_source_id == 0 表示返回全部 view，否则只返回指定 data_source 下的 view
        string sql = dataSourceIdFilter != 0
            ? "select view_id,view_name,data_source_id,role_id,defines from data_source_views where data_source_id=@data_source_id limit 500"
            : "select view_id,view_name,data_source_id,role_id,defines from data_source_views limit 500";
        SqlParam[] parameters = dataSourceIdFilter != 0
            ? [new SqlParam { Name = "@data_source_id", DataType = MySqlDbType.UInt64, Value = dataSourceIdFilter }]
            : [];
        var (cnt, err1) = await db!.ExecuteReaderAsync(
            sql: sql,
            parameters: parameters,
            eachRowFunc: (reader) =>
            {
                DataSourceView v = new DataSourceView
                {
                    ViewId = reader.GetUInt64(0),
                    ViewName = reader.GetString(1),
                    DataSourceId = reader.GetUInt64(2),
                    RoleId = reader.GetUInt64(3),
                };
                if (!reader.IsDBNull(4))
                {
                    var definesBytes = (byte[])reader.GetValue(4)!;
                    ReadonlyView rv = default;
                    var derr = rv.FromProtobuf(definesBytes);
                    if (derr.Err()) return derr;
                    rv.Clone(ref v.Defines);
                }
                dataSourceViews.Add(v);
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
