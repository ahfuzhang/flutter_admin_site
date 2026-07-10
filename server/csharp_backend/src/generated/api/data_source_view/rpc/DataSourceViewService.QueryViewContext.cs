#pragma warning disable CS1591 // Missing XML comment for publicly visible type or member

namespace Generated.CSharpBackend.API.V1.DataSourceView.Rpc;

using System.Globalization;
using System.Text;
using QiWa.Common;
using QiWa.KestrelWrap;

using Generated.CSharpBackend.API.V1.DataSourceView;

using global::CSharpBackend.Global;
using QiWa.Mysql;
using MySqlConnector;

class QueryViewContext : ContextBase, QiWa.Common.IResettable, QiWa.KestrelWrap.IRunnable
{
    public ReadonlyQueryViewRequest Request;
    public QueryViewResponse Response;
    //todo: 在这里定义业务处理中的局部变量，从而最终做到 0 alloc

    // 未指定 limit 时的默认分页大小，避免全表扫描
    private const ulong DefaultLimit = 200;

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
        目标：实现一个基于 view 的定义的通用查询功能
        步骤：
        1. 根据 req 中的 view_id 从 data_source_view 表找到记录
           * 获取以下字段：data_source_id, defines
        2. 根据 data_source_id 从 data_sources 表找到记录
           * 得到 connectionString
           * 创建数据库连接对象
        3 根据 defines， 进行 protobuf 解码
        4. req 中的 columns 如果为空，使用 defines 中的 columns
          * 逐个检查 req.Columns 中的字段是否在 defines 中存在，如果不存在，返回错误
        5. 根据 req 中的 filters，构建 where 条件
          * 如果 req 中的 filters 为空，则最终的 sql 中没有 where 条件
          * 遍历 req.Filters 中的每个字段，检查是否在 defines 中存在，如果不存在，返回错误
          * 如果 req 中的 filters 中的字段在 defines 中存在
            * 判断对应的 ColumnType
              * COLUMN_TYPE_INT64/COLUMN_TYPE_UINT64/COLUMN_TYPE_FLOAT64 支持操作符 =,!=,>,>=,<,<=,IN,NOT IN
              * COLUMN_TYPE_STRING 支持操作符 =,!=,LIKE,NOT LIKE,IN,NOT IN
              * COLUMN_TYPE_BOOL 支持操作符 =,!=
              * COLUMN_TYPE_BASE64/COLUMN_TYPE_JSON/COLUMN_TYPE_YAML 不支持任何操作符
              * COLUMN_TYPE_DATE 和 COLUMN_TYPE_DATETIME 的分支先抛出未实现的异常，等我后续的改进
            * 如果操作符是 in 或 not in，则 req.Filters 中的 Values 是一个数组，且数组元素类型要转换成 defines 中的 ColumnType(例如字符串转整型)
            * 不是 in 或 not in 的操作符，则 req.Filters 中的 Value 是一个单值，且类型要转换成 defines 中的 ColumnType(例如字符串转整型)
        6. 根据 req 中的 order_by order by 条件
          6.1 如果 req 中的 order_by 为空，则最终的 sql 中没有 order by 条件
          6.2 遍历 req.Orderby 中的每个字段，检查是否在 defines 中存在，如果不存在，返回错误
        7. 根据 req 中的 start 和 limit 构建 limit 条件
        8. 构建最终的 sql 查询语句
        9. 执行查询，返回结果
          * 所有数据按照列放到 map 之中:
            * key 是列名，value 是一个数组，数组元素类型要转换成 defines 中的 ColumnType(例如字符串转整型)
            * values 的长度，与记录数相同。（这里相当于把按行存储转换成为了按列存储）
            * 把 mysql 的各种数据类型，映射到 StoreByDataType 这个结构中：
              * string_values 存放：string, json, yaml, base64 等类型
              * int64_values 存放：int64, date, datetime 等类型
              * uint64_values 存放：uint64 类型
              * float64_values 存放：float64 类型
              * bool_values 存放：bool 类型
              * 如果发现例外的情况，请停下告诉我
        10. 返回结果给 rsp
        (分成多个函数，每个函数不要超过 120 行)
        (注释不要删除)
        */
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

