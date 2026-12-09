import Foundation

/// Shared formatters. All numbers shown in the app come from real measurements
/// or user-entered values — formatters never invent data.
enum Formatters {
    /// Mbps with one decimal, e.g. "42.3 Mbps".
    static func megabitsPerSecond(_ value: Double) -> String {
        String(format: "%.1f Mbps", value)
    }

    /// Latency in ms with no decimals, e.g. "38 ms".
    static func milliseconds(_ value: Double) -> String {
        String(format: "%.0f ms", value)
    }

    /// Byte count as a human-readable string, e.g. "25.0 MB".
    static func bytes(_ count: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useGB, .useKB]
        formatter.countStyle = .decimal
        return formatter.string(fromByteCount: count)
    }

    /// Megabytes as "1,234.5 MB" or "2.5 GB" when large.
    static func megabytes(_ value: Double) -> String {
        if value >= 1024 {
            return String(format: "%.2f GB", value / 1024.0)
        }
        return String(format: "%.1f MB", value)
    }

    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()

    static let dayOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    static func date(_ date: Date) -> String { shortDate.string(from: date) }
    static func day(_ date: Date) -> String { dayOnly.string(from: date) }

    /// CSV export of speed-test history.
    static func csvForTests(_ results: [SpeedTestResult]) -> String {
        var lines = ["date,kind,mbps,bytes_transferred,duration_seconds"]
        for result in results {
            let iso = ISO8601DateFormatter().string(from: result.date)
            lines.append("\(iso),\(result.kind.rawValue),\(String(format: "%.2f", result.megabitsPerSecond)),\(result.bytesTransferred),\(String(format: "%.2f", result.durationSeconds))")
        }
        return lines.joined(separator: "\n")
    }

    /// CSV export of manual usage entries.
    static func csvForUsage(_ entries: [ManualUsageEntry]) -> String {
        var lines = ["date,megabytes,note"]
        for entry in entries {
            let iso = ISO8601DateFormatter().string(from: entry.date)
            let note = entry.note.replacingOccurrences(of: ",", with: ";")
            lines.append("\(iso),\(String(format: "%.1f", entry.megabytes)),\(note)")
        }
        return lines.joined(separator: "\n")
    }
}
