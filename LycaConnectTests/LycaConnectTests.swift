import XCTest
@testable import LycaConnect

// MARK: - Speed test math

final class SpeedTestMathTests: XCTestCase {
    func testMbpsFromBytesAndSeconds() {
        // 25 MB in 10 s = 20 Mbps
        XCTAssertEqual(SpeedTestService.megabitsPerSecond(bytes: 25_000_000, seconds: 10), 20.0, accuracy: 0.001)
    }

    func testMbpsZeroSecondsReturnsZero() {
        XCTAssertEqual(SpeedTestService.megabitsPerSecond(bytes: 1_000_000, seconds: 0), 0)
    }

    func testMbpsZeroBytesReturnsZero() {
        XCTAssertEqual(SpeedTestService.megabitsPerSecond(bytes: 0, seconds: 5), 0)
    }
}

// MARK: - Formatters

final class FormatterTests: XCTestCase {
    func testMbpsFormatting() {
        XCTAssertEqual(Formatters.megabitsPerSecond(42.34), "42.3 Mbps")
    }

    func testMillisecondsFormatting() {
        XCTAssertEqual(Formatters.milliseconds(38.6), "39 ms")
    }

    func testMegabytesFormatting() {
        XCTAssertEqual(Formatters.megabytes(512), "512.0 MB")
        XCTAssertEqual(Formatters.megabytes(2048), "2.00 GB")
    }

    func testCSVForTestsHasHeader() {
        let result = SpeedTestResult(kind: .download, megabitsPerSecond: 50, bytesTransferred: 25_000_000, durationSeconds: 4)
        let csv = Formatters.csvForTests([result])
        XCTAssertTrue(csv.hasPrefix("date,kind,mbps,bytes_transferred,duration_seconds"))
        XCTAssertTrue(csv.contains("download"))
    }

    func testCSVForUsageHasHeader() {
        let entry = ManualUsageEntry(megabytes: 100, note: "test")
        let csv = Formatters.csvForUsage([entry])
        XCTAssertTrue(csv.hasPrefix("date,megabytes,note"))
    }
}

// MARK: - Keychain round-trip

final class KeychainTests: XCTestCase {
    func testSaveReadDeletePhoneNumber() throws {
        let helper = KeychainHelper.shared
        // CI simulators run the app unsigned; on some runners the
        // simulator Keychain is unavailable (e.g. errSecMissingEntitlement
        // -34018, errSecNotAvailable -25291). That is an environment limit,
        // not an app bug — skip honestly instead of failing on it. The
        // round-trip itself still runs wherever a Keychain exists,
        // including on a real signed device.
        let probe = helper.probeAvailability()
        if probe != errSecSuccess && probe != errSecDuplicateItem {
            throw XCTSkip("Keychain unavailable in this environment (OSStatus \(probe)); round-trip cannot run here")
        }
        helper.deletePhoneNumber()
        XCTAssertNil(helper.readPhoneNumber())
        XCTAssertTrue(helper.savePhoneNumber("+447700900123"))
        XCTAssertEqual(helper.readPhoneNumber(), "+447700900123")
        XCTAssertTrue(helper.hasPhoneNumber)
        XCTAssertTrue(helper.deletePhoneNumber())
        XCTAssertNil(helper.readPhoneNumber())
    }
}

// MARK: - UsageStore

@MainActor
final class UsageStoreTests: XCTestCase {
    func testAddAndTotal() {
        let store = UsageStore.shared
        store.clearAll()
        let now = Date()
        store.add(ManualUsageEntry(date: now, megabytes: 100))
        store.add(ManualUsageEntry(date: now, megabytes: 50))
        XCTAssertEqual(store.entries.count, 2)
        XCTAssertEqual(store.totalMegabytes(from: now.addingTimeInterval(-60), to: now.addingTimeInterval(60)), 150)
        store.clearAll()
    }

    func testPruneByRetention() {
        let store = UsageStore.shared
        store.clearAll()
        let old = Calendar.current.date(byAdding: .day, value: -100, to: Date())!
        store.add(ManualUsageEntry(date: old, megabytes: 10))
        store.add(ManualUsageEntry(date: Date(), megabytes: 20))
        store.prune(retentionDays: 30)
        XCTAssertEqual(store.entries.count, 1)
        XCTAssertEqual(store.entries.first?.megabytes, 20)
        store.clearAll()
    }

    func testSumByDayAggregation() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let entries = [
            ManualUsageEntry(date: today, megabytes: 100),
            ManualUsageEntry(date: today.addingTimeInterval(3600), megabytes: 50),
            ManualUsageEntry(date: today.addingTimeInterval(86400), megabytes: 25)
        ]
        let sums = UsageStore.sumByDay(entries)
        XCTAssertEqual(sums.count, 2)
        XCTAssertEqual(sums[today], 150)
    }
}

// MARK: - ProfileStore

@MainActor
final class ProfileStoreTests: XCTestCase {
    func testSaveAndLoadProfile() {
        let store = ProfileStore.shared
        let profile = SIMProfile(planName: "Test Plan", contractStartDate: nil, renewalDate: nil, notes: "hello")
        store.save(profile)
        XCTAssertEqual(store.profile.planName, "Test Plan")
        XCTAssertEqual(store.profile.notes, "hello")
        store.deleteProfile()
        XCTAssertEqual(store.profile.planName, SIMProfile.default.planName)
    }
}

// MARK: - Analytics aggregation

@MainActor
final class AnalyticsAggregationTests: XCTestCase {
    func testMeasuredBytesByDay() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let results = [
            SpeedTestResult(date: today, kind: .download, megabitsPerSecond: 50, bytesTransferred: 25_000_000, durationSeconds: 4),
            SpeedTestResult(date: today.addingTimeInterval(3600), kind: .upload, megabitsPerSecond: 10, bytesTransferred: 10_000_000, durationSeconds: 8)
        ]
        let byDay = TestHistoryStore.measuredBytesByDay(results)
        XCTAssertEqual(byDay[today], 35_000_000)
    }

    func testPingAverage() {
        let samples = [PingSample(host: "1.1.1.1", milliseconds: 20),
                       PingSample(host: "1.1.1.1", milliseconds: 40)]
        XCTAssertEqual(PingService.averageMilliseconds(samples), 30)
        XCTAssertNil(PingService.averageMilliseconds([]))
    }
}

// MARK: - Mock download (no real network in unit tests)

final class MockURLProtocol: URLProtocol {
    // Test-only mock state, set once before each test and only read while
    // the mocked session runs. nonisolated(unsafe) is the standard
    // Swift 6 escape hatch for such single-threaded test fixtures.
    nonisolated(unsafe) static var responseData = Data(count: 1_000_000)
    nonisolated(unsafe) static var statusCode = 200

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let response = HTTPURLResponse(url: request.url!, statusCode: Self.statusCode,
                                       httpVersion: nil, headerFields: ["Content-Length": "\(Self.responseData.count)"])!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.responseData)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class SpeedTestMockTests: XCTestCase {
    func testDownloadWithMockSession() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)
        let service = SpeedTestService(session: session)
        let result = try await service.runDownload { _ in }
        XCTAssertEqual(result.kind, .download)
        XCTAssertEqual(result.bytesTransferred, 1_000_000)
        XCTAssertGreaterThan(result.megabitsPerSecond, 0)
    }
}
