#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSourceView.Rpc;

using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSourceView;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

class UpdateToViewContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyUpdateToViewRequest Request;
    public UpdateToViewResponse Response;
    //todo: 在这里定义业务处理中的局部变量，从而最终做到 0 alloc

    // 单条批量语句最多携带的行数，超过则拆分成多条语句分批执行，避免 sql 过长
    private const int MaxRowsPerStatement = 500;

    public new void Reset()
    {
        base.Reset();
        Request.Reset();
        Response.Reset();
        //todo: 局部变量的 reset 写在这里
    }

    public async ValueTask<Error> RunAsync()
    {
        /*
        目标：实现基于 view 定义的通用更新功能
        步骤：
        1. 鉴权：检查 session 是否存在且未过期
        2. 根据 req 中的 view_id 从 data_source_views 表找到记录，得到 data_source_id 和 defines
        3. 根据 defines 中每列的 bit_flags 区分主键列（用于 WHERE 定位记录）与普通列（用于 SET 更新）
        4. 校验 req.Data 中的每个列名都在 defines 中存在，值存放在正确的数组中，且所有列的行数一致；
           要求至少包含一个主键列（否则无法定位记录、避免全表更新），且至少包含一个待更新的普通列
        5. 根据 defines 中的 ColumnType，确定每一列的值存放在 StoreByDataType 的哪个数组中：
           * string_values 存放：string, json, yaml, base64 等类型
           * int64_values 存放：int64, date, datetime 等类型（date/datetime 为 unix 秒）
           * uint64_values 存放：uint64 类型
           * float64_values 存放：float64 类型
           * bool_values 存放：bool 类型
           数组长度为 n 代表要更新 n 行记录，所有列的长度必须一致
        6. 逐行构造 UPDATE ... SET ... WHERE 主键 语句（参数化，防注入），行数过多时分批执行
        7. 根据 data_source_id 打开动态数据库连接，执行更新
        8. 累加每一批的 affected rows，通过 updated_count 返回
        */
        ref readonly var req = ref Request;
        // step 1: 鉴权：检查 session 是否存在且未过期（不要求管理员）
        (bool sessionOk, User? _user) = OnlineUsers.GetValidUser(req.SessionId);
        if (!sessionOk)
        {
            Response.Code = 3;
            Response.Message = "permission denied: invalid or expired session";
            L!.Warn(
                Field.String("error_message"u8, "UpdateToView denied: invalid or expired session")
            );
            return default;
        }

        // ref var 不能跨越 async 方法中的 await 边界使用，这里先把需要的值拷贝到局部变量。
        ulong viewId = Request.ViewId;
        Dictionary<string, ReadonlyStoreByDataTypeWrapper> data =
            Request.Data ?? new Dictionary<string, ReadonlyStoreByDataTypeWrapper>();

        if (viewId == 0)
        {
            Response.Code = 1;
            Response.Message = "view_id is required";
            return default;
        }
        if (data.Count == 0)
        {
            Response.Code = 2;
            Response.Message = "data is required";
            return default;
        }

        // step 2: 根据 view_id 找到 data_source_id 和 defines
        var (dataSourceId, defines, loadErr) = await LoadViewAsync(viewId);
        if (loadErr.Err())
        {
            Response.Code = 4;
            Response.Message = loadErr.Message;
            return default;
        }
        if (defines.Columns == null || defines.Columns.Count == 0)
        {
            Response.Code = 5;
            Response.Message = $"view {viewId} has no columns defined";
            return default;
        }
        // step 3: 建立列名->类型的映射，并收集主键列
        var definedColumns = new Dictionary<string, ColumnType>(defines.Columns.Count);
        var primaryKeys = new HashSet<string>();
        foreach (var c in defines.Columns)
        {
            definedColumns[c.Name] = c.ColumnType;
            if ((c.BitFlags & (ulong)ColumnBitFlag.COLUMN_BIT_FLAG_PRIMARY_KEY) != 0)
            {
                primaryKeys.Add(c.Name);
            }
        }

        // step 4,5: 校验列名和列值，区分 SET 列与 WHERE 列，并确定要更新的行数
        var (setColumns, whereColumns, rowCount, validateErr) = ValidateUpdateData(data, definedColumns, primaryKeys);
        if (validateErr.Err())
        {
            Response.Code = 6;
            Response.Message = validateErr.Message;
            return default;
        }

        // step 7: 根据 data_source_id 打开动态数据库连接
        var (conn, connErr) = await OpenDataSourceConnectionAsync(dataSourceId);
        if (connErr.Err())
        {
            Response.Code = 7;
            Response.Message = connErr.Message;
            return default;
        }
        await using var _ = conn;

        // step 6,8: 分批构造并执行 update 语句，累加 affected rows
        var (updatedCount, execErr) = await ExecuteUpdateAsync(conn!, defines.Table, setColumns, whereColumns, data, definedColumns, rowCount);
        Response.UpdatedCount = updatedCount;
        if (execErr.Err())
        {
            Response.Code = 8;
            Response.Message = execErr.Message;
            return default;
        }

        Response.Code = 0;
        Response.Message = $"ok, updated {updatedCount} rows";
        return default;
    }

    // step 2: 根据 view_id 从 data_source_views 表读出 data_source_id 和 defines(protobuf 解码后)
    private async ValueTask<(ulong dataSourceId, ReadonlyView defines, Error err)> LoadViewAsync(ulong viewId)
    {
        ulong dataSourceId = 0;
        ReadonlyView defines = default;
        bool found = false;
        Error decodeErr = default;

        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            return (0, defines, err);
        }
        using (db)
        {
            var (_, err1) = await db!.ExecuteReaderAsync(
                sql: "select data_source_id, defines from data_source_views where view_id=@view_id limit 1",
                parameters: [new SqlParam { Name = "@view_id", DataType = MySqlDbType.UInt64, Value = viewId }],
                eachRowFunc: (reader) =>
                {
                    dataSourceId = reader.GetUInt64(0);
                    if (!reader.IsDBNull(1))
                    {
                        var definesBytes = (byte[])reader.GetValue(1)!;
                        decodeErr = defines.FromProtobuf(definesBytes);
                        if (decodeErr.Err()) return decodeErr;
                    }
                    found = true;
                    return default;
                }
            );
            if (err1.Err())
            {
                return (0, defines, err1);
            }
        }
        if (decodeErr.Err())
        {
            return (0, defines, decodeErr);
        }
        if (!found)
        {
            return (0, defines, Error.WithLoc(1, $"data_source_view not found, view_id={viewId}"));
        }
        return (dataSourceId, defines, default);
    }

    // step 7: 根据 data_source_id 从 data_sources 表读取连接信息，并打开一个动态数据库连接
    private async ValueTask<(MySqlConnection? conn, Error err)> OpenDataSourceConnectionAsync(ulong dataSourceId)
    {
        string host = string.Empty, user = string.Empty, pwd = string.Empty, dbName = string.Empty, charset = string.Empty;
        int port = 0, maxPoolSize = 0, connTimeoutSeconds = 0, cmdTimeoutSeconds = 0;
        bool connectionReset = false;
        bool found = false;

        (Connection? db, Error err) = await DbPool.Pool!.GetAsync();
        if (err.Err())
        {
            return (null, err);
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
                return (null, err1);
            }
        }
        if (!found)
        {
            return (null, Error.WithLoc(2, $"data source not found, data_source_id={dataSourceId}"));
        }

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

        var conn = new MySqlConnection(builder.ConnectionString);
        try
        {
            await conn.OpenAsync();
        }
        catch (MySqlException ex)
        {
            await conn.DisposeAsync();
            L!.Warn(
                Field.Int64("error_code"u8, ex.Number),
                Field.String("error_message"u8, ex.Message)
            );
            return (null, Error.WithLoc(3, $"connect to data source failed: {ex.Message}"));
        }
        return (conn, default);
    }

    // step 4,5: 校验 data 中的列名都在 defines 中存在、值存放在正确的数组中、且所有列行数一致；
    // 同时把列区分为 SET 列（普通列）与 WHERE 列（主键列）
    private static (List<string> setColumns, List<string> whereColumns, int rowCount, Error err) ValidateUpdateData(
        Dictionary<string, ReadonlyStoreByDataTypeWrapper> data,
        Dictionary<string, ColumnType> definedColumns,
        HashSet<string> primaryKeys)
    {
        var setColumns = new List<string>(data.Count);
        var whereColumns = new List<string>();
        int rowCount = -1;
        foreach (var kv in data)
        {
            if (!definedColumns.TryGetValue(kv.Key, out var colType))
            {
                return (setColumns, whereColumns, 0, Error.WithLoc(1, $"column not defined in view: {kv.Key}"));
            }
            if (kv.Value == null)
            {
                return (setColumns, whereColumns, 0, Error.WithLoc(2, $"column {kv.Key} has no values"));
            }
            var (count, countErr) = GetColumnRowCount(kv.Key, kv.Value.Value, colType);
            if (countErr.Err())
            {
                return (setColumns, whereColumns, 0, countErr);
            }
            if (rowCount == -1)
            {
                rowCount = count;
            }
            else if (rowCount != count)
            {
                return (setColumns, whereColumns, 0, Error.WithLoc(3, $"column {kv.Key} has {count} values, but other columns have {rowCount}"));
            }
            if (primaryKeys.Contains(kv.Key))
            {
                whereColumns.Add(kv.Key);
            }
            else
            {
                setColumns.Add(kv.Key);
            }
        }
        if (rowCount <= 0)
        {
            return (setColumns, whereColumns, 0, Error.WithLoc(4, "no rows to update"));
        }
        if (whereColumns.Count == 0)
        {
            return (setColumns, whereColumns, 0, Error.WithLoc(5, "no primary key column provided, cannot locate rows to update"));
        }
        if (setColumns.Count == 0)
        {
            return (setColumns, whereColumns, 0, Error.WithLoc(6, "no non-primary-key column provided, nothing to update"));
        }
        return (setColumns, whereColumns, rowCount, default);
    }

    // 按照 defines 中的 ColumnType，取出该列的值数组长度（即行数）
    private static (int count, Error err) GetColumnRowCount(string columnName, ReadonlyStoreByDataType values, ColumnType colType)
    {
        switch (colType)
        {
            case ColumnType.COLUMN_TYPE_STRING:
            case ColumnType.COLUMN_TYPE_JSON:
            case ColumnType.COLUMN_TYPE_YAML:
            case ColumnType.COLUMN_TYPE_BASE64:
                if (values.StringValues == null || values.StringValues.Count == 0)
                    return (0, Error.WithLoc(1, $"column {columnName} expects string_values, but it is empty"));
                return (values.StringValues.Count, default);
            case ColumnType.COLUMN_TYPE_INT64:
            case ColumnType.COLUMN_TYPE_DATE:
            case ColumnType.COLUMN_TYPE_DATETIME:
                if (values.Int64Values == null || values.Int64Values.Count == 0)
                    return (0, Error.WithLoc(2, $"column {columnName} expects int64_values, but it is empty"));
                return (values.Int64Values.Count, default);
            case ColumnType.COLUMN_TYPE_UINT64:
                if (values.Uint64Values == null || values.Uint64Values.Count == 0)
                    return (0, Error.WithLoc(3, $"column {columnName} expects uint64_values, but it is empty"));
                return (values.Uint64Values.Count, default);
            case ColumnType.COLUMN_TYPE_FLOAT64:
                if (values.Float64Values == null || values.Float64Values.Count == 0)
                    return (0, Error.WithLoc(4, $"column {columnName} expects float64_values, but it is empty"));
                return (values.Float64Values.Count, default);
            case ColumnType.COLUMN_TYPE_BOOL:
                if (values.BoolValues == null || values.BoolValues.Count == 0)
                    return (0, Error.WithLoc(5, $"column {columnName} expects bool_values, but it is empty"));
                return (values.BoolValues.Count, default);
            default:
                return (0, Error.WithLoc(6, $"unsupported column type for update: {columnName}"));
        }
    }

    // 按照 defines 中的 ColumnType，取出该列第 row 行的值，转换成 SQL 参数可用的 .net 类型
    private static (object value, Error err) GetCellValue(string columnName, ReadonlyStoreByDataType values, ColumnType colType, int row)
    {
        switch (colType)
        {
            case ColumnType.COLUMN_TYPE_STRING:
            case ColumnType.COLUMN_TYPE_JSON:
            case ColumnType.COLUMN_TYPE_YAML:
                return (values.StringValues![row], default);
            case ColumnType.COLUMN_TYPE_BASE64:
                // base64 类型：请求中是 base64 字符串，落库时解码成二进制
                try
                {
                    return (Convert.FromBase64String(values.StringValues![row]), default);
                }
                catch (FormatException)
                {
                    return (string.Empty, Error.WithLoc(1, $"column {columnName} row {row}: invalid base64 value"));
                }
            case ColumnType.COLUMN_TYPE_INT64:
                return (values.Int64Values![row], default);
            case ColumnType.COLUMN_TYPE_DATE:
            case ColumnType.COLUMN_TYPE_DATETIME:
                // date/datetime 类型：请求中是 unix 秒，落库时转换成 DateTime（UTC）
                return (DateTimeOffset.FromUnixTimeSeconds(values.Int64Values![row]).UtcDateTime, default);
            case ColumnType.COLUMN_TYPE_UINT64:
                return (values.Uint64Values![row], default);
            case ColumnType.COLUMN_TYPE_FLOAT64:
                return (values.Float64Values![row], default);
            case ColumnType.COLUMN_TYPE_BOOL:
                return (values.BoolValues![row], default);
            default:
                return (string.Empty, Error.WithLoc(2, $"unsupported column type for update: {columnName}"));
        }
    }

    // step 6: 构造一批行的 update 语句（参数化），行区间为 [rowStart, rowEnd)。
    // 每一行生成一条独立的 UPDATE `table` SET ... WHERE ...; 语句，用分号拼接为一个批量命令。
    private static (string sql, Error err) BuildUpdateSql(
        string table, List<string> setColumns, List<string> whereColumns,
        Dictionary<string, ReadonlyStoreByDataTypeWrapper> data,
        Dictionary<string, ColumnType> definedColumns, int rowStart, int rowEnd,
        List<(string Name, object Value)> sqlParams)
    {
        var sb = new StringBuilder();
        string quotedTable = QuoteIdent(table);
        for (int r = rowStart; r < rowEnd; r++)
        {
            sb.Append("UPDATE ").Append(quotedTable).Append(" SET ");
            for (int i = 0; i < setColumns.Count; i++)
            {
                if (i > 0) sb.Append(", ");
                var (val, err) = GetCellValue(setColumns[i], data[setColumns[i]].Value, definedColumns[setColumns[i]], r);
                if (err.Err())
                {
                    return (string.Empty, err);
                }
                string pname = $"@r{r}_s{i}";
                sqlParams.Add((pname, val));
                sb.Append(QuoteIdent(setColumns[i])).Append('=').Append(pname);
            }
            sb.Append(" WHERE ");
            for (int j = 0; j < whereColumns.Count; j++)
            {
                if (j > 0) sb.Append(" AND ");
                var (val, err) = GetCellValue(whereColumns[j], data[whereColumns[j]].Value, definedColumns[whereColumns[j]], r);
                if (err.Err())
                {
                    return (string.Empty, err);
                }
                string pname = $"@r{r}_w{j}";
                sqlParams.Add((pname, val));
                sb.Append(QuoteIdent(whereColumns[j])).Append('=').Append(pname);
            }
            sb.Append("; ");
        }
        return (sb.ToString(), default);
    }

    // step 6,8: 分批执行 update 语句，累加 affected rows
    private async ValueTask<(ulong updatedCount, Error err)> ExecuteUpdateAsync(
        MySqlConnection conn, string table, List<string> setColumns, List<string> whereColumns,
        Dictionary<string, ReadonlyStoreByDataTypeWrapper> data,
        Dictionary<string, ColumnType> definedColumns, int rowCount)
    {
        ulong updatedCount = 0;
        var sqlParams = new List<(string Name, object Value)>((setColumns.Count + whereColumns.Count) * Math.Min(rowCount, MaxRowsPerStatement));
        for (int rowStart = 0; rowStart < rowCount; rowStart += MaxRowsPerStatement)
        {
            int rowEnd = Math.Min(rowStart + MaxRowsPerStatement, rowCount);
            sqlParams.Clear();
            var (sql, buildErr) = BuildUpdateSql(table, setColumns, whereColumns, data, definedColumns, rowStart, rowEnd, sqlParams);
            if (buildErr.Err())
            {
                return (updatedCount, buildErr);
            }
            try
            {
                await using var cmd = conn.CreateCommand();
                cmd.CommandText = sql;
                foreach (var p in sqlParams)
                {
                    cmd.Parameters.AddWithValue(p.Name, p.Value);
                }
                int affected = await cmd.ExecuteNonQueryAsync();
                updatedCount += (ulong)affected;  // 更新成功后，累加 affected rows
            }
            catch (MySqlException ex)
            {
                L!.Warn(
                    Field.Int64("error_code"u8, ex.Number),
                    Field.String("error_message"u8, ex.Message)
                );
                return (updatedCount, Error.WithLoc(ex.Number == 0 ? 1 : (UInt32)(ex.Number), $"update to view failed: {ex.Message}"));
            }
        }
        return (updatedCount, default);
    }

    // 对标识符（表名/列名）做反引号转义，防止注入
    private static string QuoteIdent(string name) => "`" + name.Replace("`", "``") + "`";
}
