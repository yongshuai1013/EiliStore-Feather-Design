import SwiftUI

struct RootTabs: View {
    var body: some View {
        TabView {
            SourcesView()
                .tabItem { Label("軟體源", systemImage: "globe.desk") }
            LibraryView()
                .tabItem { Label("資源庫", systemImage: "square.grid.2x2") }
            MyAppsView()
                .tabItem { Label("My Apps", systemImage: "apps.iphone") }
            SettingsView()
                .tabItem { Label("設定", systemImage: "gearshape.2") }
        }
    }
}

// Feather LibraryView: Edit / update+plus menu / search+scope / Signed+Imported
struct LibraryView: View {
    @State private var search = ""
    @State private var scope = "All"
    @State private var signing: MockApp? = nil
    var body: some View {
        NavigationView {
            List {
                if scope != "Imported" {
                    Section(header: NBHeader(title: "Signed", count: signedApps.count)) {
                        ForEach(signedApps) { AppRow(app: $0) }
                    }
                }
                if scope != "Signed" {
                    Section(header: NBHeader(title: "Imported", count: importedApps.count)) {
                        ForEach(importedApps) { app in
                            AppRow(app: app) { signing = app }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Library")
            .searchable(text: $search, prompt: "Search")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { EditButton() }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button { } label: { Image(systemName: "arrow.clockwise") }
                        Menu {
                            Button("從檔案匯入", systemImage: "folder") { }
                            Button("從 URL 匯入", systemImage: "link") { }
                        } label: { Image(systemName: "plus") }
                    }
                }
            }
            .safeAreaInset(edge: .top) {
                Picker("Scope", selection: $scope) {
                    Text("All").tag("All"); Text("Signed").tag("Signed")
                    Text("Imported").tag("Imported")
                }.pickerStyle(.segmented).padding(.horizontal)
            }
            .sheet(item: $signing) { SigningView(appName: $0.name) }
        }.navigationViewStyle(.stack)
    }
}
