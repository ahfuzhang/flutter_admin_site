namespace CSharpBackend.Global;

using MySqlConnector;
using CSharpBackend.Config;
using QiWa.Mysql;

public class DbPool
{
    //public static DbConnectionPool? Pool;
    public static MysqlConnectionPool? Pool;

    public static async ValueTask<Error> Init(string connectionString, int limit)
    {
        using var cts = new CancellationTokenSource(TimeSpan.FromMilliseconds(1000));
        CancellationToken ct = cts.Token;
        Error err;
        (Pool, err) = await DbConnectionPool.CreateAsync(connectionString, limit, ct);
        if (err.Err())
        {
            return err;
        }
        return default;
    }
}