        // ref var 不能跨越 async 方法中的 await 边界使用，这里先把需要的值拷贝到局部变量。
        ulong viewId = Request.ViewId;
        List<string> reqColumns = Request.Columns ?? new List<string>();
        List<ReadonlyFilter> reqFilters = Request.Filters ?? new List<ReadonlyFilter>();
        List<ReadonlyOrderBy> reqOrderBy = Request.OrderBy ?? new List<ReadonlyOrderBy>();
        ulong start = Request.Start;
        ulong limit = Request.Limit == 0 ? DefaultLimit : Request.Limit;

        if (viewId == 0)
        {
            Response.Code = 1;
            Response.Message = "view_id is required";
            return default;
        }

        // step 1: 根据 view_id 找到 data_source_id 和 defines
        var (dataSourceId, defines, loadErr) = await LoadViewAsync(viewId);
        if (loadErr.Err())
        {
            Response.Code = 2;
            Response.Message = loadErr.Message;
            return default;
        }
        if (defines.Columns == null || defines.Columns.Count == 0)
        {
            Response.Code = 3;
            Response.Message = $"view {viewId} has no columns defined";
            return default;
        }
        View dst = default;
        defines.Clone(ref dst);
        Response.Defines = dst;  // 同时也返回 view 的定义
        //
        var definedColumns = new Dictionary<string, ColumnType>(defines.Columns.Count);
        foreach (var c in defines.Columns)
        {
            definedColumns[c.Name] = c.ColumnType;
        }

        // step 4: 确定要查询的列
        var (selectedColumns, columnsErr) = ResolveColumns(reqColumns, defines, definedColumns);
        if (columnsErr.Err())
        {
            Response.Code = 4;
            Response.Message = columnsErr.Message;
            return default;
        }

        // step 5: 构建 where 条件
        var sqlParams = new List<(string Name, object Value)>();
        var (whereClause, whereErr) = BuildWhereClause(reqFilters, definedColumns, sqlParams);  // 构造好了 where 语句
        if (whereErr.Err())
        {
            Response.Code = 5;
            Response.Message = whereErr.Message;
            return default;
        }
        // 查询总数：快照 where 参数后并发发起，与主查询共享等待时间
        var countSqlParams = new List<(string Name, object Value)>(sqlParams);
        string countSql = BuildCountSql(defines.Table, whereClause);
        var countTask = QueryTotalCountInternalAsync(dataSourceId, countSql, countSqlParams);

        // step 6: 构建 order by 条件
        var (orderByClause, orderByErr) = BuildOrderByClause(reqOrderBy, definedColumns);
        if (orderByErr.Err())
        {
            Response.Code = 6;
            Response.Message = orderByErr.Message;
            return default;
        }

        // step 7,8: 构建最终的 sql（含 limit 条件）
        string sql = BuildFinalSql(defines.Table, selectedColumns, whereClause, orderByClause, sqlParams, start, limit);

        // step 2: 根据 data_source_id 打开动态数据库连接
        var (conn, connErr) = await OpenDataSourceConnectionAsync(dataSourceId);
        if (connErr.Err())
        {
            Response.Code = 7;
            Response.Message = connErr.Message;
            return default;
        }
        await using var _ = conn;

        // step 9: 执行查询，按列填充结果
        var execErr = await ExecuteQueryAsync(conn!, sql, sqlParams, selectedColumns, definedColumns);
        if (execErr.Err())
        {
            Response.Code = 8;
            Response.Message = execErr.Message;
            return default;
        }

        var (totalCount, countErr) = await countTask;
        if (countErr.Err())
        {
            Response.Code = 9;
            Response.Message = countErr.Message;
            return default;
        }
        Response.TotalCount = totalCount;

