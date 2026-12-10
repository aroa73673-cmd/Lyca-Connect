import Foundation

struct OnePMobileSource: NumberSource {
    let id = "1pmobile"
    let name = "1pMobile Gold Numbers"
    let searchURL = URL(string: "https://www.1pmobile.com/gold-numbers")!
    let http: HTTPClient

    init(http: HTTPClient = HTTPClient(session: HTTPClient.makeSession())) {
        self.http = http
    }

    func search(query: String, limit: Int) async throws -> [NumberOffer] {
        let digits = NumberTools.digits(query)
        guard digits.count >= 3 else { return [] }
        let (data, _) = try await http.postForm(searchURL, fields: ["search": digits])
        let html = String(decoding: data, as: UTF8.self)
        return OnePMobileParser.parse(html: html, limit: limit)
    }
}

enum OnePMobileParser {
    static func parse(html: String, limit: Int = 150) -> [NumberOffer] {
        let pattern = #"<h2>(.*?)</h2>|<li><a href="basket\?gn=(\d+)"[^>]*>(.*?)</a></li>"#
        guard let regex = try? NSRegularExpression(pattern: pattern,
                                                   options: [.caseInsensitive, .dotMatchesLineSeparators]) else {
            return []
        }
        let ns = html as NSString
        let matches = regex.matches(in: html, range: NSRange(location: 0, length: ns.length))
        var currentPrice: Double?
        var offers: [NumberOffer] = []
        var seen = Set<String>()
        let now = Date()

        for match in matches {
            if match.range(at: 1).location != NSNotFound {
                let heading = ns.substring(with: match.range(at: 1))
                let lowered = heading.lowercased()
                currentPrice = lowered.contains("gold") ? price(in: heading) : nil
                continue
            }
            guard match.range(at: 2).location != NSNotFound,
                  match.range(at: 3).location != NSNotFound else { continue }
            let gn = ns.substring(with: match.range(at: 2))
            let inner = ns.substring(with: match.range(at: 3))
            let raw = inner.replacingOccurrences(of: "<br>", with: "")
                .replacingOccurrences(of: "<br/>", with: "")
                .replacingOccurrences(of: "<br />", with: "")
            guard let number = NumberTools.normalizeUKMobile(raw), !seen.contains(number) else { continue }
            seen.insert(number)
            guard let url = URL(string: "https://www.1pmobile.com/basket?gn=" + gn) else { continue }
            let priceValue = currentPrice
            let display = NumberTools.displayUKMobile(number)
            offers.append(NumberOffer(
                id: "1pmobile|" + number,
                sourceId: "1pmobile",
                sourceName: "1pMobile Gold Numbers",
                kind: .individualNumber,
                number: number,
                title: "1pMobile Gold number \(display)",
                network: "1pMobile",
                price: priceValue,
                priceDisplay: priceValue.map { "£" + String(Int($0)) } ?? "Price shown at checkout",
                isAvailable: true,
                eSIMStatus: .checkWithProvider,
                voiceAndSMS: true,
                portabilityNote: "UK mobile number: portable via PAC under Ofcom rules. Confirm current number-keeping terms with 1pMobile.",
                listingURL: url,
                fetchedAt: now,
                patternTags: NumberTools.patternHighlights(number),
                sourceNote: "Live from 1pMobile's official Gold Numbers search. Availability is confirmed at checkout."
            ))
            if offers.count >= limit { break }
        }
        return offers
    }

    static func price(in heading: String) -> Double? {
        let patterns = [#"&pound;\s*([\d,]+(?:\.\d+)?)"#, #"£\s*([\d,]+(?:\.\d+)?)"#]
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
               let match = regex.firstMatch(in: heading, range: NSRange(heading.startIndex..., in: heading)),
               let range = Range(match.range(at: 1), in: heading) {
                return Double(heading[range].replacingOccurrences(of: ",", with: ""))
            }
        }
        return nil
    }
}
