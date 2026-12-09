import Foundation

struct AdvisorStep: Identifiable, Sendable {
    enum Kind: String, Sendable {
        case connectivity
        case internet
        case dns
        case https
        case hotspotConfiguration
        case tethering
    }

    let id: UUID
    let kind: Kind
    let title: String
    let measured: Bool
    let passed: Bool?
    let evidence: String

    init(id: UUID = UUID(), kind: Kind, title: String, measured: Bool,
         passed: Bool?, evidence: String) {
        self.id = id
        self.kind = kind
        self.title = title
        self.measured = measured
        self.passed = passed
        self.evidence = evidence
    }
}

struct AdvisorMetrics: Sendable {
    var latencyMilliseconds: Double?
    var jitterMilliseconds: Double?
    var dnsMilliseconds: Double?
    var httpsMilliseconds: Double?
    var httpsSucceeded: Bool = false
}

struct AdvisorReport: Sendable {
    let date: Date
    let steps: [AdvisorStep]
    let metrics: AdvisorMetrics
    let recommendation: String
}

enum AdvisorEngine {
    static func run(tetheringPolicy: TetheringPolicy = .unknown) async -> AdvisorReport {
        var steps: [AdvisorStep] = []
        var metrics = AdvisorMetrics()
        let connectivity = await ConnectivityProbe.current()

        steps.append(AdvisorStep(
            kind: .connectivity,
            title: "Connectivity",
            measured: true,
            passed: connectivity.connected,
            evidence: connectivity.connected
                ? "Interface: \(connectivity.interface). Metered connection: \(connectivity.isExpensive ? "yes" : "no")."
                : "No usable network path was reported by iOS."
        ))

        if connectivity.connected {
            let configuration = URLSessionConfiguration.ephemeral
            configuration.timeoutIntervalForRequest = 8
            configuration.timeoutIntervalForResource = 12
            let session = URLSession(configuration: configuration)

            let internet = await DNSCheckService().checkHTTPS(url: AppConfiguration.internetCheckURL, session: session)
            steps.append(AdvisorStep(
                kind: .internet,
                title: "Internet reachability",
                measured: true,
                passed: internet.succeeded,
                evidence: internet.succeeded
                    ? "HTTPS request succeeded (HTTP \(internet.statusCode ?? 0)) in \(internet.milliseconds.map(Formatters.milliseconds) ?? "unknown time")."
                    : "A real HTTPS request to \(AppConfiguration.internetCheckURL.host ?? "the test endpoint") failed."
            ))

            let dnsMilliseconds = await DNSResolver.resolutionMilliseconds(host: AppConfiguration.pingHostCloudflare)
            metrics.dnsMilliseconds = dnsMilliseconds
            steps.append(AdvisorStep(
                kind: .dns,
                title: "DNS resolution",
                measured: true,
                passed: dnsMilliseconds != nil,
                evidence: dnsMilliseconds.map { "Resolved \(AppConfiguration.pingHostCloudflare) in \(Formatters.milliseconds($0))." }
                    ?? "DNS resolution for \(AppConfiguration.pingHostCloudflare) failed."
            ))

            let secure = await DNSCheckService().checkHTTPS(url: AppConfiguration.httpsCheckURL, session: session)
            metrics.httpsMilliseconds = secure.milliseconds
            metrics.httpsSucceeded = secure.succeeded
            steps.append(AdvisorStep(
                kind: .https,
                title: "HTTPS secure connection",
                measured: true,
                passed: secure.succeeded,
                evidence: secure.succeeded
                    ? "TLS request completed (HTTP \(secure.statusCode ?? 0)) in \(secure.milliseconds.map(Formatters.milliseconds) ?? "unknown time")."
                    : "The secure HTTPS request did not complete. iOS system trust and the network path were checked."
            ))

            if internet.succeeded {
                let samples = await PingService().measure(host: AppConfiguration.pingHostCloudflare, samples: 2)
                metrics.latencyMilliseconds = PingService.averageMilliseconds(samples)
                metrics.jitterMilliseconds = PingService.jitterMilliseconds(samples)
            }
        } else {
            steps.append(AdvisorStep(
                kind: .internet,
                title: "Internet reachability",
                measured: true,
                passed: false,
                evidence: "Not run because iOS reported no network path."
            ))
            steps.append(AdvisorStep(
                kind: .dns,
                title: "DNS resolution",
                measured: true,
                passed: false,
                evidence: "Not run because iOS reported no network path."
            ))
            steps.append(AdvisorStep(
                kind: .https,
                title: "HTTPS secure connection",
                measured: true,
                passed: false,
                evidence: "Not run because iOS reported no network path."
            ))
        }

        steps.append(AdvisorStep(
            kind: .hotspotConfiguration,
            title: "Personal Hotspot configuration",
            measured: false,
            passed: nil,
            evidence: "iOS does not expose hotspot state to third-party apps. Check Settings > Personal Hotspot and confirm Allow Others to Join is on."
        ))

        steps.append(AdvisorStep(
            kind: .tethering,
            title: "Carrier tethering compatibility",
            measured: false,
            passed: nil,
            evidence: tetheringPolicy.explanation
        ))

        return AdvisorReport(
            date: Date(),
            steps: steps,
            metrics: metrics,
            recommendation: recommendation(for: steps)
        )
    }

    static func recommendation(for steps: [AdvisorStep]) -> String {
        func step(_ kind: AdvisorStep.Kind) -> AdvisorStep? {
            steps.first { $0.kind == kind }
        }

        guard let connectivity = step(.connectivity), connectivity.passed == true else {
            return L10n.text("advisor.recommendation.offline")
        }
        guard let internet = step(.internet), internet.passed == true else {
            return L10n.text("advisor.recommendation.connectedNoInternet")
        }
        guard let dns = step(.dns), dns.passed == true else {
            return L10n.text("advisor.recommendation.dnsFailure")
        }
        guard let https = step(.https), https.passed == true else {
            return L10n.text("advisor.recommendation.httpsFailure")
        }
        return L10n.text("advisor.recommendation.healthy")
    }
}
