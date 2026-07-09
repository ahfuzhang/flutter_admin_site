#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSource.Rpc;

using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

using Generated.CSharpBackend.API.V1.DataSource;

class ListDataSourceContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyListDataSourceRequest Request;
    public ListDataSourceResponse Response;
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
        ref var rsp = ref Response;          // ref var 不能跨越 async 方法中的 await 边界使用。
        //
        if (rsp.DataSources == null)
        {
            rsp.DataSources = new List<DataSource>(200);
        }
        var dataSources = rsp.DataSources;
        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            rsp.Code = 1;
            rsp.Message = err.Message;
            return default;
        }
        using var _ = db;
        var (cnt, err1) = await db!.ExecuteReaderAsync(
            sql:"select data_source_id,data_source_name,data_source_host,data_source_port,data_source_user,data_source_pwd,data_source_db,charset,max_pool_size,connection_reset,connection_time_out_seconds,command_timeout_seconds,options from data_sources limit 500",
            parameters: [],
            eachRowFunc:(reader) =>
            {
                DataSource d = new DataSource
                {
                    DataSourceId = reader.GetUInt64(0),
                    DataSourceName = reader.GetString(1),
                    DataSourceHost = reader.GetString(2),
                    DataSourcePort = reader.GetInt32(3),
                    DataSourceUser = reader.GetString(4),
                    DataSourcePwd = reader.GetString(5),
                    DataSourceDb = reader.GetString(6),
                    Charset = reader.GetString(7),
                    MaxPoolSize = reader.GetInt32(8),
                    ConnectionReset = reader.GetBoolean(9),
                    ConnectionTimeOutSeconds = reader.GetInt32(10),
                    CommandTimeoutSeconds = reader.GetInt32(11),
                    Options = reader.GetString(12),
                };
                dataSources.Add(d);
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
