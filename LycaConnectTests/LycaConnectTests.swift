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

    func testMockDownloadWithSizeAndEndpoint() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)
        let service = SpeedTestService(session: session)
        let result = try await service.runDownload(endpoint: .cloudflare, bytes: 2_000_000) { _ in }
        XCTAssertEqual(result.kind, .download)
        XCTAssertEqual(result.bytesTransferred, 1_000_000)
    }
}

// MARK: - Speed engine configuration

final class SpeedTestConfigurationTests: XCTestCase {
    func testSizeBytes() {
        XCTAssertEqual(SpeedTestSize.small.downloadBytes, 2_000_000)
        XCTAssertEqual(SpeedTestSize.medium.downloadBytes, 10_000_000)
        XCTAssertEqual(SpeedTestSize.large.downloadBytes, 25_000_000)
        XCTAssertEqual(SpeedTestSize.small.uploadBytes, 1_000_000)
        XCTAssertEqual(SpeedTestSize.large.uploadBytes, 10_000_000)
    }

    func testEndpointEstimates() {
        XCTAssertEqual(SpeedTestEndpoint.cloudflare.estimatedDownloadBytes(for: .medium), 10_000_000)
        XCTAssertEqual(SpeedTestEndpoint.cloudflare.estimatedTotalBytes(for: .small), 3_000_000)
        XCTAssertEqual(SpeedTestEndpoint.ovh.estimatedDownloadBytes(for: .small), 1_000_000)
        XCTAssertEqual(SpeedTestEndpoint.ovh.estimatedDownloadBytes(for: .large), 10_000_000)
        XCTAssertEqual(SpeedTestEndpoint.ovh.estimatedUploadBytes(for: .large), 0)
        XCTAssertFalse(SpeedTestEndpoint.ovh.supportsUpload)
        XCTAssertTrue(SpeedTestEndpoint.cloudflare.supportsUpload)
    }

    func testOVHFileSelection() {
        XCTAssertEqual(SpeedTestEndpoint.ovh.downloadURL(bytes: 500_000)?.lastPathComponent, "1Mb.dat")
        XCTAssertEqual(SpeedTestEndpoint.ovh.downloadURL(bytes: 2_000_000)?.lastPathComponent, "1Mb.dat")
        XCTAssertEqual(SpeedTestEndpoint.ovh.downloadURL(bytes: 10_000_000)?.lastPathComponent, "10Mb.dat")
        XCTAssertNil(SpeedTestEndpoint.ovh.uploadURL)
    }
}

// MARK: - Jitter

final class JitterTests: XCTestCase {
    func testJitterMeanAbsoluteDifference() {
        let samples = [PingSample(host: "a", milliseconds: 20),
                       PingSample(host: "a", milliseconds: 40),
                       PingSample(host: "a", milliseconds: 30)]
        XCTAssertEqual(PingService.jitterMilliseconds(samples) ?? 0, 15, accuracy: 0.001)
    }

    func testJitterNeedsTwoSamples() {
        XCTAssertNil(PingService.jitterMilliseconds([]))
        XCTAssertNil(PingService.jitterMilliseconds([PingSample(host: "a", milliseconds: 10)]))
    }
}

// MARK: - Billing cycles

@MainActor
final class PlanCycleTests: XCTestCase {
    private func makeProfile() -> PlanProfile {
        var profile = PlanProfile.defaultProfile()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        profile.contractStartDate = calendar.date(from: DateComponents(year: 2024, month: 1, day: 15))!
        profile.contractMonths = 24
        return profile
    }

    func testCycleCountAndBoundaries() {
        let profile = makeProfile()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let cycles = PlanStore.cycles(for: profile, calendar: calendar)
        XCTAssertEqual(cycles.count, 24)
        XCTAssertEqual(calendar.dateComponents([.day], from: cycles[0].start).day, 15)
        XCTAssertEqual(cycles[1].start, calendar.date(byAdding: .month, value: 1, to: cycles[0].start))
    }

    func testCycleContainingDate() {
        let profile = makeProfile()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let date = calendar.date(from: DateComponents(year: 2024, month: 3, day: 1))!
        let cycle = PlanStore.cycle(containing: date, profile: profile, calendar: calendar)
        XCTAssertEqual(cycle?.index, 1)
        let next = PlanStore.nextCycleStart(profile: profile, now: date, calendar: calendar)
        XCTAssertEqual(calendar.dateComponents([.month], from: next!).month, 3)
        XCTAssertEqual(calendar.dateComponents([.day], from: next!).day, 15)
    }
}

// MARK: - Network history helpers

