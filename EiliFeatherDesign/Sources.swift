import SwiftUI

// Feather SourcesView
struct SourcesView: View {
    @State private var search = ""
    @State private var adding = false
    var body: some View {
        NavigationView {
            List {
                Section {
                    NavigationLink(destination: SourceDetailView(source: mockSources[0])) {
                        HStack(spacing: 18) {
                            AppIconView(symbol: "globe", color: .gray)
                            Text("全部軟體源").font(.body)
                        }.padding(.vertical, 4)
                    }
                }
                Section(header: NBHeader(title: "Repositories", count: mockSources.count)) {
                    ForEach(mockSources) { source in
                        NavigationLink(destination: SourceDetailView(source: source)) {
                            HStack(spacing: 18) {
                                AppIconView(symbol: source.symbol, color: source.color)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(source.name).lineLimit(1)
                                    Text(source.url).font(.subheadline)
                                        .foregroundColor(.secondary).lineLimit(1)
                                        .truncationMode(.middle)
                                }
                            }.padding(.vertical, 4)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Sources")
            .searchable(text: $search, prompt: "Search")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) {
                Button { adding = true } label: { Image(systemName: "plus") } } }
            .sheet(isPresented: $adding) { AddSourceView() }
        }.navigationViewStyle(.stack)
    }
}

// Feather SourcesAddView sheet
struct AddSourceView: View {
    @Environment(\.presentationMode) var dismiss
    @State private var url = ""
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Source URL"),
                        footer: Text("輸入 AltStore 相容軟體源網址")) {
                    TextField("https://", text: $url)
                        .autocapitalization(.none).disableAutocorrection(true)
                }
                Section {
                    Button("匯入來源") { }
                    Button("匯出來源") { }
                }
                Section(header: NBHeader(title: "Featured")) {
                    ForEach(mockSources) { s in
                        HStack(spacing: 18) {
                            AppIconView(symbol: s.symbol, color: s.color, size: 44)
                            Text(s.name); Spacer()
                            Pill(text: "↓ 加入", bg: Color.secondary.opacity(0.18),
                                 fg: .accentColor)
                        }
                    }
                }
            }
            .navigationTitle("新增來源")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss.wrappedValue.dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") { dismiss.wrappedValue.dismiss() } }
            }
        }
    }
}

// Feather SourceAppsView: sort menu only here, news card, Get pill
struct SourceDetailView: View {
    @EnvironmentObject var state: AppState
    let source: MockSource
    @State private var search = ""
    @State private var signing: MockApp? = nil
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("News").font(.headline)
                    Text("\(source.name) 最新更新").foregroundColor(.secondary)
                }.padding(.vertical, 8)
            }
            Section(header: NBHeader(title: "Apps", count: signedApps.count)) {
                ForEach(signedApps) { app in
                    HStack(spacing: 18) {
                        ZStack(alignment: .bottomLeading) {
                            AppIconView(symbol: app.symbol, color: app.color)
                            AppIconView(symbol: source.symbol, color: source.color, size: 20)
                                .offset(x: -4, y: 4)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(app.name).lineLimit(1)
                            Text(state.sourceStyle == "Big Description"
                                 ? "\(app.version) • \(app.bundle) — 詳細描述"
                                 : "\(app.version) • \(app.bundle)")
                                .font(.subheadline).foregroundColor(.secondary)
                        }
                        Spacer()
                        Button { signing = app } label: {
                            Pill(text: "取得", bg: Color.secondary.opacity(0.18),
                                 fg: state.accent)
                        }.buttonStyle(.plain)
                    }.padding(.vertical, 4)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(source.name)
        .searchable(text: $search, prompt: "Search")
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button("名稱", systemImage: "textformat") { }
                Button("更新日期", systemImage: "calendar") { }
            } label: { Image(systemName: "arrow.up.arrow.down") } } }
        .sheet(item: $signing) { SigningView(appName: $0.name) }
    }
}
