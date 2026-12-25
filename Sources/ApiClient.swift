import Foundation

/// 与服务端通信：拉任务 / 回传数据 / 完成任务
final class ApiClient {
    static let shared = ApiClient()

    private var base: URL { URL(string: Config.server)! }

    private func request(_ path: String, method: String = "GET", body: [String: Any]? = nil) -> URLRequest {
        var r = URLRequest(url: base.appendingPathComponent(path))
        r.httpMethod = method
        r.setValue(Config.apiKey, forHTTPHeaderField: "X-Api-Key")
        r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let body { r.httpBody = try? JSONSerialization.data(withJSONObject: body) }
        return r
    }

    /// 拉取待执行任务（query 单独拼：appendingPathComponent 会把 ? 编码成 %3F）
    func pullTasks(device: String, completion: @escaping ([[String: Any]]) -> Void) {
        var comp = URLComponents(url: base.appendingPathComponent("task/pull"), resolvingAgainstBaseURL: false)!
        comp.queryItems = [URLQueryItem(name: "device", value: device)]
        var req = URLRequest(url: comp.url!)
        req.httpMethod = "GET"
        req.setValue(Config.apiKey, forHTTPHeaderField: "X-Api-Key")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let tasks = obj["tasks"] as? [[String: Any]] else {
                completion([]); return
            }
            completion(tasks)
        }.resume()
    }

    /// 回传采集结果
    func ingest(payload: [String: Any], completion: @escaping (Bool) -> Void) {
        let req = request("ingest", method: "POST", body: payload)
        URLSession.shared.dataTask(with: req) { _, resp, _ in
            let ok = (resp as? HTTPURLResponse)?.statusCode == 200
            DispatchQueue.main.async { completion(ok) }
        }.resume()
    }

    /// 任务完成回报
    func taskDone(taskId: Int, result: [String: Any], completion: (() -> Void)? = nil) {
        let req = request("task/done", method: "POST", body: ["task_id": taskId, "result": result])
        URLSession.shared.dataTask(with: req) { _, _, _ in completion?() }.resume()
    }

    /// 健康检查
    func health(completion: @escaping (Bool) -> Void) {
        URLSession.shared.dataTask(with: request("api/health")) { _, resp, _ in
            let ok = (resp as? HTTPURLResponse)?.statusCode == 200
            DispatchQueue.main.async { completion(ok) }
        }.resume()
    }
}