@MainActor
final class NetworkHistoryTests: XCTestCase {
    func testUptimeAndFailureCount() {
        let now = Date()
        let samples = [
            ConnectivitySample(date: now.addingTimeInterval(-300), isConnected: true, interface: "Wi-Fi", isExpensive: false),
            ConnectivitySample(date: now.addingTimeInterval(-200), isConnected: false, interface: "Wi-Fi", isExpensive: false),
            ConnectivitySample(date: now.addingTimeInterval(-100), isConnected: true, interface: "Wi-Fi", isExpensive: false)
        ]
        XCTAssertEqual(NetworkHistoryStore.failureCount(samples: samples), 1)
        let uptime = NetworkHistoryStore.uptimePercent(samples: samples, since: now.addingTimeInterval(-400))
        XCTAssertEqual(uptime ?? 0, 66.666, accuracy: 0.1)
    }

    func testAverageLatency() {
        let now = Date()
        let records = [
            DiagnosticRecord(date: now, latencyMilliseconds: 20, httpsSucceeded: true, source: "test"),
            DiagnosticRecord(date: now.addingTimeInterval(-10), latencyMilliseconds: 40, httpsSucceeded: true, source: "test")
        ]
        XCTAssertEqual(NetworkHistoryStore.averageLatency(samples: records, since: now.addingTimeInterval(-60)) ?? 0, 30, accuracy: 0.001)
    }

    func testEmptyHistoryHasNoUptime() {
        XCTAssertNil(NetworkHistoryStore.uptimePercent(samples: [], since: Date()))
    }
}

// MARK: - Advisor

final class AdvisorTests: XCTestCase {
    private func step(_ kind: AdvisorStep.Kind, passed: Bool?) -> AdvisorStep {
        AdvisorStep(kind: kind, title: kind.rawValue, measured: true, passed: passed, evidence: "")
    }

    func testHealthyRecommendation() {
        let steps = [step(.connectivity, passed: true), step(.internet, passed: true),
                     step(.dns, passed: true), step(.https, passed: true)]
        XCTAssertEqual(AdvisorEngine.recommendation(for: steps), L10n.text("advisor.recommendation.healthy"))
    }

    func testOfflineRecommendation() {
        let steps = [step(.connectivity, passed: false), step(.internet, passed: false)]
        XCTAssertEqual(AdvisorEngine.recommendation(for: steps), L10n.text("advisor.recommendation.offline"))
    }

    func testDNSFailureRecommendation() {
        let steps = [step(.connectivity, passed: true), step(.internet, passed: true), step(.dns, passed: false)]
        XCTAssertEqual(AdvisorEngine.recommendation(for: steps), L10n.text("advisor.recommendation.dnsFailure"))
    }

    func testHTTPSFailureRecommendation() {
        let steps = [step(.connectivity, passed: true), step(.internet, passed: true),
                     step(.dns, passed: true), step(.https, passed: false)]
        XCTAssertEqual(AdvisorEngine.recommendation(for: steps), L10n.text("advisor.recommendation.httpsFailure"))
    }
}

// MARK: - Encrypted export

final class SecureExportTests: XCTestCase {
    func testAESGCMRoundTrip() throws {
        let key = Data(repeating: 0x7B, count: 32)
        let plaintext = Data("plan and measurements".utf8)
        let ciphertext = try SecureExportService.encrypt(plaintext, key: key)
        XCTAssertNotEqual(ciphertext, plaintext)
        XCTAssertEqual(try SecureExportService.decrypt(ciphertext, key: key), plaintext)
    }

    func testWrongKeyFails() throws {
        let key = Data(repeating: 0x01, count: 32)
        let wrong = Data(repeating: 0x02, count: 32)
        let ciphertext = try SecureExportService.encrypt(Data("secret".utf8), key: key)
        XCTAssertThrowsError(try SecureExportService.decrypt(ciphertext, key: wrong))
    }
}

// MARK: - Localization and widget snapshot

final class LocalizationTests: XCTestCase {
    func testSoraniCoversEveryEnglishKey() {
        XCTAssertEqual(Set(L10n.english.keys), Set(L10n.sorani.keys))
        XCTAssertFalse(L10n.sorani.values.contains(where: { $0.isEmpty }))
    }

    func testSoraniStringsAreDifferent() {
        XCTAssertNotEqual(L10n.text("advisor.recommendation.healthy", language: .english),
                          L10n.text("advisor.recommendation.healthy", language: .sorani))
    }
}

