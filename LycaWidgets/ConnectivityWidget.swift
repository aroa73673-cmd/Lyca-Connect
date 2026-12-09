import SwiftUI
import WidgetKit

struct ConnectivityEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot?
}

struct ConnectivityProvider: TimelineProvider {
    func placeholder(in context: Context) -> ConnectivityEntry {
        ConnectivityEntry(date: Date(), snapshot: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (ConnectivityEntry) -> Void) {
        completion(ConnectivityEntry(date: Date(), snapshot: SharedSnapshotStore.read()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ConnectivityEntry>) -> Void) {
        let entry = ConnectivityEntry(date: Date(), snapshot: SharedSnapshotStore.read())
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct ConnectivityWidgetView: View {
    let entry: ConnectivityEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .foregroundStyle(WidgetPalette.cyan)
                Text("Connectivity")
                    .font(.caption.bold())
                    .foregroundStyle(WidgetPalette.textSecondary)
            }

            if let snapshot = entry.snapshot {
                Text(statusText(snapshot))
                    .font(.headline)
                    .foregroundStyle(.white)
                if let interface = snapshot.interfaceName {
                    Text(interface)
                        .font(.caption)
                        .foregroundStyle(WidgetPalette.textSecondary)
                }
                if let radio = snapshot.radioTechnology {
                    Text(radio)
                        .font(.caption2)
                        .foregroundStyle(WidgetPalette.textMuted)
                }
                if snapshot.isExpensive == true {
                    Text("Mobile data may be metered")
                        .font(.caption2)
                        .foregroundStyle(WidgetPalette.textMuted)
                }
                Text("Recorded on this device while the app ran")
                    .font(.caption2)
                    .foregroundStyle(WidgetPalette.textMuted)
                    .lineLimit(2)
            } else {
                Text("Open Lyca Connect")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Status appears after the app records it on this device. iOS does not expose it in the background.")
                    .font(.caption2)
                    .foregroundStyle(WidgetPalette.textMuted)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) { WidgetBackground() }
        .widgetURL(URL(string: "lycaconnect://home"))
    }

    private func statusText(_ snapshot: WidgetSnapshot) -> String {
        switch snapshot.isConnected {
        case true?: return "Connected"
        case false?: return "Not connected"
        case nil: return "Status not recorded"
        }
    }
}

struct ConnectivityWidget: Widget {
    let kind = "ConnectivityWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ConnectivityProvider()) { entry in
            ConnectivityWidgetView(entry: entry)
        }
        .configurationDisplayName("Connectivity Snapshot")
        .description("Shows the connectivity state Lyca Connect last recorded on this device. Never a guessed signal value.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
