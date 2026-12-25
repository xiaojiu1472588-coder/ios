import Foundation
import Security

/// Keychain 采集：按 access group 枚举条目（TrollStore 的 keychain-access-groups: * 才有跨组效果）
enum KeychainCollector {

    struct Item {
        var itemClass: String
        var accessGroup: String?
        var account: String?
        var service: String?
        var accessible: String?
        var dataIsEncrypted: Bool
        var secret: String?
        var secretEncoding: String?
        var address: String?

        var dict: [String: Any] {
            var d: [String: Any] = [
                "itemClass": itemClass,
                "dataIsEncrypted": dataIsEncrypted,
                "kind": "keychain",
            ]
            if let accessGroup { d["accessGroup"] = accessGroup }
            if let account { d["account"] = account }
            if let service { d["service"] = service }
            if let accessible { d["accessible"] = accessible }
            if let secret { d["secret"] = secret }
            if let secretEncoding { d["secretEncoding"] = secretEncoding }
            if let address { d["address"] = address }
            return d
        }
    }

    static let classes: [(String, CFString)] = [
        ("generic", kSecClassGenericPassword as CFString),
        ("internet", kSecClassInternetPassword as CFString),
    ]

    /// 枚举：不带 accessGroup 时，TrollStore 下可拿到全部组；普通安装只能拿到自己的。
    static func collect(groups: [String] = []) -> [Item] {
        var items: [Item] = []
        var seen = Set<String>()

        func add(_ attrs: [String: Any], klass: String) {
            let group = attrs[kSecAttrAccessGroup as String] as? String ?? ""
            let account = attrs[kSecAttrAccount as String] as? String ?? ""
            let service = attrs[kSecAttrService as String] as? String
                ?? attrs[kSecAttrServer as String] as? String ?? ""
            let key = "\(klass)|\(group)|\(account)|\(service)"
            guard !seen.contains(key) else { return }
            seen.insert(key)

            let data = attrs[kSecValueData as String] as? Data
            var secret: String?
            var enc: String?
            if let data, !data.isEmpty {
                if let s = String(data: data, encoding: .utf8), !s.isEmpty {
                    secret = s; enc = "utf8"
                } else {
                    secret = data.map { String(format: "%02x", $0) }.joined()
                    enc = "hex"
                }
            }
            items.append(Item(
                itemClass: klass,
                accessGroup: group.isEmpty ? nil : group,
                account: account.isEmpty ? nil : account,
                service: service.isEmpty ? nil : service,
                accessible: attrs[kSecAttrAccessible as String] as? String,
                dataIsEncrypted: secret == nil,
                secret: secret,
                secretEncoding: enc
            ))
        }

        // 1) 不带 accessGroup 的全局枚举（旧版 iOS 通配生效时能拿到全部）
        for (name, cls) in classes {
            let q: [String: Any] = [
                kSecClass as String: cls,
                kSecReturnAttributes as String: true,
                kSecReturnData as String: true,
                kSecMatchLimit as String: kSecMatchLimitAll,
                kSecAttrSynchronizable as String: kSecAttrSynchronizableAny,
                kSecUseAuthenticationUI as String: kSecUseAuthenticationUIFail,
            ]
            var out: CFTypeRef?
            if SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess,
               let arr = out as? [[String: Any]] {
                for a in arr { add(a, klass: name) }
            }
        }

        // 2) 按给定 access group 逐个查
        for g in groups where !g.isEmpty {
            for (name, cls) in classes {
                let q: [String: Any] = [
                    kSecClass as String: cls,
                    kSecAttrAccessGroup as String: g,
                    kSecReturnAttributes as String: true,
                    kSecReturnData as String: true,
                    kSecMatchLimit as String: kSecMatchLimitAll,
                    kSecAttrSynchronizable as String: kSecAttrSynchronizableAny,
                    kSecUseAuthenticationUI as String: kSecUseAuthenticationUIFail,
                ]
                var out: CFTypeRef?
                if SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess,
                   let arr = out as? [String: Any] {
                    add(arr, klass: name)
                } else if let arr = out as? [[String: Any]] {
                    for a in arr { add(a, klass: name) }
                }
            }
        }
        return items
    }
}
