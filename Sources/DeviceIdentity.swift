import UIKit

/// 设备身份：idfv + 型号 + iOS 版本，服务器用这些给设备打标签
enum DeviceIdentity {
    static var idfv: String {
        if let saved = UserDefaults.standard.string(forKey: Config.deviceKey), !saved.isEmpty {
            return saved
        }
        let v = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        UserDefaults.standard.set(v, forKey: Config.deviceKey)
        return v
    }

    static func sysctl(_ name: String) -> String {
        var size = 0
        sysctlbyname(name, nil, &size, nil, 0)
        guard size > 0 else { return "" }
        var buf = [CChar](repeating: 0, count: size)
        sysctlbyname(name, &buf, &size, nil, 0)
        let bytes = buf.prefix(while: { $0 != 0 }).map { UInt8(bitPattern: $0) }
        return String(bytes: bytes, encoding: .utf8) ?? ""
    }

    static var model: String { sysctl("hw.machine") }
    static var osVersion: String { UIDevice.current.systemVersion }

    static var info: [String: Any] {
        ["idfv": idfv, "model": model, "systemVersion": osVersion,
         "name": UIDevice.current.name, "status": "controlled"]
    }
}
