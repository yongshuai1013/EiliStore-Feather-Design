import SwiftUI

struct MockApp: Identifiable {
    let name: String; let version: String; let bundle: String
    let symbol: String; let color: Color; let days: Int?
    var id: String { bundle }
}
let signedApps: [MockApp] = [
    .init(name: "EiliStore", version: "0.1.0", bundle: "com.eili.eilistore", symbol: "bolt.fill", color: .blue, days: 6),
    .init(name: "LiveContainer", version: "2.1.1", bundle: "com.kdt.livecontainer", symbol: "shippingbox.fill", color: .indigo, days: 96),
    .init(name: "Feather", version: "1.4.1", bundle: "kh.crysalis.feather", symbol: "leaf.fill", color: .purple, days: 347),
]
let importedApps: [MockApp] = [
    .init(name: "Winston", version: "1.1.5", bundle: "io.cafe.winston", symbol: "message.fill", color: .orange, days: nil),
    .init(name: "Aidoku", version: "0.6.9", bundle: "xyz.skitty.Aidoku", symbol: "book.fill", color: .pink, days: nil),
]
struct MockSource: Identifiable {
    let name: String; let url: String; let symbol: String; let color: Color
    var id: String { url }
}
let mockSources: [MockSource] = [
    .init(name: "AltStore", url: "https://apps.altstore.io", symbol: "a.circle.fill", color: .teal),
    .init(name: "SideStore", url: "https://apps.sidestore.io", symbol: "s.circle.fill", color: .blue),
    .init(name: "Feather", url: "https://repo.feather.example", symbol: "leaf.fill", color: .purple),
]

// Feather NBSection: title2 bold + count capsule
struct NBHeader: View {
    let title: String; var count: Int? = nil
    var body: some View {
        HStack {
            Text(title).font(.title2.bold()).foregroundColor(.primary)
                .textCase(nil)
            if let count = count {
                Text("\(count)").font(.subheadline.bold())
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.18))
                    .clipShape(Capsule())
            }
            Spacer()
        }.padding(.top, 8)
    }
}
struct AppIconView: View {
    let symbol: String; let color: Color; var size: CGFloat = 57
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.2337)
                .fill(LinearGradient(colors: [color, color.opacity(0.65)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
            Image(systemName: symbol).font(.system(size: size * 0.45))
                .foregroundColor(.white)
        }.frame(width: size, height: size)
    }
}
struct Pill: View {
    let text: String; let bg: Color; let fg: Color
    var body: some View {
        Text(text).font(.headline.bold()).foregroundColor(fg)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(bg).clipShape(Capsule())
    }
}

struct AppRow: View {
    @EnvironmentObject var state: AppState
    let app: MockApp; var onSign: (() -> Void)? = nil
    var body: some View {
        HStack(spacing: 18) {
            AppIconView(symbol: app.symbol, color: app.color)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name).font(.body)
                Text("\(app.version) • \(app.bundle)")
                    .font(.subheadline).foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            if let days = app.days {
                Pill(text: "\(days) days",
                     bg: (days <= 7 ? Color.red : Color.green).opacity(0.85),
                     fg: .white)
            } else {
                Button { onSign?() } label: {
                    Pill(text: "Sign",
                         bg: Color.secondary.opacity(0.18), fg: state.accent)
                }.buttonStyle(.plain)
            }
        }.padding(.vertical, 4)
    }
}
// Signing progress (mock): SideStore shape, no options page
struct SigningView: View {
    @Environment(\.presentationMode) var dismiss
    @State private var step = 0
    let appName: String
    let steps = ["註冊本機 UDID", "App ID", "下載 Profile", "簽名", "安裝"]
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                ProgressView(value: Double(step), total: Double(steps.count))
                ForEach(steps.indices, id: \.self) { i in
                    HStack {
                        Image(systemName: i < step ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(i < step ? .green : .secondary)
                        Text(steps[i]); Spacer()
                    }
                }
                Spacer()
            }.padding()
            .navigationTitle("簽名 \(appName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) {
                Button("完成") { dismiss.wrappedValue.dismiss() } } }
            .onAppear {
                for i in 1...steps.count {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.6) { step = i }
                }
            }
        }
    }
}