        Response.Message = $"ok, row group count={selectedColumns.Count}";
        return default;
    }

    // step 1: 根据 view_id 从 data_source_views 表读出 data_source_id 和 defines(protobuf 解码后)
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

    // step 2: 根据 data_source_id 从 data_sources 表读取连接信息，并打开一个动态数据库连接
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

    // step 4: req.Columns 为空则使用 defines 的全部列，否则校验每一列都在 defines 中存在
    private static (List<string> columns, Error err) ResolveColumns(
        List<string> requestedColumns, ReadonlyView defines, Dictionary<string, ColumnType> definedColumns)
    {
        if (requestedColumns.Count == 0)
        {
            var all = new List<string>(defines.Columns.Count);
            foreach (var c in defines.Columns)
            {
                all.Add(c.Name);
            }
            return (all, default);
        }
        foreach (var col in requestedColumns)
        {
            if (!definedColumns.ContainsKey(col))
            {
                return (requestedColumns, Error.WithLoc(1, $"column not defined in view: {col}"));
            }
        }
        return (requestedColumns, default);
    }

    // step 5: 根据 filters 构建 where 子句，同时把参数值追加到 sqlParams 中
    private static (string whereClause, Error err) BuildWhereClause(
        List<ReadonlyFilter> filters, Dictionary<string, ColumnType> definedColumns, List<(string Name, object Value)> sqlParams)
    {
        if (filters.Count == 0)
        {
            return (string.Empty, default);
        }
        var sb = new StringBuilder();
        for (int i = 0; i < filters.Count; i++)
        {
            var f = filters[i];
            if (!definedColumns.TryGetValue(f.ColumnName, out var colType))
            {
                return (string.Empty, Error.WithLoc(1, $"filter column not defined in view: {f.ColumnName}"));
            }
            if (colType == ColumnType.COLUMN_TYPE_DATE || colType == ColumnType.COLUMN_TYPE_DATETIME)
            {
                throw new NotImplementedException($"filtering on DATE/DATETIME columns is not implemented yet: {f.ColumnName}");
            }
            // 确认操作符是否合法
            var opErr = ValidateOperatorForType(f.Op, colType, f.ColumnName);
            if (opErr.Err())
            {
                return (string.Empty, opErr);
            }

            if (i > 0) sb.Append(" AND ");
            string ident = QuoteIdent(f.ColumnName);
            string opSql = MapOperator(f.Op);  // 内部不需要空格
            if (f.Op == Operator.OPERATOR_IN || f.Op == Operator.OPERATOR_NOT_IN)
            {
                if (f.Values == null || f.Values.Count == 0)
                {
                    return (string.Empty, Error.WithLoc(2, $"filter {f.ColumnName} with IN/NOT IN requires values"));
                }
                var placeholders = new List<string>(f.Values.Count);
                for (int j = 0; j < f.Values.Count; j++)
                {
                    var (val, convErr) = ConvertFilterValue(f.Values[j], colType);
                    if (convErr.Err())
                    {
                        return (string.Empty, convErr);
                    }
                    string pname = $"@f{i}_{j}";
                    placeholders.Add(pname);
                    sqlParams.Add((pname, val!));
                }
                sb.Append(ident).Append(' ').Append(opSql).Append(" (").Append(string.Join(", ", placeholders)).Append(')');
            }
            else
            {
                var (val, convErr) = ConvertFilterValue(f.Value, colType);
                if (convErr.Err())
                {
                    return (string.Empty, convErr);
                }
                if (f.Op == Operator.OPERATOR_LIKE || f.Op == Operator.OPERATOR_NOT_LIKE)
                {
                    // 模糊匹配：包装成 %str%；值仍通过参数化传入，只需转义 LIKE 的通配符
                    val = BuildLikePattern((string)val!);
                }
                string pname = $"@f{i}";
                sqlParams.Add((pname, val!));
                sb.Append(ident).Append(' ').Append(opSql).Append(' ').Append(pname);
            }
        }
        return (sb.ToString(), default);
    }

    // step 6: 根据 order_by 构建 order by 子句
    private static (string orderByClause, Error err) BuildOrderByClause(
        List<ReadonlyOrderBy> orderBy, Dictionary<string, ColumnType> definedColumns)
    {
        if (orderBy.Count == 0)
        {
            return (string.Empty, default);
        }
        var parts = new List<string>(orderBy.Count);
        foreach (var o in orderBy)
        {
            if (!definedColumns.ContainsKey(o.ColumnName))
            {
                return (string.Empty, Error.WithLoc(1, $"order_by column not defined in view: {o.ColumnName}"));
            }
            parts.Add($"{QuoteIdent(o.ColumnName)} {(o.Asc ? "ASC" : "DESC")}");
        }
        return (string.Join(", ", parts), default);
    }

    // step 7,8: 拼出最终的 sql，limit 条件也用参数化的方式传入
    private static string BuildFinalSql(
        string table, List<string> columns, string whereClause, string orderByClause,
        List<(string Name, object Value)> sqlParams, ulong start, ulong limit)
    {
        var sb = new StringBuilder();
        sb.Append("SELECT ");
        for (int i = 0; i < columns.Count; i++)
        {
            if (i > 0) sb.Append(", ");
            sb.Append(QuoteIdent(columns[i]));
        }
        sb.Append(" FROM ").Append(QuoteIdent(table));
        if (!string.IsNullOrEmpty(whereClause))
        {
            sb.Append(" WHERE ").Append(whereClause);
        }
        if (!string.IsNullOrEmpty(orderByClause))
        {
            sb.Append(" ORDER BY ").Append(orderByClause);
        }
        sqlParams.Add(("@__start", start));
        sqlParams.Add(("@__limit", limit));
        sb.Append(" LIMIT @__start, @__limit");
        return sb.ToString();
    }

    /*
    public class StoreByDataTypeWrapper
    {
        public StoreByDataType Value;
    }
    */

    // step 9: 执行查询，把结果按列填充到 Response.Data 中
    private async ValueTask<Error> ExecuteQueryAsync(
        MySqlConnection conn, string sql, List<(string Name, object Value)> sqlParams,
        List<string> columns, Dictionary<string, ColumnType> definedColumns)
    {
        Response.Data ??= new Dictionary<string, StoreByDataTypeWrapper>(columns.Count);
        foreach (var col in columns)
        {
            Response.Data[col] = new StoreByDataTypeWrapper { Value = new StoreByDataType() };
        }
        try
        {
            await using var cmd = conn.CreateCommand();
            cmd.CommandText = sql;
            foreach (var p in sqlParams)
            {
                cmd.Parameters.AddWithValue(p.Name, p.Value);
            }
            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                for (int i = 0; i < columns.Count; i++)
                {
                    var wrapper = Response.Data[columns[i]];
                    AppendColumnValue(reader, i, definedColumns[columns[i]], ref wrapper.Value);
                }
            }
        }
        catch (MySqlException ex)
        {
            L!.Warn(
                Field.Int64("error_code"u8, ex.Number),
                Field.String("error_message"u8, ex.Message)
            );
            return Error.WithLoc(ex.Number==0?1:(UInt32)(ex.Number), $"query view failed: {ex.Message}");
        }
        return default;
    }

    // 按照 defines 中的 ColumnType，把一列的值追加到对应的 StoreByDataType 数组中
    private static void AppendColumnValue(MySqlDataReader reader, int ordinal, ColumnType colType, ref StoreByDataType target)
    {
        bool isNull = reader.IsDBNull(ordinal);
        switch (colType)
        {
            case ColumnType.COLUMN_TYPE_STRING:
            case ColumnType.COLUMN_TYPE_JSON:
            case ColumnType.COLUMN_TYPE_YAML:
                target.StringValues ??= new List<string>();
                target.StringValues.Add(isNull ? string.Empty : reader.GetString(ordinal));
                break;
            case ColumnType.COLUMN_TYPE_BASE64:
                target.StringValues ??= new List<string>();
                target.StringValues.Add(isNull ? string.Empty : Convert.ToBase64String((byte[])reader.GetValue(ordinal)));
                break;
            case ColumnType.COLUMN_TYPE_INT64:
                target.Int64Values ??= new List<long>();
                target.Int64Values.Add(isNull ? 0L : reader.GetInt64(ordinal));
                break;
            case ColumnType.COLUMN_TYPE_DATE:
            case ColumnType.COLUMN_TYPE_DATETIME:
                target.Int64Values ??= new List<long>();
                target.Int64Values.Add(isNull ? 0L : new DateTimeOffset(reader.GetDateTime(ordinal), TimeSpan.Zero).ToUnixTimeSeconds());
                break;
            case ColumnType.COLUMN_TYPE_UINT64:
                target.Uint64Values ??= new List<ulong>();
                target.Uint64Values.Add(isNull ? 0UL : reader.GetUInt64(ordinal));
                break;
            case ColumnType.COLUMN_TYPE_FLOAT64:
                target.Float64Values ??= new List<double>();
                target.Float64Values.Add(isNull ? 0.0 : reader.GetDouble(ordinal));
                break;
            case ColumnType.COLUMN_TYPE_BOOL:
                target.BoolValues ??= new List<bool>();
                target.BoolValues.Add(!isNull && reader.GetBoolean(ordinal));
                break;
            default:
                // defines 中不应该出现 COLUMN_TYPE_UNSPECIFIED，出现说明数据异常，直接抛出让调用方感知
                throw new NotSupportedException($"unexpected column type when reading query result: {colType}");
        }
    }

    // 校验某种 ColumnType 是否支持给定的操作符
    private static Error ValidateOperatorForType(Operator op, ColumnType colType, string columnName)
    {
        switch (colType)
        {
            case ColumnType.COLUMN_TYPE_INT64:
            case ColumnType.COLUMN_TYPE_UINT64:
            case ColumnType.COLUMN_TYPE_FLOAT64:
                switch (op)
                {
                    case Operator.OPERATOR_EQUAL:
                    case Operator.OPERATOR_NOT_EQUAL:
                    case Operator.OPERATOR_GREATER_THAN:
                    case Operator.OPERATOR_GREATER_THAN_OR_EQUAL:
                    case Operator.OPERATOR_LESS_THAN:
                    case Operator.OPERATOR_LESS_THAN_OR_EQUAL:
                    case Operator.OPERATOR_IN:
                    case Operator.OPERATOR_NOT_IN:
                        return default;
                    default:
                        return Error.WithLoc(1, $"operator {op} not supported for numeric column: {columnName}");
                }
            case ColumnType.COLUMN_TYPE_STRING:
                switch (op)
                {
                    case Operator.OPERATOR_EQUAL:
                    case Operator.OPERATOR_NOT_EQUAL:
                    case Operator.OPERATOR_LIKE:
                    case Operator.OPERATOR_NOT_LIKE:
                    case Operator.OPERATOR_IN:
                    case Operator.OPERATOR_NOT_IN:
                        return default;
                    default:
                        return Error.WithLoc(2, $"operator {op} not supported for string column: {columnName}");
                }
            case ColumnType.COLUMN_TYPE_BOOL:
                switch (op)
                {
                    case Operator.OPERATOR_EQUAL:
                    case Operator.OPERATOR_NOT_EQUAL:
                        return default;
                    default:
                        return Error.WithLoc(3, $"operator {op} not supported for bool column: {columnName}");
                }
            case ColumnType.COLUMN_TYPE_BASE64:
            case ColumnType.COLUMN_TYPE_JSON:
            case ColumnType.COLUMN_TYPE_YAML:
                return Error.WithLoc(4, $"column does not support filtering: {columnName}");
            default:
                return Error.WithLoc(5, $"unsupported column type for filtering: {columnName}");
        }
    }

    // 把 Operator 映射成 sql 操作符
    private static string MapOperator(Operator op) => op switch
    {
        Operator.OPERATOR_EQUAL => "=",
        Operator.OPERATOR_NOT_EQUAL => "!=",
        Operator.OPERATOR_GREATER_THAN => ">",
        Operator.OPERATOR_GREATER_THAN_OR_EQUAL => ">=",
        Operator.OPERATOR_LESS_THAN => "<",
        Operator.OPERATOR_LESS_THAN_OR_EQUAL => "<=",
        Operator.OPERATOR_LIKE => "LIKE",
        Operator.OPERATOR_NOT_LIKE => "NOT LIKE",
        Operator.OPERATOR_IN => "IN",
        Operator.OPERATOR_NOT_IN => "NOT IN",
        _ => "=",
    };

    // 把 filter 中的字符串值，按照 ColumnType 转换成对应的 .net 类型，供 SQL 参数使用
    private static (object? value, Error err) ConvertFilterValue(string raw, ColumnType colType)
    {
        switch (colType)
        {
            case ColumnType.COLUMN_TYPE_INT64:
                return long.TryParse(raw, NumberStyles.Integer, CultureInfo.InvariantCulture, out var l)
                    ? (l, default) : (null, Error.WithLoc(1, $"invalid int64 value: {raw}"));
            case ColumnType.COLUMN_TYPE_UINT64:
                return ulong.TryParse(raw, NumberStyles.Integer, CultureInfo.InvariantCulture, out var u)
                    ? (u, default) : (null, Error.WithLoc(2, $"invalid uint64 value: {raw}"));
            case ColumnType.COLUMN_TYPE_FLOAT64:
                return double.TryParse(raw, NumberStyles.Float, CultureInfo.InvariantCulture, out var d)
                    ? (d, default) : (null, Error.WithLoc(3, $"invalid float64 value: {raw}"));
            case ColumnType.COLUMN_TYPE_STRING:
                return (raw, default);
            case ColumnType.COLUMN_TYPE_BOOL:
                if (raw == "1" || string.Equals(raw, "true", StringComparison.OrdinalIgnoreCase)) return (true, default);
                if (raw == "0" || string.Equals(raw, "false", StringComparison.OrdinalIgnoreCase)) return (false, default);
                return (null, Error.WithLoc(4, $"invalid bool value: {raw}"));
            default:
                return (null, Error.WithLoc(5, $"unsupported column type for filter value conversion: {colType}"));
        }
    }

    // 对标识符（表名/列名）做反引号转义，防止注入
    private static string QuoteIdent(string name) => "`" + name.Replace("`", "``") + "`";

    // 构建 LIKE 的模糊匹配 pattern：%str%。
    // 用户输入中的 \ % _ 是 LIKE 的通配符/转义符，需要转义成字面量，避免用户输入干扰匹配语义
    private static string BuildLikePattern(string raw)
    {
        var sb = new StringBuilder(raw.Length + 4);
        sb.Append('%');
        foreach (var ch in raw)
        {
            if (ch == '\\' || ch == '%' || ch == '_')
            {
                sb.Append('\\');
            }
            sb.Append(ch);
        }
        sb.Append('%');
        return sb.ToString();
    }

    // 构建 count sql（不含 limit）
    private static string BuildCountSql(string table, string whereClause)
    {
        var sb = new StringBuilder();
        sb.Append("SELECT COUNT(1) FROM ").Append(QuoteIdent(table));
        if (!string.IsNullOrEmpty(whereClause))
            sb.Append(" WHERE ").Append(whereClause);
        return sb.ToString();
    }

    // 在独立连接上执行 count 查询，与主查询并发
    private async ValueTask<(ulong totalCount, Error err)> QueryTotalCountInternalAsync(
        ulong dataSourceId, string countSql, List<(string Name, object Value)> sqlParams)
    {
        var (conn, connErr) = await OpenDataSourceConnectionAsync(dataSourceId);
        if (connErr.Err())
            return (0, connErr);
        await using var _ = conn;
        try
        {
            await using var cmd = conn!.CreateCommand();
            cmd.CommandText = countSql;
            foreach (var p in sqlParams)
                cmd.Parameters.AddWithValue(p.Name, p.Value);
            var result = await cmd.ExecuteScalarAsync();
            return (Convert.ToUInt64(result), default);
        }
        catch (MySqlException ex)
        {
            L!.Warn(
                Field.Int64("error_code"u8, ex.Number),
                Field.String("error_message"u8, ex.Message)
            );
            return (0, Error.WithLoc(ex.Number == 0 ? 1 : (UInt32)(ex.Number), $"count query failed: {ex.Message}"));
        }
    }
}
