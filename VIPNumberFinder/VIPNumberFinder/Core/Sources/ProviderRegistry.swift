import Foundation

enum ProviderRegistry {
    static let verifiedOn = "10 Dec 2026"

    static let records: [ProviderRecord] = [
        ProviderRecord(
            id: "numbersmarket",
            name: "NumbersMarket",
            tagline: "UK VIP number marketplace with live public inventory",
            liveInApp: true,
            website: URL(string: "https://numbersmarket.co.uk/")!,
            inventoryURL: URL(string: "https://numbersmarket.co.uk/collections/vip-numbers")!,
            networkNote: "Each listing can show its host UK network (Vodafone, EE, O2, Three and others).",
            esimNote: "Provider advertises eSIM support. Confirm eSIM availability for the exact number at checkout.",
            portingNote: "Provider advertises that numbers can be kept and ported to another UK network using a PAC/STAC.",
            evidenceNote: "Live public storefront search was exercised by the app's source client during development.",
            verifiedOn: verifiedOn
        ),
        ProviderRecord(
            id: "goldnumbers4you",
            name: "GoldNumbers4You",
            tagline: "Gold and VIP UK mobile numbers sold on physical SIMs",
            liveInApp: true,
            website: URL(string: "https://goldnumbers4you.co.uk/")!,
            inventoryURL: URL(string: "https://goldnumbers4you.co.uk/collections/gold-vip-mobile-numbers")!,
            networkNote: "Listings state the network (EE, Vodafone, O2, SMARTY, Lebara and others).",
            esimNote: "Listings describe physical SIM cards. Contact the provider before purchase if you need eSIM.",
            portingNote: "Provider asks buyers to check PAC availability through its chat before ordering. Not guaranteed by this app.",
            evidenceNote: "Live public storefront search was exercised by the app's source client during development.",
            verifiedOn: verifiedOn
        ),
        ProviderRecord(
            id: "1pmobile",
            name: "1pMobile",
            tagline: "Official Gold Numbers search with direct checkout",
            liveInApp: true,
            website: URL(string: "https://www.1pmobile.com/gold-numbers")!,
            inventoryURL: URL(string: "https://www.1pmobile.com/gold-numbers")!,
            networkNote: "1pMobile is a UK mobile network; the number is issued on 1pMobile.",
            esimNote: "1pMobile offers eSIM. Confirm that a selected Gold number can be supplied as eSIM at checkout.",
            portingNote: "UK numbers are portable via PAC under Ofcom rules. Check 1pMobile's terms before buying.",
            evidenceNote: "Live official search form (POST) is used by the app's source client; links open 1pMobile's basket page.",
            verifiedOn: verifiedOn
        ),
        ProviderRecord(
            id: "lyca",
            name: "Lyca Mobile (ported-number destination)",
            tagline: "Network used by the companion Lyca Connect app",
            liveInApp: false,
            website: URL(string: "https://www.lycamobile.co.uk/")!,
            inventoryURL: nil,
            networkNote: "Selling numbers is not verified for Lyca. This app only links to Lyca's official port-in and eSIM guidance.",
            esimNote: "Lyca publishes its own eSIM activation flow; this app links to it and does not automate activation.",
            portingNote: "Use a PAC from your current provider and submit it through Lyca's official transfer page.",
            evidenceNote: "Links point to Lyca's official help pages. Automated checks may be blocked by bot protection; open in Safari.",
            verifiedOn: verifiedOn
        )
    ]

    static func record(for id: String) -> ProviderRecord? {
        records.first { $0.id == id }
    }
}

enum SourceCatalog {
    static func liveSources() -> [any NumberSource] {
        let session = HTTPClient.makeSession()
        let http = HTTPClient(session: session)
        return [
            ShopifySource(
                id: "numbersmarket",
                name: "NumbersMarket",
                baseURL: URL(string: "https://numbersmarket.co.uk")!,
                eSIMStatus: .advertisedByProvider,
                portabilityNote: "Provider advertises PAC/STAC portability. Confirm with the provider before purchase.",
                sourceNote: "Listed by NumbersMarket; price and availability confirmed on the provider's checkout page.",
                http: http
            ),
            ShopifySource(
                id: "goldnumbers4you",
                name: "GoldNumbers4You",
                baseURL: URL(string: "https://goldnumbers4you.co.uk")!,
                eSIMStatus: .physicalSIMReported,
                portabilityNote: "Provider asks buyers to confirm PAC availability via chat. Not guaranteed by this app.",
                sourceNote: "Product-level listing from GoldNumbers4You. Exact number and availability are confirmed with the provider.",
                http: http
            ),
            OnePMobileSource(http: http)
        ]
    }
}
