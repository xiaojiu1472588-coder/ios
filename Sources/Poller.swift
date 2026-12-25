import Foundation
import UIKit

/// 轮询：每 5 秒向服务端拉一次任务，拿到就执行
final class Poller {
    static let shared = Poller()
    private var timer: Timer?
    private(set) var lastStatus: String = "未启动"
    private(set) var lastLog: String = ""

    func start() {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: Config.pollInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
        tick()
    }

    func stop() {
        timer?.invalidate(); timer = nil
    }

    private func tick() {
        let device = DeviceIdentity.idfv
        ApiClient.shared.pullTasks(device: device) { [weak self] tasks in
            guard let self else { return }
            if tasks.isEmpty { return }
            DispatchQueue.main.async {
                self.lastStatus = "收到 \(tasks.count) 个任务"
            }
            for t in tasks {
                Collector.shared.handle(task: t) { stat in
                    DispatchQueue.main.async {
                        self.lastLog = "\(Date().formatted(date: .omitted, time: .standard)) \(stat)"
                    }
                }
            }
        }
    }
}
