import Foundation
import WidgetKit

struct WidgetSnapshot: Codable, Sendable {
    var updatedAt: Date
    var isConnected: Bool?
    var interfaceName: String?
    var isExpensive: Bool?
    var radioTechnology: String?
    var lastDownloadMbps: Double?
    var lastUploadMbps: Double?
    var lastTestDate: Date?
    var measuredTotalBytes: Int64?

    init(updatedAt: Date = Date(),
         isConnected: Bool? = nil,
         interfaceName: String? = nil,
         isExpensive: Bool? = nil,
         radioTechnology: String? = nil,
         lastDownloadMbps: Double? = nil,
         lastUploadMbps: Double? = nil,
         lastTestDate: Date? = nil,
         measuredTotalBytes: Int64? = nil) {
        self.updatedAt = updatedAt
        self.isConnected = isConnected
        self.interfaceName = interfaceName
        self.isExpensive = isExpensive
        self.radioTechnology = radioTechnology
        self.lastDownloadMbps = lastDownloadMbps
        self.lastUploadMbps = lastUploadMbps
        self.lastTestDate = lastTestDate
        self.measuredTotalBytes = measuredTotalBytes
    }
}

enum SharedSnapshotStore {
    static let appGroupIdentifier = "group.com.private.lycaconnect"
    private static let key = "widgetSnapshot.v1"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupIdentifier) ?? .standard
    }

    static func read() -> WidgetSnapshot? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }

    static func write(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: key)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func clear() {
        defaults.removeObject(forKey: key)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func updateConnectivity(isConnected: Bool, interfaceName: String,
                                   isExpensive: Bool, radioTechnology: String?) {
        var snapshot = read() ?? WidgetSnapshot()
        snapshot.updatedAt = Date()
        snapshot.isConnected = isConnected
        snapshot.interfaceName = interfaceName
        snapshot.isExpensive = isExpensive
        snapshot.radioTechnology = radioTechnology
        write(snapshot)
    }

    static func updateSpeed(downloadMbps: Double?, uploadMbps: Double?,
                            lastTestDate: Date?, measuredTotalBytes: Int64?) {
        var snapshot = read() ?? WidgetSnapshot()
        snapshot.updatedAt = Date()
        snapshot.lastDownloadMbps = downloadMbps
        snapshot.lastUploadMbps = uploadMbps
        if let lastTestDate { snapshot.lastTestDate = lastTestDate }
        snapshot.measuredTotalBytes = measuredTotalBytes
        write(snapshot)
    }
}
