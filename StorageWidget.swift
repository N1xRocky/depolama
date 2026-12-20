import WidgetKit
import SwiftUI

struct StorageEntry: TimelineEntry {
    let date: Date
    let info: StorageInfo
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> StorageEntry {
        StorageEntry(date: .now, info: StorageInfo(total: 256_000_000_000, free: 90_000_000_000))
    }

    func getSnapshot(in context: Context, completion: @escaping (StorageEntry) -> Void) {
        completion(StorageEntry(date: .now, info: .current()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StorageEntry>) -> Void) {
        let entry = StorageEntry(date: .now, info: .current())
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

struct StorageWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: StorageEntry

    var body: some View {
        switch family {
        case .systemMedium: medium
        case .accessoryCircular: lockScreen
        default: small
        }
    }

    private var small: some View {
        VStack(spacing: 8) {
            ZStack {
                RingView(fraction: entry.info.usedFraction, color: entry.info.tint, lineWidth: 11)
                Text("%\(entry.info.percent)")
                    .font(.title3.bold())
                    .monospacedDigit()
            }
            .frame(width: 86, height: 86)

            Text("\(formatBytes(entry.info.free)) boş")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    private var medium: some View {
        HStack(spacing: 20) {
            ZStack {
                RingView(fraction: entry.info.usedFraction, color: entry.info.tint, lineWidth: 14)
                Text("%\(entry.info.percent)")
                    .font(.title2.bold())
                    .monospacedDigit()
            }
            .frame(width: 100, height: 100)

            VStack(alignment: .leading, spacing: 8) {
                Label("Depolama", systemImage: "internaldrive.fill")
                    .font(.headline)
                row("Kullanılan", formatBytes(entry.info.used), entry.info.tint)
                row("Boş", formatBytes(entry.info.free), .secondary)
                row("Toplam", formatBytes(entry.info.total), .secondary)
            }
            Spacer(minLength: 0)
        }
    }

    private var lockScreen: some View {
        Gauge(value: entry.info.usedFraction) {
            Image(systemName: "internaldrive")
        } currentValueLabel: {
            Text("\(entry.info.percent)")
        }
        .gaugeStyle(.accessoryCircular)
    }

    private func row(_ title: String, _ value: String, _ color: Color) -> some View {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(color)
                .monospacedDigit()
        }
    }
}

@main
struct StorageWidget: Widget {
    let kind = "StorageWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            StorageWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Depolama")
        .description("Cihazındaki depolama durumunu gösterir.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}
