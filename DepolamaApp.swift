import SwiftUI
import WidgetKit

@main
struct DepolamaApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var info = StorageInfo.current()

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                RingView(fraction: info.usedFraction, color: info.tint, lineWidth: 18)
                Text("%\(info.percent)")
                    .font(.largeTitle.bold())
                    .monospacedDigit()
            }
            .frame(width: 180, height: 180)

            VStack(spacing: 8) {
                Text("Kullanılan: \(formatBytes(info.used))")
                Text("Boş: \(formatBytes(info.free))")
                Text("Toplam: \(formatBytes(info.total))")
            }
            .font(.headline)

            Text("Widget eklemek için ana ekrana uzun bas, + işaretine dokun ve Depolama'yı seç.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                info = .current()
                WidgetCenter.shared.reloadAllTimelines()
            }
        }
    }
}
