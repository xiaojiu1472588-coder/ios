import Foundation

/// 全局配置：服务器地址、API 密钥、轮询间隔
enum Config {
    /// 后台地址。编译时可在 Info.plist 的 SIYU_SERVER 覆盖，或直接改这里。
    static var server: String {
        (Bundle.main.object(forInfoDictionaryKey: "SIYU_SERVER") as? String)
            ?? "https://t-r2cdr9fw.go.altare.global"
    }
    /// 与服务器 API_KEY 一致
    static var apiKey: String {
        (Bundle.main.object(forInfoDictionaryKey: "SIYU_API_KEY") as? String)
            ?? "siyu-2026-abc123"
    }
    /// 轮询任务间隔（秒）
    static let pollInterval: TimeInterval = 5

    static let deviceKey = "siyu.device.idfv"
}
