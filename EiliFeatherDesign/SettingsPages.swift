import SwiftUI

// Feather AppearanceView
struct AppearanceView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        Form {
            Section(header: Text("UI Style")) {
                Picker("UI Style", selection: $state.appearance) {
                    Text("System").tag("System")
                    Text("Light").tag("Light")
                    Text("Dark").tag("Dark")
                }.pickerStyle(.segmented)
            }
            Section(header: Text("Theme")) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(Theme.all) { theme in
                            VStack(spacing: 6) {
                                Circle().fill(theme.color)
                                    .frame(width: 44, height: 44)
                                    .overlay(Circle().stroke(
                                        state.themeName == theme.name
                                            ? Color.primary : Color.clear,
                                        lineWidth: 2))
                                Text(theme.name).font(.caption)
                            }
                            .onTapGesture { state.themeName = theme.name }
                        }
                    }.padding(.vertical, 4)
                }
            }
            Section(header: Text("Store Cell Appearance")) {
                Picker("樣式", selection: $state.sourceStyle) {
                    Text("Standard").tag("Standard")
                    Text("Big Description").tag("Big Description")
                }.pickerStyle(.segmented)
            }
        }.navigationTitle("外觀")
    }
}

// SideStore-style icon picker: grouped list, EL six colors
struct AppIconStyleView: View {
    @EnvironmentObject var state: AppState
    let icons: [(String, Color, String?)] = [
        ("Blue", .blue, nil), ("Teal", .teal, "AppIconTeal"),
        ("Green", .green, "AppIconGreen"), ("Orange", .orange, "AppIconOrange"),
        ("Pink", .pink, "AppIconPink"), ("Purple", .purple, "AppIconPurple"),
    ]
    var body: some View {
        List {
            Section(header: NBHeader(title: "EL")) {
                ForEach(icons, id: \.0) { icon in
                    Button {
                        state.iconName = icon.0
                        UIApplication.shared.setAlternateIconName(icon.2)
                    } label: {
                        HStack(spacing: 18) {
                            AppIconView(symbol: "bolt.fill", color: icon.1, size: 57)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(icon.0).foregroundColor(.primary)
                                Text("EL \(icon.0)").font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            if state.iconName == icon.0 {
                                Image(systemName: "checkmark")
                                    .foregroundColor(state.accent)
                            }
                        }.padding(.vertical, 4)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("APP 圖標")
    }
}

struct AccountView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        Form {
            Section(header: Text("帳號")) {
                SettingRow(title: "Apple ID", symbol: "person.crop.circle", value: "已登入")
                SettingRow(title: "團隊", symbol: "person.2", value: "Personal Team")
                SettingRow(title: "登入所用 ADI 後端", symbol: "key",
                           value: state.onDevice ? state.adiBackend : "遠端")
                SettingRow(title: "本機 UDID", symbol: "iphone", value: "已自動註冊")
            }
            Section { Button("登出", role: .destructive) { } }
        }.navigationTitle("帳號")
    }
}
struct CertificatesView: View {
    var body: some View {
        Form {
            Section(header: Text("目前證書")) {
                SettingRow(title: "開發證書", symbol: "checkmark.seal", value: "有效")
            }
            Section {
                SettingRow(title: "App ID", symbol: "app.badge", value: "3")
                SettingRow(title: "裝置", symbol: "iphone", value: "1")
                SettingRow(title: "Profile", symbol: "doc.badge.gearshape", value: "3")
            }
        }.navigationTitle("證書")
    }
}
struct AboutView: View {
    var body: some View {
        Form {
            Section {
                SettingRow(title: "Eili UI", symbol: "info.circle", value: "0.1.0 (1)")
                SettingRow(title: "設計", symbol: "paintpalette", value: "Feather 形狀")
            }
        }.navigationTitle("About")
    }
}

// #540 shape: switch off = remote (not in list), ADI menu 3 local only
struct AnisetteView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        Form {
            Section(header: Text("ANISETTE")) {
                Toggle("On-Device Anisette", isOn: $state.onDevice)
                HStack {
                    Text("目前 ADI 後端"); Spacer()
                    Menu {
                        ForEach(["Android", "macOS", "Windows"], id: \.self) { name in
                            Button {
                                state.adiBackend = name; state.onDevice = true
                            } label: {
                                if state.adiBackend == name && state.onDevice {
                                    Label("\(name) ADI（本機）", systemImage: "checkmark")
                                } else { Text("\(name) ADI（本機）") }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(state.onDevice ? "\(state.adiBackend) ADI（本機）" : "遠端伺服器")
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption).foregroundColor(.secondary)
                        }
                    }
                }
                SettingRow(title: "ADI 來源", symbol: "link", value: "adi.json")
                HStack {
                    Text("Client Info 預設"); Spacer()
                    Text("跟隨 ADI 後端").foregroundColor(.secondary)
                }
                Button("Reset adi.pb", role: .destructive) { }
            }
        }.navigationTitle("Anisette")
    }
}
struct AdvancedView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        Form {
            Section(header: Text("進階"),
                    footer: Text("開啟後 My Apps 長按選單多「直接 AFC 安裝」")) {
                Toggle("在 App 選單顯示直接 AFC 安裝", isOn: $state.afcEnabled)
            }
            Section(header: Text("連線與配對")) {
                SettingRow(title: "配對檔", symbol: "doc.badge.gearshape", value: "已載入")
                SettingRow(title: "連線", symbol: "link", value: "LocalDevVPN")
            }
        }.navigationTitle("進階")
    }
}
