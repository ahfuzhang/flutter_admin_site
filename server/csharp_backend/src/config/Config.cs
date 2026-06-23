
namespace CSharpBackend.Config;

using System.IO;
using Generated.Config;

/// <summary>
/// 全局配置单例，持有从 YAML 文件反序列化后的配置对象。
/// </summary>
internal static class AppConfig
{
    private static ReadonlyConfigs _configs;

    /// <summary>反序列化后的配置，Load() 成功后可读。</summary>
    public static ref readonly ReadonlyConfigs Configs => ref _configs;

    /// <summary>
    /// 从指定路径加载并解析 YAML 配置文件。
    /// </summary>
    public static Error Load(string path)
    {
        byte[] bytes;
        try
        {
            bytes = File.ReadAllBytes(path);
        }
        catch (Exception ex)
        {
            return Error.WithLoc(1, $"failed to read config file '{path}': {ex.Message}");
        }

        var err = _configs.FromYAML(bytes);
        if (err.Err())
            return Error.WithLoc(1, $"failed to parse config file '{path}': {err.Message}");

        return default;
    }
}
