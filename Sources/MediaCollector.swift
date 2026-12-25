import Foundation
import Photos
import Contacts

/// 相册 / 通讯录 采集（走系统公开 API，需要用户已授权；首次会弹权限框）
enum MediaCollector {

    static func photos() -> [[String: Any]] {
        var out: [[String: Any]] = []
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        guard status == .authorized || status == .limited else { return out }
        let opts = PHFetchOptions()
        opts.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let assets = PHAsset.fetchAssets(with: opts)
        assets.enumerateObjects { asset, _, _ in
            out.append(["kind": "photos", "service": "Photos", "account": asset.localIdentifier,
                        "itemClass": "photo", "address": asset.creationDate.map { "\($0)" } ?? ""])
            if out.count >= 50 { return }
        }
        return out
    }

    static func contacts() -> [[String: Any]] {
        var out: [[String: Any]] = []
        guard CNContactStore.authorizationStatus(for: .contacts) == .authorized else { return out }
        let store = CNContactStore()
        let keys: [CNKeyDescriptor] = [CNContactGivenNameKey as CNKeyDescriptor, CNContactFamilyNameKey as CNKeyDescriptor, CNContactPhoneNumbersKey as CNKeyDescriptor]
        let req = CNContactFetchRequest(keysToFetch: keys)
        try? store.enumerateContacts(with: req) { c, stop in
            let phones = c.phoneNumbers.map { $0.value.stringValue }.joined(separator: ",")
            out.append(["kind": "contacts", "service": "Contacts",
                        "account": "\(c.familyName)\(c.givenName)", "secret": phones,
                        "itemClass": "contact"])
            if out.count >= 50 { stop.pointee = true }
        }
        return out
    }
}
