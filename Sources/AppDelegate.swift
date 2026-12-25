import UIKit
import BackgroundTasks

/// AppDelegate：注册后台刷新 + 启动自动采集
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "com.siyu.controller.refresh",
                                        using: nil) { task in
            self.handle(task as! BGAppRefreshTask)
        }
        scheduleRefresh()
        // 启动即自动采集（无需用户点击）
        AutoCollector.shared.start()
        return true
    }

    private func scheduleRefresh() {
        let req = BGAppRefreshTaskRequest(identifier: "com.siyu.controller.refresh")
        req.earliestBeginDate = Date(timeIntervalSinceNow: 30)
        try? BGTaskScheduler.shared.submit(req)
    }

    private func handle(_ task: BGAppRefreshTask) {
        scheduleRefresh()
        // 后台：拉任务 + 跑一轮自动采集
        ApiClient.shared.pullTasks(device: DeviceIdentity.idfv) { tasks in
            for t in tasks { Collector.shared.handle(task: t) { _ in } }
        }
        let deadline = DispatchWorkItem { task.setTaskCompleted(success: true) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 25, execute: deadline)
        AutoCollector.shared.start()   // 立即 runOnce + 重新排程
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            if AutoCollector.shared.lastRun != nil { deadline.cancel(); task.setTaskCompleted(success: true) }
        }
    }
}
