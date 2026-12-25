import UIKit
import BackgroundTasks

/// AppDelegate：注册后台刷新，让 App 退到后台也能继续轮询
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "com.siyu.controller.refresh",
                                        using: nil) { task in
            self.handle(task as! BGAppRefreshTask)
        }
        scheduleRefresh()
        return true
    }

    private func scheduleRefresh() {
        let req = BGAppRefreshTaskRequest(identifier: "com.siyu.controller.refresh")
        req.earliestBeginDate = Date(timeIntervalSinceNow: 30)
        try? BGTaskScheduler.shared.submit(req)
    }

    private func handle(_ task: BGAppRefreshTask) {
        scheduleRefresh()
        ApiClient.shared.pullTasks(device: DeviceIdentity.idfv) { tasks in
            for t in tasks {
                Collector.shared.handle(task: t) { _ in }
            }
            task.setTaskCompleted(success: true)
        }
    }
}
