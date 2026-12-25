import SwiftUI

struct ContentView: View {
    @State private var serverOK: Bool? = nil
    @State private var status: String = "未启动"
    @State private var log: String = ""
    @State private var running = false

    private var server: String { Config.server }
    private var idfv: String { DeviceIdentity.idfv }

    var body: some View {
        NavigationView {
            List {
                Section("本机") {
                    row("型号", DeviceIdentity.model)
                    row("iOS", DeviceIdentity.osVersion)
                    row("IDFV", idfv)
                }
                Section("服务器") {
                    row("地址", server)
                    HStack {
                        Text("连通性")
                        Spacer()
                        Text(serverOK == nil ? "检测中…" : (serverOK! ? "可达 ✅" : "不可达 ❌"))
                            .foregroundColor(serverOK == true ? .green : (serverOK == false ? .red : .gray))
                    }
                    Button("重新检测") { check() }
                }
                Section("运行") {
                    HStack {
                        Text("状态")
                        Spacer()
                        Text(status).foregroundColor(running ? .green : .secondary)
                    }
                    if !log.isEmpty {
                        Text(log).font(.caption2).foregroundColor(.secondary)
                    }
                    Button(running ? "停止轮询" : "开始轮询") { toggle() }
                        .foregroundColor(running ? .red : .blue)
                }
                Section("手动采集测试") {
                    Button("采集 Keychain 并回传") { manual("keychain") }
                    Button("采集钱包沙盒并回传") { manual("walletsandbox") }
                    Button("采集相册并回传") { manual("photos") }
                    Button("采集通讯录并回传") { manual("contacts") }
                }
                Section("说明") {
                    Text("本 App 以 TrollStore 安装时才能读到其他 App 的 Keychain / 沙盒；普通签名安装只能读到自己。轮询间隔 \(Int(Config.pollInterval)) 秒。")
                        .font(.caption).foregroundColor(.secondary)
                }
            }
            .navigationTitle("SIYU 采集端")
            .onAppear { check() }
        }
    }

    private func row(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k)
            Spacer()
            Text(v).font(.system(.footnote, design: .monospaced)).foregroundColor(.secondary)
                .lineLimit(1).truncationMode(.middle)
        }
    }

    private func check() {
        serverOK = nil
        ApiClient.shared.health { ok in serverOK = ok }
    }

    private func toggle() {
        running.toggle()
        if running {
            Poller.shared.start()
            status = "轮询中（每 \(Int(Config.pollInterval))s）"
        } else {
            Poller.shared.stop()
            status = "已停止"
        }
    }

    private func manual(_ what: String) {
        status = "手动采集：\(what)…"
        Collector.shared.handle(task: ["kind": "collect", "id": 0, "payload": ["what": what]]) { stat in
            DispatchQueue.main.async { status = "完成：\(stat)" }
        }
    }
}
