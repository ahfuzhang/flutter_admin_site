#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSourceView.Rpc;

using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSourceView;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

class QueryTableMetaContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyQueryTableMetaRequest Request;
    public QueryTableMetaResponse Response;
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
        ulong dataSourceViewId = Request.DataSourceViewId;  // ref var 不能跨越 async 方法中的 await 边界使用，这里先拷贝出需要的值。
        string tableName = Request.TableName;
        // todo: 鉴权功能没做
        if (dataSourceViewId == 0 || string.IsNullOrEmpty(tableName))
        {
            Response.Code = 1;
            Response.Message = "data_source_view_id and table_name are required";
            return default;
        }

        // step 0: 根据 data_source_view_id 从 data_source_views 表找到对应的 data_source_id
        var (dataSourceId, viewErr) = await LoadDataSourceIdAsync(dataSourceViewId);
        if (viewErr.Err())
        {
            Response.Code = 2;
            Response.Message = viewErr.Message;
            return default;
        }

        // step 1: 根据 data_source_id 从 data_sources 表找到记录
        string host = string.Empty, user = string.Empty, pwd = string.Empty, dbName = string.Empty, charset = string.Empty;
        int port = 0, maxPoolSize = 0, connTimeoutSeconds = 0, cmdTimeoutSeconds = 0;
        bool connectionReset = false;
        bool found = false;

        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            Response.Code = 2;
            Response.Message = err.Message;
            return default;
        }
        using (db)
        {
            var (_, err1) = await db!.ExecuteReaderAsync(
                sql: "select data_source_host,data_source_port,data_source_user,data_source_pwd,data_source_db,charset,max_pool_size,connection_reset,connection_time_out_seconds,command_timeout_seconds from data_sources where data_source_id=@data_source_id limit 1",
                parameters: [new SqlParam { Name = "@data_source_id", DataType = MySqlDbType.UInt64, Value = dataSourceId }],
                eachRowFunc: (reader) =>
                {
                    host = reader.GetString(0);
                    port = reader.GetInt32(1);
                    user = reader.GetString(2);
                    pwd = reader.GetString(3);
                    dbName = reader.GetString(4);
                    charset = reader.GetString(5);
                    maxPoolSize = reader.GetInt32(6);
                    connectionReset = reader.GetBoolean(7);
                    connTimeoutSeconds = reader.GetInt32(8);
                    cmdTimeoutSeconds = reader.GetInt32(9);
                    found = true;
                    return default;
                }
            );
            if (err1.Err())
            {
                Response.Code = 3;
                Response.Message = err1.Message;
                return default;
            }
        }
        if (!found)
        {
            Response.Code = 4;
            Response.Message = $"data source not found, data_source_id={dataSourceId}";
            return default;
        }

        // step 2: 拼接成 connectionString
        var builder = new MySqlConnectionStringBuilder
        {
            Server = host,
            Port = (uint)port,
            Database = dbName,
            UserID = user,
            Password = pwd,
            CharacterSet = charset,
            MaximumPoolSize = (uint)maxPoolSize,
            ConnectionReset = connectionReset,
            ConnectionTimeout = (uint)connTimeoutSeconds,
            DefaultCommandTimeout = (uint)cmdTimeoutSeconds,
            Keepalive = 60,
        };

        // step 3: 连接数据库
        await using var conn = new MySqlConnection(builder.ConnectionString);
        try
        {
            await conn.OpenAsync();
        }
        catch (MySqlException ex)
        {
            Response.Code = 5;
            Response.Message = $"connect to data source failed: {ex.Message}";
            L!.Warn(
                Field.Int64("error_code"u8, ex.Number),
                Field.String("error_message"u8, ex.Message)
            );
            return default;
        }

        // step 4: 根据 table 的名字，读出 information_schema 表中，关于表的列、主键、自增和索引信息
        if (Response.Columns == null)
        {
            Response.Columns = new List<Column>(64);
        }
        var columns = Response.Columns;
        try
        {
            await using var cmd = conn.CreateCommand();
            cmd.CommandText = """
                select
                    c.column_name,
                    c.data_type,
                    c.column_type,
                    c.column_comment,
                    exists (
                        select 1
                        from information_schema.statistics s
                        where s.table_schema = c.table_schema
                          and s.table_name = c.table_name
                          and s.column_name = c.column_name
                          and s.index_name = 'PRIMARY'
                    ) as is_primary_key,
                    instr(lower(c.extra), 'auto_increment') > 0 as is_auto_increment,
                    exists (
                        select 1
                        from information_schema.statistics s
                        where s.table_schema = c.table_schema
                          and s.table_name = c.table_name
                          and s.column_name = c.column_name
                          and s.index_name <> 'PRIMARY'
                          and s.non_unique = 0
                    ) as has_unique_index,
                    exists (
                        select 1
                        from information_schema.statistics s
                        where s.table_schema = c.table_schema
                          and s.table_name = c.table_name
                          and s.column_name = c.column_name
                          and s.index_name <> 'PRIMARY'
                          and s.non_unique = 1
                    ) as has_index
                from information_schema.columns c
                where c.table_schema = @table_schema
                  and c.table_name = @table_name
                order by c.ordinal_position
                """;
            cmd.Parameters.AddWithValue("@table_schema", dbName);
            cmd.Parameters.AddWithValue("@table_name", tableName);
            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                string columnName = reader.GetString(0);
                string dataType = reader.GetString(1);
                string fullColumnType = reader.GetString(2);
                string comment = reader.IsDBNull(3) ? string.Empty : reader.GetString(3);
                ulong bitFlags = 0;
                if (reader.GetBoolean(4))
                {
                    bitFlags |= (ulong)ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY;
                }
                if (reader.GetBoolean(5))
                {
                    bitFlags |= (ulong)ColumnBitFlag.COLUMN_BIT_FLAG_AUTO_INCREMENT;
                }
                if (reader.GetBoolean(6))
                {
                    bitFlags |= (ulong)ColumnBitFlag.COLUMN_BIT_FLAG_UNIQUE_INDEX;
                }
                if (reader.GetBoolean(7))
                {
                    bitFlags |= (ulong)ColumnBitFlag.COLUMN_BIT_FLAG_INDEX;
                }
                columns.Add(new Column
                {
                    Name = columnName,
                    EnglishName = columnName,
                    ColumnType = MapColumnType(dataType, fullColumnType),
                    Comment = comment,
                    BitFlags = bitFlags,
                });
            }
        }
        catch (MySqlException ex)
        {
            Response.Code = 6;
            Response.Message = $"query table meta failed: {ex.Message}";
            L!.Warn(
                Field.Int64("error_code"u8, ex.Number),
                Field.String("error_message"u8, ex.Message)
            );
            return default;
        }

        // step 6: 返回结果
        Response.Code = 0;
        Response.Message = $"read {columns.Count} columns of table {tableName}";
        return default;
    }

    // step 0: 根据 data_source_view_id 从 data_source_views 表读出 data_source_id
    private static async ValueTask<(ulong dataSourceId, Error err)> LoadDataSourceIdAsync(ulong dataSourceViewId)
    {
        ulong dataSourceId = 0;
        bool found = false;

        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            return (0, err);
        }
        using (db)
        {
            var (_, err1) = await db!.ExecuteReaderAsync(
                sql: "select data_source_id from data_source_views where view_id=@view_id limit 1",
                parameters: [new SqlParam { Name = "@view_id", DataType = MySqlDbType.UInt64, Value = dataSourceViewId }],
                eachRowFunc: (reader) =>
                {
                    dataSourceId = reader.GetUInt64(0);
                    found = true;
                    return default;
                }
            );
            if (err1.Err())
            {
                return (0, err1);
            }
        }
        if (!found)
        {
            return (0, Error.WithLoc(1, $"data_source_view not found, data_source_view_id={dataSourceViewId}"));
        }
        return (dataSourceId, default);
    }

    // step 5: 对列的数据类型进行映射
    private static ColumnType MapColumnType(string dataType, string fullColumnType)
    {
        switch (dataType.ToLowerInvariant())
        {
            case "tinyint":
            case "smallint":
            case "mediumint":
            case "int":
            case "integer":
            case "bigint":
            case "year":
                return fullColumnType.Contains("unsigned", StringComparison.OrdinalIgnoreCase)
                    ? ColumnType.COLUMN_TYPE_UINT64
                    : ColumnType.COLUMN_TYPE_INT64;
            case "decimal":
            case "numeric":
            case "float":
            case "double":
            case "real":
                return ColumnType.COLUMN_TYPE_FLOAT64;
            case "tinyblob":
            case "blob":
            case "mediumblob":
            case "longblob":
            case "binary":
            case "varbinary":
                return ColumnType.COLUMN_TYPE_BASE64;
            case "date":
                return ColumnType.COLUMN_TYPE_DATE;
            case "datetime":
            case "timestamp":
                return ColumnType.COLUMN_TYPE_DATETIME;
            case "bool":
            case "boolean":
                return ColumnType.COLUMN_TYPE_BOOL;
            default:
                return ColumnType.COLUMN_TYPE_STRING;
        }
    }
}
