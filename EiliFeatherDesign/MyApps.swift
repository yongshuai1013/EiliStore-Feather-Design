import SwiftUI

// My Apps: SideStore shape (MyAppsViewController/AppBannerView/PillButton)
// + Eili banner/App ID footer. Not Feather Library rows.
struct MyAppsView: View {
    @EnvironmentObject var state: AppState
    @State private var apps: [MockApp] = signedApps
    @State private var inactive: [MockApp] = [
        .init(name: "Aidoku", version: "0.6.9", bundle: "xyz.skitty.Aidoku",
              symbol: "book.fill", color: .pink, days: nil)
    ]
    @State private var signing: MockApp? = nil
    @State private var refreshing = Set<String>()
    @State private var refreshingAll = false
    @State private var progress: [String: Double] = [:]

    var needing: Int { apps.filter { ($0.days ?? 99) <= 7 }.count }
    var body: some View {
        NavigationView {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(needing > 0 ? "有 \(needing) 個 App 需要刷新"
                                         : "沒有可用更新")
                            .font(.subheadline).foregroundColor(.secondary)
                        Text("本機 UDID 已自動註冊")
                            .font(.caption).foregroundColor(.secondary)
}
                }
                Section(header: header) {
                    ForEach(apps) { app in
                        bannerRow(app, inactive: false)
                    }.onDelete { apps.remove(atOffsets: $0) }
                }
                if !inactive.isEmpty {
                    Section(header: inactiveHeader) {
                        ForEach(inactive) { app in
                            bannerRow(app, inactive: true)
                        }
                    }
                }
                Section {
                    VStack(spacing: 4) {
                        Text("7 個 App ID 剩餘").font(.subheadline)
                            .foregroundColor(.secondary)
                        Button("查看 App IDs") { }.font(.subheadline)
                    }.frame(maxWidth: .infinity)
                }
            }
            .listStyle(.plain)
            .navigationTitle("My Apps")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { plusMenu } }
            .sheet(item: $signing) { app in
                SigningView(appName: app.name) { finishRefresh(app) }
            }
        }.navigationViewStyle(.stack)
    }
    // SideStore InstalledAppsCollectionHeaderView: 24pt bold + Refresh All
    var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Installed").font(.system(size: 24, weight: .bold))
                .foregroundColor(.primary).textCase(nil)
            Spacer()
            if refreshingAll { ProgressView() }
            else {
                Button("Refresh All") { refreshAll() }
                    .font(.system(size: 16, weight: .medium)).textCase(nil)
            }
        }.padding(.top, 8)
    }
    var inactiveHeader: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Inactive").font(.system(size: 24, weight: .bold))
                .foregroundColor(.primary).textCase(nil)
            Spacer()
            Image(systemName: "questionmark.circle").foregroundColor(.secondary)
        }.padding(.top, 8)
    }
    var plusMenu: some View {
        Menu {
            Button("匯入 IPA 直接簽名安裝", systemImage: "square.and.arrow.down") {
                signing = importedApps[0]
            }
            Button("選擇刷新 App ID", systemImage: "arrow.clockwise") { }
            Button("匯入圖示", systemImage: "photo") { }
        } label: { Image(systemName: "plus") }
    }
    // SideStore AppBannerView: icon 60, name, Sideloaded subtitle,
    // "Expires in" label over a tint pill (min 77x35). Tap pill = refresh.
    func bannerRow(_ app: MockApp, inactive: Bool) -> some View {
        HStack(spacing: 14) {
            AppIconView(symbol: app.symbol, color: app.color, size: 60)
                .layoutPriority(2)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name).font(.headline)
                    .lineLimit(1).truncationMode(.tail)
                Text(app.team).font(.subheadline)
                    .foregroundColor(app.color).lineLimit(1)
            }.layoutPriority(1)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                if !inactive {
                    Text("Expires in").font(.caption2)
                        .foregroundColor(.secondary)
                }
                Button { inactive ? activate(app) : refresh(app) } label: {
                    pillLabel(app, inactive: inactive)
                }.buttonStyle(.plain)
            }
        }.padding(.vertical, 4)
        .contextMenu {
            if inactive {
                Button("Activate", systemImage: "checkmark.circle") { activate(app) }
            } else {
                Button("Refresh", systemImage: "arrow.clockwise") { refresh(app) }
                Button("Open", systemImage: "arrow.up.forward.app") { }
                if state.afcEnabled {
                    Button("直接 AFC 安裝", systemImage: "link") { }
                }
                Button("Remove", systemImage: "trash", role: .destructive) {
                    apps.removeAll { $0.id == app.id }
                }
            }
        }
    }
    func pillLabel(_ app: MockApp, inactive: Bool) -> some View {
        let busy = refreshing.contains(app.id)
        let frac = progress[app.id] ?? 0
        let text = inactive ? "ACTIVATE"
            : (app.days.map { "\($0) DAYS" } ?? "EXPIRED")
        let tint = inactive ? Color.gray : app.color
        // SideStore PillButton: intrinsic width (min 77x35), never
        // stretched to fill the row. Progress fill tracks the
        // pill's own width via GeometryReader in the background.
        return Group {
            if busy {
                HStack(spacing: 4) {
                    ProgressView().scaleEffect(0.7)
                    Text("\(Int(frac * 100))%")
                        .font(.system(size: 14, weight: .bold))
                }
            } else {
                Text(text).font(.system(size: 14, weight: .bold))
                    .lineLimit(1).fixedSize()
            }
        }
        .padding(.horizontal, 14)
        .frame(minWidth: 77, minHeight: 35)
        .fixedSize(horizontal: true, vertical: false)
        .background(
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(tint.opacity(0.15))
                    if busy {
                        Capsule().fill(tint.opacity(0.45))
                            .frame(width: max(35, geo.size.width * frac))
                            .animation(.linear(duration: 0.15), value: frac)
                    }
                }
            }
        )
        .foregroundColor(tint)
        .clipShape(Capsule())
    }
    func refresh(_ app: MockApp) {
        guard !refreshing.contains(app.id) else { return }
        refreshing.insert(app.id); progress[app.id] = 0
        for step in 1...10 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(step) * 0.18) {
                withAnimation { progress[app.id] = Double(step) / 10 }
                if step == 10 { finishRefresh(app) }
            }
        }
    }
    func finishRefresh(_ app: MockApp) {
        refreshing.remove(app.id); progress[app.id] = nil
        if let i = apps.firstIndex(where: { $0.id == app.id }) {
            apps[i].days = 7
        }
    }
    func refreshAll() {
        refreshingAll = true
        for (i, app) in apps.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 1.9) {
                refresh(app)
                if i == apps.count - 1 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        refreshingAll = false
                    }
                }
            }
        }
    }
    func activate(_ app: MockApp) {
        inactive.removeAll { $0.id == app.id }
        var a = app; a.days = 7; apps.append(a)
    }
}