final class WidgetSnapshotTests: XCTestCase {
    func testCodableRoundTrip() throws {
        let snapshot = WidgetSnapshot(isConnected: true, interfaceName: "Cellular",
                                      isExpensive: true, radioTechnology: "5G",
                                      lastDownloadMbps: 42.5, lastUploadMbps: 8.1,
                                      lastTestDate: Date(), measuredTotalBytes: 35_000_000)
        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(WidgetSnapshot.self, from: data)
        XCTAssertEqual(decoded.isConnected, true)
        XCTAssertEqual(decoded.interfaceName, "Cellular")
        XCTAssertEqual(decoded.lastDownloadMbps, 42.5)
        XCTAssertEqual(decoded.measuredTotalBytes, 35_000_000)
    }

    func testSharedSnapshotStoreRoundTrip() {
        let snapshot = WidgetSnapshot(isConnected: true, interfaceName: "Cellular",
                                      radioTechnology: "5G", lastDownloadMbps: 12.3)
        SharedSnapshotStore.write(snapshot)
        let restored = SharedSnapshotStore.read()
        XCTAssertEqual(restored?.isConnected, true)
        XCTAssertEqual(restored?.interfaceName, "Cellular")
        SharedSnapshotStore.clear()
        XCTAssertNil(SharedSnapshotStore.read())
    }
}

final class TelecomCatalogTests: XCTestCase {
    func testZeroCostOffersAreFreeOrFreeWithConditions() {
        let offers = TelecomCatalog.zeroCostOffers
        XCTAssertFalse(offers.isEmpty)
        for offer in offers {
            XCTAssertTrue(offer.kind == .free || offer.kind == .freeWithConditions)
        }
        XCTAssertTrue(offers.contains { $0.id == "fuse-free-trial" })
        XCTAssertTrue(offers.contains { $0.id == "vodafone-uk-trial" })
    }

    func testNoPaidOfferIsSurfacedAsZeroCost() {
        for offer in TelecomCatalog.eSIMOffers where offer.kind == .paid {
            XCTFail("Paid offer surfaced in zero-cost list: \(offer.id)")
        }
    }

    func testSMSProviderIsFreePublicUk() {
        let provider = TelecomCatalog.smsProviders[0]
        XCTAssertEqual(provider.category, .publicShared)
        XCTAssertTrue(provider.zeroCost)
        XCTAssertTrue(provider.supportsPublic)
        XCTAssertFalse(provider.supportsPrivate)
        XCTAssertEqual(provider.category.rawValue, "Public / Shared")
    }

    func testUKCountryCodeIsBritish() {
        XCTAssertEqual(TelecomCatalog.ukCountryCode, "+44")
    }
}

final class NumberFormatterTests: XCTestCase {
    func testValidUKMobileNumberAccepted() {
        XCTAssertTrue(NumberFormatter.isValidUKMobileNumber("+447912345678"))
        XCTAssertTrue(NumberFormatter.isValidUKMobileNumber("00447912345678"))
        XCTAssertTrue(NumberFormatter.isValidUKMobileNumber("+447700000000"))
    }

    func testInvalidUKMobileNumberRejected() {
        XCTAssertFalse(NumberFormatter.isValidUKMobileNumber("447912345678"))
        XCTAssertFalse(NumberFormatter.isValidUKMobileNumber("+44791234567"))
        XCTAssertFalse(NumberFormatter.isValidUKMobileNumber("+4479123456789"))
        XCTAssertFalse(NumberFormatter.isValidUKMobileNumber("1234567890"))
    }

    func testFormatNormalizesUKMobileNumber() {
        XCTAssertEqual(NumberFormatter.formatUKMobileNumber("+44 79 1234 5678"), "+447912345678")
    }
}

final class VIPPatternGeneratorTests: XCTestCase {
    func testPatternTemplatesContainMemorableShapes() {
        let patterns = VIPPatternGenerator.patterns()
        XCTAssertFalse(patterns.isEmpty)
        XCTAssertTrue(patterns.contains("XXXX7777"))
        XCTAssertTrue(patterns.contains("ABCABC"))
    }
}

final class VIPResearchFilterTests: XCTestCase {
    func testFreeOnlyFilterExcludesPaidAndTemporary() {
        let candidates = [
            VIPNumberCandidate(id: UUID(), pattern: "Vodafone UK Network Trial", status: .potentialCandidate,
                               providerId: "vodafone-uk-trial", zeroCost: true, privateDedicated: true, eSIMCompatible: true,
                               smsSupport: true, otpSupport: true, sourceUrl: "https://www.vodafone.co.uk/sim-only/esim",
                               lastCheckedDate: Date(), note: "trial"),
            VIPNumberCandidate(id: UUID(), pattern: "ASMS Private UK Number", status: .paid,
                               providerId: "asms-private-uk", zeroCost: false, privateDedicated: true, eSIMCompatible: false,
                               smsSupport: true, otpSupport: true, sourceUrl: "https://asms.ai/united-kingdom",
                               lastCheckedDate: Date(), note: "private paid")
        ]
        let freeOnly = candidates.filter { candidate in
            guard candidate.status != .paid, candidate.status != .temporary, candidate.status != .sharedPublic else { return false }
            return candidate.zeroCost
        }
        XCTAssertEqual(freeOnly.count, 1)
        XCTAssertEqual(freeOnly.first?.pattern, "Vodafone UK Network Trial")
    }

