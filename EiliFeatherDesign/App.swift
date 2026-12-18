import SwiftUI

@main
struct EiliFeatherDesignApp: App {
    @StateObject private var state = AppState()
    var body: some Scene {
        WindowGroup {
            RootTabs()
                .environmentObject(state)
                .accentColor(state.accent)
                .preferredColorScheme(state.colorScheme)
        }
    }
}

final class AppState: ObservableObject {
    @AppStorage("themeName") var themeName = "Default"
    @AppStorage("appearance") var appearance = "System"
    @AppStorage("iconName") var iconName = "Blue"
    @AppStorage("afcEnabled") var afcEnabled = false
    @AppStorage("onDevice") var onDevice = true
    @AppStorage("adiBackend") var adiBackend = "Android"
    @AppStorage("sourceStyle") var sourceStyle = "Standard"

    var accent: Color {
        Theme.all.first(where: { $0.name == themeName })?.color
            ?? Theme.all[0].color
    }
    var colorScheme: ColorScheme? {
        appearance == "Dark" ? .dark : appearance == "Light" ? .light : nil
    }
}

struct Theme: Identifiable {
    let name: String; let color: Color
    var id: String { name }
    static let all: [Theme] = [
        .init(name: "Default", color: Color(red: 0.518, green: 0.557, blue: 0.976)),
        .init(name: "Blue", color: .blue), .init(name: "Teal", color: .teal),
        .init(name: "Green", color: .green), .init(name: "Orange", color: .orange),
        .init(name: "Pink", color: .pink), .init(name: "Purple", color: .purple),
        .init(name: "Red", color: .red), .init(name: "Indigo", color: .indigo),
        .init(name: "Mint", color: .mint), .init(name: "Brown", color: .brown),
    ]
}
