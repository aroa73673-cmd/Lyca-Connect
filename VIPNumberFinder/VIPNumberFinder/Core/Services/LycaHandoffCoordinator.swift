import Foundation

struct LycaHandoffCoordinator: Sendable {
    static let schemeURL = URL(string: "lycaconnect://")!
    static let pacTextNumber = "65075"
    static let officialSwitchingURL = URL(
        string: "https://www.ofcom.org.uk/phones-and-broadband/switching-provider/switching-mobile-phone-provider"
    )!
    static let lycaPortingURL = URL(string: "https://www.lycamobile.co.uk/en/help/how-to-transfer-your-number")!

    let portingWarning = "Porting a PAC normally replaces the existing Lyca number with the new number. Continue only if you intend to replace it."

    let pacInstruction = "Text PAC to 65075 from the number you want to keep. The code is valid for 30 days."

    let steps: [LycaHandoffStep] = [
        LycaHandoffStep(
            id: 1,
            title: "Confirm the number is genuinely zero-cost",
            detail: "Only continue when the number is marked Verified Free and every evidence check is current."
        ),
        LycaHandoffStep(
            id: 2,
            title: "Open Lyca Connect",
            detail: "Use the button below to open the companion Lyca Connect app on this device."
        ),
        LycaHandoffStep(
            id: 3,
            title: "Request a PAC from the current provider",
            detail: "Text PAC to 65075 from the number you want to keep. The PAC is valid for 30 days."
        ),
        LycaHandoffStep(
            id: 4,
            title: "Enter the PAC in Lyca Connect",
            detail: "Follow Lyca Connect's porting flow and choose the switch date. This app does not submit the port for you."
        ),
        LycaHandoffStep(
            id: 5,
            title: "Understand the replacement warning",
            detail: "Porting normally replaces the existing number on the Lyca line. Back up contacts and confirm the outcome before the switch."
        ),
        LycaHandoffStep(
            id: 6,
            title: "Verify the result in the Lyca app",
            detail: "After the switch, confirm the number and service directly with Lyca Mobile. No automatic port or eSIM activation is performed here."
        )
    ]
}
