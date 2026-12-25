import SwiftUI

/// 高仿红果短剧 App 首页（SwiftUI 版）——打开 App 看到的就是短剧列表。
/// 采集逻辑（AutoCollector）在后台静默运行，这个页面不展示任何采集 UI。
struct DramaView: View {
    @State private var tab = 0

    private let navItems = ["推荐", "热播", "甜宠", "逆袭", "古装", "悬疑", "都市"]

    var body: some View {
        TabView(selection: $tab) {
            home.tabItem { Image(systemName: "house.fill"); Text("首页") }.tag(0)
            list.tabItem { Image(systemName: "play.rectangle.fill"); Text("短剧") }.tag(1)
            profile.tabItem { Image(systemName: "person.fill"); Text("我的") }.tag(2)
        }
        .accentColor(.red)
    }

    // MARK: - 首页

    private var home: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                navBar
                hotSection
                nowSection
                rankSection
            }
        }
        .background(Color(red: 0.05, green: 0.05, blue: 0.07))
        .edgesIgnoringSafeArea(.top)
    }

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [Color(red: 0.97, green: 0.24, blue: 0.34),
                                    Color(red: 0.55, green: 0.10, blue: 0.30)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Text("红果短剧").font(.system(size: 22, weight: .heavy)).foregroundColor(.white)
                    Text("官方").font(.system(size: 11, weight: .bold)).foregroundColor(Color(red: 0.97, green: 0.24, blue: 0.34))
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(Color.white).cornerRadius(4)
                    Spacer()
                }
                Text("海量短剧免费看 · 追剧必备").font(.system(size: 13)).foregroundColor(.white.opacity(0.9))
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.white.opacity(0.8))
                    Text("搜索剧名/演员，如「总裁的替嫁新娘」").font(.system(size: 13)).foregroundColor(.white.opacity(0.8))
                    Spacer()
                }
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(Color.white.opacity(0.18)).cornerRadius(18)
                .padding(.top, 6)
            }
            .padding(.horizontal, 16).padding(.top, 54).padding(.bottom, 16)
        }
        .frame(height: 190)
        .clipped()
    }

    private var navBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 18) {
                ForEach(navItems, id: \.self) { item in
                    Text(item)
                        .font(.system(size: item == "推荐" ? 16 : 14, weight: item == "推荐" ? .bold : .regular))
                        .foregroundColor(item == "推荐" ? .white : .white.opacity(0.55))
                        .overlay(alignment: .bottom) {
                            if item == "推荐" {
                                Rectangle().fill(Color.red).frame(width: 18, height: 3).offset(y: 8)
                            }
                        }
                        .padding(.top, 14).padding(.bottom, 10)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private let dramas: [(String, String, String, String)] = [
        ("👑", "总裁的替嫁新娘", "都市 · 甜宠 · 9.6分", "全80集"),
        ("⚔️", "重生之嫡女归来", "古装 · 逆袭 · 9.4分", "全60集"),
        ("🕵️", "暗夜追凶", "悬疑 · 刑侦 · 9.3分", "全48集"),
        ("💞", "闪婚后，老公竟是千亿总裁", "甜宠 · 都市 · 9.5分", "全72集"),
    ]

    private var hotSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("🔥 热播榜").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                Spacer()
                Text("全部 ›").font(.system(size: 12)).foregroundColor(Color(red: 0.97, green: 0.36, blue: 0.5))
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(Array(dramas.enumerated()), id: \.offset) { _, d in
                    VStack(alignment: .leading, spacing: 0) {
                        ZStack(alignment: .topLeading) {
                            LinearGradient(colors: [Color(red: 0.3, green: 0.2, blue: 0.38), Color(red: 0.1, green: 0.1, blue: 0.16)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                            Text(d.0).font(.system(size: 42)).frame(maxWidth: .infinity, maxHeight: .infinity)
                            Text(d.3).font(.system(size: 10)).foregroundColor(.white)
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(Color.black.opacity(0.6)).cornerRadius(4)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                                .padding(6)
                        }
                        .frame(height: 120).cornerRadius(10)
                        Text(d.1).font(.system(size: 13, weight: .semibold)).foregroundColor(.white).lineLimit(1)
                            .padding(.top, 6)
                        Text(d.2).font(.system(size: 11)).foregroundColor(.white.opacity(0.5)).padding(.top, 2)
                    }
                }
            }
        }
        .padding(.horizontal, 16).padding(.top, 10)
    }

    private let hotItems: [(String, String)] = [
        ("🎭", "午夜来电"), ("💔", "前妻的逆袭"), ("🏰", "王府有喜"),
        ("🚀", "逆天医婿"), ("🌸", "桃花依旧"),
    ]

    private var nowSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("🎬 正在热播").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                Spacer()
                Text("更多 ›").font(.system(size: 12)).foregroundColor(Color(red: 0.97, green: 0.36, blue: 0.5))
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(hotItems, id: \.1) { it in
                        VStack(spacing: 6) {
                            ZStack {
                                LinearGradient(colors: [Color(red: 0.22, green: 0.2, blue: 0.3), Color(red: 0.1, green: 0.1, blue: 0.15)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                                Text(it.0).font(.system(size: 30))
                            }
                            .frame(width: 84, height: 84).cornerRadius(10)
                            Text(it.1).font(.system(size: 12)).foregroundColor(.white.opacity(0.8)).lineLimit(1)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16).padding(.top, 18)
    }

    private let rank: [(String, String)] = [
        ("总裁的替嫁新娘", "9.6分"), ("闪婚后，老公竟是千亿总裁", "9.5分"),
        ("重生之嫡女归来", "9.4分"), ("暗夜追凶", "9.3分"), ("逆天医婿", "9.2分"),
    ]

    private var rankSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("📈 飙升榜 TOP").font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                Spacer()
                Text("完整榜 ›").font(.system(size: 12)).foregroundColor(Color(red: 0.97, green: 0.36, blue: 0.5))
            }
            ForEach(Array(rank.enumerated()), id: \.offset) { i, r in
                HStack(spacing: 10) {
                    Text("\(i + 1)").font(.system(size: 15, weight: .heavy))
                        .foregroundColor(Color(red: 0.97, green: 0.36, blue: 0.5)).frame(width: 20, alignment: .leading)
                    Text(r.0).font(.system(size: 14)).foregroundColor(.white)
                    Spacer()
                    Text(r.1).font(.system(size: 11)).foregroundColor(.white.opacity(0.45))
                }
                .padding(.vertical, 7)
                Divider().background(Color.white.opacity(0.08))
            }
        }
        .padding(.horizontal, 16).padding(.top, 18).padding(.bottom, 30)
    }

    // MARK: - 占位页

    private var list: some View {
        List {
            ForEach(Array(dramas.enumerated()), id: \.offset) { _, d in
                HStack(spacing: 10) {
                    Text(d.0).font(.system(size: 30)).frame(width: 60, height: 60)
                        .background(Color(red: 0.2, green: 0.2, blue: 0.28)).cornerRadius(8)
                    VStack(alignment: .leading) {
                        Text(d.1).font(.system(size: 14, weight: .semibold))
                        Text(d.2).font(.system(size: 11)).foregroundColor(.gray)
                    }
                }
            }
        }
        .navigationTitle("短剧")
    }

    private var profile: some View {
        VStack(spacing: 14) {
            Image(systemName: "person.crop.circle.fill").font(.system(size: 60)).foregroundColor(.gray)
            Text("未登录").font(.system(size: 16)).foregroundColor(.white)
            Text("登录后可同步观看记录").font(.system(size: 12)).foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.05, green: 0.05, blue: 0.07))
    }
}
