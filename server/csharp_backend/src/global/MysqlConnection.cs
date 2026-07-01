namespace CSharpBackend.Global;

using MySqlConnector;
using CSharpBackend.Config;

public static class MySqlDb
{
    private static string _connectionString = string.Empty;

    // Call once at startup after AppConfig.Load().
    public static Error InitMysql()
    {
        var dsn = AppConfig.Configs.AddminSiteBackend.Mysql.Dsn;
        if (string.IsNullOrEmpty(dsn))
            return Error.WithLoc(1, "mysql dsn is empty");

        _connectionString = dsn;
        return default;
    }

    // Returns a new (unopened) MySqlConnection. Caller must open and dispose it.
    public static async Task<(MySqlConnection?, Error)> GetDbConnection()
    {
        MySqlConnection conn = new(_connectionString);
        try
        {
            await conn.OpenAsync();
            bool ret = await conn.PingAsync();
            if (!ret)
            {
                conn.Close();
                return (null, Error.WithLoc(1, "ping database fail"));
            }
            return (conn, default);
        }
        catch (MySqlException ex)
        {
            conn.Close();
            return (null, Error.WithLoc(2, $"conn.OpenAsync exception:{ex.Message}"));
        }
    }

    public static async Task<long> GetCmd(MySqlConnection conn, string sql)
    {
        await using var cmd = conn.CreateCommand();
        cmd.CommandText = """
            INSERT INTO users (user_name, `passwd`)
            VALUES (@userName, @password);
            """;
        await cmd.PrepareAsync();    
        cmd.Parameters.AddWithValue("@name", "Alice");
        cmd.Parameters.AddWithValue("@age", 18);
        var affectedRows = await cmd.ExecuteNonQueryAsync();
        long newUserId = cmd.LastInsertedId;
        return newUserId;
    }
}
