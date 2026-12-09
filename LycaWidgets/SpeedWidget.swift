import SwiftUI
import WidgetKit

struct SpeedEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot?
}

struct SpeedProvider: TimelineProvider {
    func placeholder(in context: Context) -> SpeedEntry {
        SpeedEntry(date: Date(), snapshot: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (SpeedEntry) -> Void) {
        completion(SpeedEntry(date: Date(), snapshot: SharedSnapshotStore.read()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SpeedEntry>) -> Void) {
        let entry = SpeedEntry(date: Date(), snapshot: SharedSnapshotStore.read())
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct SpeedWidgetView: View {
    let entry: SpeedEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "speedometer")
                    .foregroundStyle(WidgetPalette.cyan)
                Text("Last Speed Test")
                    .font(.caption.bold())
                    .foregroundStyle(WidgetPalette.textSecondary)
            }

            if let download = entry.snapshot?.lastDownloadMbps {
                Text(widgetMbps(download))
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("Download")
                    .font(.caption2)
                    .foregroundStyle(WidgetPalette.textMuted)
                if let upload = entry.snapshot?.lastUploadMbps {
                    Text("Upload \(widgetMbps(upload))")
                        .font(.caption)
                        .foregroundStyle(WidgetPalette.textSecondary)
                }
                if let date = entry.snapshot?.lastTestDate {
                    Text(date, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(WidgetPalette.textMuted)
                }
                Text("Measured by a test you ran")
                    .font(.caption2)
                    .foregroundStyle(WidgetPalette.textMuted)
                    .lineLimit(2)
            } else {
                Text("No speed test yet")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Open Lyca Connect to run a test. The app asks before using mobile data.")
                    .font(.caption2)
                    .foregroundStyle(WidgetPalette.textMuted)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) { WidgetBackground() }
        .widgetURL(URL(string: "lycaconnect://lab"))
    }
}

struct SpeedWidget: Widget {
    let kind = "SpeedWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SpeedProvider()) { entry in
            SpeedWidgetView(entry: entry)
        }
        .configurationDisplayName("Last Speed Test")
        .description("Shows the most recent download and upload measurements you recorded in Lyca Connect.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
