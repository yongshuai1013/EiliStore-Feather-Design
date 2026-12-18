import SwiftUI

// My Apps: SideStore shape, Feather rows. Plus menu, no sort.
struct MyAppsView: View {
    @EnvironmentObject var state: AppState
    @State private var signing: MockApp? = nil
    var body: some View {
        NavigationView {
            List {
                Section(header: NBHeader(title: "帳號")) {
                    HStack(spacing: 18) {
                        AppIconView(symbol: "person.crop.circle.fill", color: .blue, size: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("已登入")
                            Text("本機 UDID 已自動註冊")
                                .font(.subheadline).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                    }.padding(.vertical, 4)
                }
                Section(header: NBHeader(title: "Installed", count: signedApps.count)) {
                    ForEach(signedApps) { app in
                        AppRow(app: app)
                            .contextMenu {
                                Button("刷新", systemImage: "arrow.clockwise") { signing = app }
                                if state.afcEnabled {
                                    Button("直接 AFC 安裝", systemImage: "link") { }
                                }
                                Button("刪除", systemImage: "trash", role: .destructive) { }
                            }
                    }
                }
                Section {
                    Button("全部刷新（只換 Profile）") { signing = signedApps[0] }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("My Apps")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("匯入 IPA 直接簽名安裝", systemImage: "square.and.arrow.down") {
                        signing = importedApps[0]
                    }
                    Button("選擇刷新 App ID", systemImage: "arrow.clockwise") { }
                    Button("匯入圖示", systemImage: "photo") { }
                } label: { Image(systemName: "plus") } } }
            .sheet(item: $signing) { SigningView(appName: $0.name) }
        }.navigationViewStyle(.stack)
    }
}