    func testFreeOnlyFilterExcludesSharedPublic() {
        let candidate = VIPNumberCandidate(id: UUID(), pattern: "ASMS Free UK Numbers", status: .sharedPublic,
                                           providerId: "asms-free-uk", zeroCost: true, privateDedicated: false, eSIMCompatible: false,
                                           smsSupport: true, otpSupport: true, sourceUrl: "https://asms.ai/united-kingdom",
                                           lastCheckedDate: Date(), note: "public")
        let freeOnly = [candidate].filter { candidate in
            guard candidate.status != .paid, candidate.status != .temporary, candidate.status != .sharedPublic else { return false }
            return candidate.zeroCost
        }
        XCTAssertTrue(freeOnly.isEmpty)
    }
}

@MainActor
final class VIPResearchStoreTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suite = "vip.tests." + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    func testSaveAndRemoveCandidate() {
        let store = VIPResearchStore(defaults: makeDefaults())
        store.save(pattern: "XXXX7777", statusRaw: "Number Range Only", zeroCost: false)
        XCTAssertEqual(store.saved.count, 1)
        XCTAssertTrue(store.isSaved(pattern: "XXXX7777"))
        let id = store.saved[0].id
        store.remove(id: id)
        XCTAssertTrue(store.saved.isEmpty)
        XCTAssertFalse(store.isSaved(pattern: "XXXX7777"))
    }

    func testSaveIsIdempotent() {
        let store = VIPResearchStore(defaults: makeDefaults())
        store.save(pattern: "Vodafone UK Network Trial", statusRaw: "Potential Candidate", zeroCost: true)
        store.save(pattern: "Vodafone UK Network Trial", statusRaw: "Potential Candidate", zeroCost: true)
        XCTAssertEqual(store.saved.count, 1)
    }

    func testSearchHistoryDedupesAndBounds() {
        let store = VIPResearchStore(defaults: makeDefaults())
        store.recordSearch("  7777 ")
        store.recordSearch("7777")
        XCTAssertEqual(store.history, ["7777"])
        for index in 0..<25 { store.recordSearch("q\(index)") }
        XCTAssertEqual(store.history.count, 20)
        XCTAssertEqual(store.history.first, "q24")
    }

    func testClearHistory() {
        let store = VIPResearchStore(defaults: makeDefaults())
        store.recordSearch("abc")
        store.clearHistory()
        XCTAssertTrue(store.history.isEmpty)
    }
}

@MainActor
final class VIPResearchDataValidationTests: XCTestCase {
    func testCandidateStatusRawValuesAreDistinct() {
        let raw = Set(CandidateStatus.allCases.map { $0.rawValue })
        XCTAssertEqual(raw.count, CandidateStatus.allCases.count)
        XCTAssertTrue(CandidateStatus.allCases.contains(.potentialCandidate))
        XCTAssertTrue(CandidateStatus.allCases.contains(.numberRangeOnly))
        XCTAssertTrue(CandidateStatus.allCases.contains(.paid))
    }

    func testNumberFormatterRejectsShortAndNonMobile() {
        XCTAssertFalse(NumberFormatter.isValidUKMobileNumber("+441234567890"))
        XCTAssertFalse(NumberFormatter.isValidUKMobileNumber(""))
        XCTAssertFalse(NumberFormatter.isValidUKMobileNumber("07700900123"))
        XCTAssertTrue(NumberFormatter.isValidUKMobileNumber("+447700900123"))
    }
}

final class SourceRefreshServiceTests: XCTestCase {
    private struct MockChecker: SourceChecking {
        let result: SourceCheckResult
        func check(url: URL) async -> SourceCheckResult { result }
    }

    func testMockCheckerReturnsConfiguredResult() async {
        let expected = SourceCheckResult(url: "https://example.com", lastChecked: Date(), statusCode: 200, ok: true, message: "Source reachable")
        let checker = MockChecker(result: expected)
        let result = await checker.check(url: URL(string: "https://example.com")!)
        XCTAssertEqual(result, expected)
        XCTAssertTrue(result.ok)
        XCTAssertEqual(result.statusCode, 200)
    }
}
