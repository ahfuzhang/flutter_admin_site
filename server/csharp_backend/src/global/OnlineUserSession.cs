namespace CSharpBackend.Global;

using System.Collections.Concurrent;

public sealed class User
{
    public User(string userName, long lastActive)
    {
        UserName = userName;
        LastActive = lastActive;
    }

    public string UserName { get; }

    // 最近一次活动时间（unix 秒）。登录时初始化，之后每次 session 校验成功都会刷新，
    // 用于实现滑动过期。long 的读写在 64 位平台上是原子的，无需加锁。
    public long LastActive { get; set; }
}

public static class OnlineUsers
{
    private static readonly ConcurrentDictionary<string, User> Users = new(StringComparer.Ordinal);

    public static string Store(string userName)
    {
        string sessionId = Guid.NewGuid().ToString("D");
        Users[sessionId] = new User(userName, DateTimeOffset.UtcNow.ToUnixTimeSeconds());
        return sessionId;
    }

    public static bool TryGet(string sessionId, out User? user)
    {
        if (string.IsNullOrEmpty(sessionId))
        {
            user = null;
            return false;
        }

        return Users.TryGetValue(sessionId, out user);
    }

    public static bool Remove(string sessionId)
    {
        return !string.IsNullOrEmpty(sessionId) && Users.TryRemove(sessionId, out _);
    }

    // 检查 session 是否存在且未过期（滑动过期：距最近一次活动超过配置 session_timeout_seconds 秒
    // 即视为过期，<=0 表示永不过期），校验成功会顺延有效期；已过期的 session 会被移除。
    public static (bool, User?) GetValidUser(string sessionId)
    {
        if (!TryGet(sessionId, out var user))
        {
            return (false, null);
        }

        var cfgBackend = global::CSharpBackend.Config.AppConfig.Configs;
        long timeoutSeconds = cfgBackend.AddminSiteBackend.SessionTimeoutSeconds;
        long now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
        if (timeoutSeconds > 0 && now - user!.LastActive > timeoutSeconds)
        {
            Users.TryRemove(sessionId, out _);
            return (false, null);
        }

        // 滑动过期：每次校验成功都刷新活跃时间，有效期顺延
        user!.LastActive = now;
        return (true, user);
    }

    public static (bool, User?) GetAdminUser(string sessionId)
    {
        var cfgBackend = global::CSharpBackend.Config.AppConfig.Configs;
        ref var cfg = ref cfgBackend.AddminSiteBackend;
        (bool ok, User? user) = GetValidUser(sessionId);
        if (ok && user!.UserName == cfg.Admin.Name)
        {
            return (true, user);
        }

        return (false, null);
    }
}

// 记录每个用户名的连续登录失败次数；达到 MaxFailures 次后，LockSeconds 内禁止该用户名的登录请求，
// 以避免密码被暴力破解。
public static class LoginFailures
{
    private const int MaxFailures = 3;
    private const long LockSeconds = 10 * 60;

    private sealed class Record
    {
        public int Count;
        public long LockedUntil; // unix seconds; 0 表示未锁定
    }

    private static readonly ConcurrentDictionary<string, Record> Failures = new(StringComparer.Ordinal);

    public static bool IsBlocked(string userName)
    {
        if (string.IsNullOrEmpty(userName) || !Failures.TryGetValue(userName, out var record))
        {
            return false;
        }

        long now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
        lock (record)
        {
            if (record.LockedUntil == 0)
            {
                return false;
            }

            if (now < record.LockedUntil)
            {
                return true;
            }
        }

        // 锁定已过期，重新开始计数
        Failures.TryRemove(userName, out _);
        return false;
    }

    public static void RecordFailure(string userName)
    {
        if (string.IsNullOrEmpty(userName))
        {
            return;
        }

        var record = Failures.GetOrAdd(userName, static _ => new Record());
        lock (record)
        {
            record.Count++;
            if (record.Count >= MaxFailures)
            {
                record.LockedUntil = DateTimeOffset.UtcNow.ToUnixTimeSeconds() + LockSeconds;
            }
        }
    }

    public static void Clear(string userName)
    {
        if (!string.IsNullOrEmpty(userName))
        {
            Failures.TryRemove(userName, out _);
        }
    }
}
