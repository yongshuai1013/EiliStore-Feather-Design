import SwiftUI

struct SettingRow: View {
    @EnvironmentObject var state: AppState
    let title: String; let symbol: String; var value: String = ""
    var body: some View {
        HStack {
            Image(systemName: symbol).foregroundColor(state.accent)
                .frame(width: 28)
            Text(title); Spacer()
            if !value.isEmpty {
                Text(value).foregroundColor(.secondary)
            }
        }
    }
}

// Feather SettingsView order
struct SettingsView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        NavigationView {
            Form {
                Section {
                    NavigationLink(destination: AboutView()) {
                        SettingRow(title: "About", symbol: "info.circle", value: "0.1.0") }
                    SettingRow(title: "回饋", symbol: "envelope")
                }
                Section {
                    NavigationLink(destination: AppearanceView()) {
                        SettingRow(title: "外觀", symbol: "paintpalette",
                                   value: state.themeName) }
                    NavigationLink(destination: AppIconStyleView()) {
                        SettingRow(title: "APP 圖標", symbol: "app.badge",
                                   value: state.iconName) }
                }
                Section {
                    NavigationLink(destination: AccountView()) {
                        SettingRow(title: "帳號", symbol: "person.crop.circle",
                                   value: "已登入") }
                    NavigationLink(destination: CertificatesView()) {
                        SettingRow(title: "證書", symbol: "checkmark.seal") }
                }
                Section(header: Text("功能")) {
                    NavigationLink(destination: AnisetteView()) {
                        SettingRow(title: "Anisette", symbol: "key",
                                   value: state.onDevice ? state.adiBackend : "遠端") }
                    NavigationLink(destination: AdvancedView()) {
                        SettingRow(title: "安裝與配對", symbol: "link") }
                    NavigationLink(destination: AdvancedView()) {
                        SettingRow(title: "進階", symbol: "gearshape.2",
                                   value: state.afcEnabled ? "AFC 開" : "") }
                }
                Section(header: Text("其他")) {
                    SettingRow(title: "檔案", symbol: "folder")
                    SettingRow(title: "日誌", symbol: "doc.text")
                }
                Section {
                    Button("重置設定", role: .destructive) { }
                }
            }
            .navigationTitle("設定")
        }.navigationViewStyle(.stack)
    }
}
