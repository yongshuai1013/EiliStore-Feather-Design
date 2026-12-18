import SwiftUI

struct RootTabs: View {
    var body: some View {
        TabView {
            SourcesView()
                .tabItem { Label("軟體源", systemImage: "globe") }
            LibraryView()
                .tabItem { Label("資源庫", systemImage: "square.grid.2x2") }
            MyAppsView()
                .tabItem { Label("My Apps", systemImage: "apps.iphone") }
            SettingsView()
                .tabItem { Label("設定", systemImage: "gearshape.2") }
        }
    }
}

// Feather LibraryView function shape, but ONLY apps obtained
// from software sources (user ruling 2026-12-18).
// Manual imports / installed management live in My Apps.
struct LibraryView: View {
    @State private var apps: [MockApp] = sourceApps
    @State private var search = ""
    @State private var scope = "全部"
    @State private var signing: MockApp? = nil
    @State private var installing: MockApp? = nil
    @State private var info: MockApp? = nil
    @State private var checking = false
    @State private var updateNote: String? = nil
    @State private var selection = Set<String>()
    @Environment(\.editMode) var editMode

    var filtered: [MockApp] {
        apps.filter {
            (scope == "全部" || (scope == "發現" && $0.isNew) || $0.category == scope)
            && (search.isEmpty || $0.name.localizedCaseInsensitiveContains(search)
                || $0.bundle.localizedCaseInsensitiveContains(search)
                || ($0.source ?? "").localizedCaseInsensitiveContains(search))
        }
    }
    var signed: [MockApp] { filtered.filter { $0.days != nil } }
    var downloaded: [MockApp] { filtered.filter { $0.days == nil } }
    var body: some View {
        NavigationView {
            List(selection: $selection) {
                if filtered.isEmpty {
                    Section {
                        VStack(spacing: 8) {
                            Image(systemName: "square.grid.2x2")
                                .font(.largeTitle).foregroundColor(.secondary)
                            Text("尚無從軟體源獲取的 App")
                                .foregroundColor(.secondary)
                            Text("到「軟體源」取得 App 後會出現在這裡")
                                .font(.subheadline).foregroundColor(.secondary)
                        }.frame(maxWidth: .infinity).padding(.vertical, 24)
                    }
                } else {
                    Section {
                        ForEach(filtered) { app in row(app) }
                            .onDelete { delete(filtered, $0) }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Library")
            .searchable(text: $search, prompt: "Search")
            .toolbar { toolbar }
            .safeAreaInset(edge: .top) { scopePicker }
            .sheet(item: $signing) { app in
                SigningView(appName: app.name) { markSigned(app) }
            }
            .sheet(item: $installing) { InstallPreviewView(app: $0) }
            .sheet(item: $info) { AppInfoView(app: $0) }
            .alert("檢查更新", isPresented: Binding(
                get: { updateNote != nil },
                set: { if !$0 { updateNote = nil } })) {
                Button("好") { updateNote = nil }
            } message: { Text(updateNote ?? "") }
        }.navigationViewStyle(.stack)
    }
    // Under the search bar: category tags only, nothing else.
    var scopePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(["全部", "發現", "應用", "遊戲"], id: \.self) { tag in
                    Button(tag) { scope = tag }
                        .font(.subheadline.bold()).lineLimit(1).fixedSize()
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .foregroundColor(scope == tag ? .white : .primary)
                        .background(scope == tag ? Color.accentColor
                                    : Color.secondary.opacity(0.18))
                        .clipShape(Capsule())
                }
            }.padding(.horizontal)
        }.padding(.vertical, 6)
            .background(Color(UIColor.systemGroupedBackground))
    }
    @ToolbarContentBuilder var toolbar: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) { EditButton() }
        ToolbarItem(placement: .navigationBarTrailing) {
            if editMode?.wrappedValue == .active && !selection.isEmpty {
                Button("刪除 \(selection.count)", role: .destructive) {
                    apps.removeAll { selection.contains($0.id) }
                    selection.removeAll()
                }
            } else {
                Button { checkUpdates() } label: {
                    if checking { ProgressView() }
                    else { Image(systemName: "arrow.clockwise") }
                }.disabled(checking)
            }
        }
    }
    func row(_ app: MockApp) -> some View {
        Button {
            if app.days != nil { installing = app } else { signing = app }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                AppRow(app: app) { signing = app }
                if app.isNew {
                    Text("新上架").font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Color.green).clipShape(Capsule())
                        .padding(.leading, 71)
                }
                if let s = app.source {
                    Label(s, systemImage: "globe")
                        .font(.caption).foregroundColor(.secondary)
                        .padding(.leading, 71)
                }
            }
        }.buttonStyle(.plain)
        .contextMenu {
            if app.days != nil {
                Button("Install", systemImage: "square.and.arrow.down") { installing = app }
                Button("Re-sign", systemImage: "signature") { signing = app }
            } else {
                Button("Sign", systemImage: "signature") { signing = app }
            }
            Button("App Info", systemImage: "info.circle") { info = app }
            Button("刪除", systemImage: "trash", role: .destructive) {
                apps.removeAll { $0.id == app.id }
            }
        }
    }
    func delete(_ list: [MockApp], _ offsets: IndexSet) {
        let ids = offsets.map { list[$0].id }
        apps.removeAll { ids.contains($0.id) }
    }
    func markSigned(_ app: MockApp) {
        if let i = apps.firstIndex(where: { $0.id == app.id }) { apps[i].days = 7 }
    }
    func checkUpdates() {
        checking = true; updateNote = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            checking = false
            updateNote = "已檢查軟體源更新：沒有可用更新"
        }
    }
}
