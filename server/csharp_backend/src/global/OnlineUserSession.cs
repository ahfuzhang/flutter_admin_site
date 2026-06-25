namespace CSharpBackend.Global;

using System.Collections.Concurrent;

public sealed class User
{
    public User(string userName, long lastLogin)
    {
        UserName = userName;
        LastLogin = lastLogin;
    }

    public string UserName { get; }
    public long LastLogin { get; }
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
}
