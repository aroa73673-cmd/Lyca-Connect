import CoreTelephony
import Foundation

/// Carrier info from CoreTelephony only. iOS does not expose signal strength
/// (dBm or a bars value), SIM authentication state, or account details to
/// third-party apps — this provider never claims otherwise.
struct CarrierInfo: Sendable {
    let carrierName: String?
    let radioAccessTechnology: String?
    let isoCountryCode: String?
    let allowsVOIP: Bool
}

struct CarrierInfoProvider: Sendable {
    func current() -> CarrierInfo {
        // Created per call: CTTelephonyNetworkInfo is not Sendable, so it
        // must not be held as a stored property of a Sendable type.
        let networkInfo = CTTelephonyNetworkInfo()
        let carrier = networkInfo.serviceSubscriberCellularProviders?.values.first
        let radio = networkInfo.serviceCurrentRadioAccessTechnology?.values.first
        return CarrierInfo(
            carrierName: carrier?.carrierName,
            radioAccessTechnology: Self.friendlyRadioName(radio),
            isoCountryCode: carrier?.isoCountryCode,
            allowsVOIP: carrier?.allowsVOIP ?? false
        )
    }

    /// Friendly names for CoreTelephony radio technology constants.
    static func friendlyRadioName(_ raw: String?) -> String? {
        guard let raw else { return nil }
        switch raw {
        case CTRadioAccessTechnologyLTE: return "4G LTE"
        case CTRadioAccessTechnologyNR, CTRadioAccessTechnologyNRNSA: return "5G"
        case CTRadioAccessTechnologyWCDMA: return "3G (WCDMA)"
        case CTRadioAccessTechnologyHSDPA, CTRadioAccessTechnologyHSUPA: return "3G (HSPA)"
        case CTRadioAccessTechnologyEdge: return "2G (EDGE)"
        case CTRadioAccessTechnologyGPRS: return "2G (GPRS)"
        default: return raw
        }
    }
}
