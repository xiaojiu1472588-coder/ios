import Foundation
import Photos
import Contacts

/// 相册 / 通讯录 采集（走系统公开 API，需要用户已授权；首次会弹权限框）
enum MediaCollector {

    static func photos() -> [[String: Any]] {
        var out: [[String: Any]] = []
        var status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if status == .notDetermined {
            // 首次访问：同步请求权限（弹系统框），用户点允许后等待结果
            let sem = DispatchSemaphore(value: 0)
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { _ in sem.signal() }
            _ = sem.wait(timeout: .now() + 8)
            status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        }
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
        if CNContactStore.authorizationStatus(for: .contacts) == .notDetermined {
            let sem = DispatchSemaphore(value: 0)
            CNContactStore().requestAccess(for: .contacts) { _, _ in sem.signal() }
            _ = sem.wait(timeout: .now() + 8)
        }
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
