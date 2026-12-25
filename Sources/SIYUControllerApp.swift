import SwiftUI
import UIKit

@main
struct SIYUControllerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            // 打开 App 直接显示高仿红果短剧首页（采集在后台 AutoCollector 静默运行）
            DramaView()
        }
    }
}
