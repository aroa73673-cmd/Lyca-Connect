import Foundation

struct GuideSection: Identifiable, Sendable {
    let id = UUID()
    let title: String
    let steps: [String]
    let footnote: String?

    init(title: String, steps: [String], footnote: String? = nil) {
        self.title = title
        self.steps = steps
        self.footnote = footnote
    }
}

struct ExplanationItem: Identifiable, Sendable {
    let id = UUID()
    let title: String
    let body: String

    init(title: String, body: String) {
        self.title = title
        self.body = body
    }
}

enum ContentLibrary {
    static let hotspotActivationSteps: [String] = [
        "Open the iPhone Settings app.",
        "Tap Personal Hotspot.",
        "Turn on Allow Others to Join.",
        "Note the Wi-Fi password shown on that screen.",
        "Keep this screen open while another device connects for the first time."
    ]

    static let hotspotSecurity: [ExplanationItem] = [
        ExplanationItem(title: "Use a strong Wi-Fi password",
                        body: "Change the hotspot password in Settings to something long and unique. Anyone with the password can use your mobile data."),
        ExplanationItem(title: "Turn it off when finished",
                        body: "Personal Hotspot stays available only while it is switched on in Settings. Turn it off when you no longer need it."),
        ExplanationItem(title: "Watch your data allowance",
                        body: "Devices connected to your hotspot use your mobile data. Lyca Connect cannot see their traffic, so check your plan terms and usage in the Lyca app or website."),
        ExplanationItem(title: "Prefer USB for a Mac",
                        body: "A USB cable avoids broadcasting a Wi-Fi network and can be more stable for a Mac. Bluetooth is slower and best for occasional low-bandwidth use.")
    ]

    static let hotspotTroubleshooting: [String] = [
        "Confirm Allow Others to Join is on in Settings > Personal Hotspot.",
        "Keep the iPhone unlocked and nearby while the other device connects.",
        "Turn Personal Hotspot off and back on if the iPhone does not appear.",
        "For Wi-Fi problems, try connecting with Bluetooth or a USB cable instead.",
        "Restart the iPhone if no sharing method works.",
        "Check with Lyca that tethering is included in your plan; iOS cannot show this."
    ]

    static let hotspotManualChecks: [String] = [
        "Settings > Personal Hotspot is switched on.",
        "The device is within a few metres and unlocked.",
        "The other device has Wi-Fi or Bluetooth turned on.",
        "The carrier plan allows tethering (check with Lyca)."
    ]

    static let wifiGuide = GuideSection(
        title: "Wi-Fi sharing",
        steps: [
            "On the iPhone, turn on Personal Hotspot and allow others to join.",
            "On the other device, open Wi-Fi settings.",
            "Choose the iPhone's name from the network list.",
            "Enter the hotspot password shown on the iPhone."
        ],
        footnote: "Wi-Fi is the fastest sharing method for a Mac or iPad, but it uses more battery."
    )

    static let bluetoothGuide = GuideSection(
        title: "Bluetooth sharing",
        steps: [
            "Turn on Personal Hotspot on the iPhone.",
            "Pair the Mac or iPad with the iPhone over Bluetooth.",
            "On the Mac, choose the iPhone from the Bluetooth menu and connect to its network."
        ],
        footnote: "Bluetooth sharing is slower than Wi-Fi and is best for low-bandwidth tasks."
    )

    static let usbGuide = GuideSection(
        title: "USB tethering for a Mac",
        steps: [
            "Connect the iPhone to the Mac with a USB cable.",
            "On the iPhone, tap Trust when asked to trust the computer.",
            "Turn on Personal Hotspot on the iPhone.",
            "On the Mac, open Network settings and select the iPhone USB service."
        ],
        footnote: "USB charges the iPhone while sharing and is often the most stable option."
    )

    static let macGuide = GuideSection(
        title: "Connect a Mac",
        steps: [
            "On the Mac, click the Wi-Fi menu in the menu bar.",
            "Choose the iPhone's name from the list of networks.",
            "Enter the Personal Hotspot password from the iPhone.",
            "If it does not appear, enable Bluetooth on both devices and pair them, or use a USB cable."
        ],
        footnote: "macOS requires the iPhone to be signed in with the same Apple Account for Instant Hotspot, or the password for manual joining."
    )

    static let ipadGuide = GuideSection(
        title: "Connect an iPad",
        steps: [
            "On the iPad, open Settings > Wi-Fi.",
            "Choose the iPhone's name from the network list.",
            "Enter the Personal Hotspot password.",
            "For Instant Hotspot, use the same Apple Account on both devices and enable Bluetooth."
        ],
        footnote: nil
    )

    static let iphoneGuide = GuideSection(
        title: "Connect another iPhone",
        steps: [
            "Turn on Personal Hotspot on the sharing iPhone.",
            "On the other iPhone, open Settings > Wi-Fi.",
            "Choose the sharing iPhone's name and enter the password.",
            "If Family Sharing is configured, the hotspot can be joined without typing the password."
        ],
        footnote: nil
    )

    static let multiDeviceTroubleshooting: [String] = [
        "Both devices need Wi-Fi or Bluetooth enabled.",
        "Keep the sharing iPhone unlocked and nearby during connection.",
        "If the hotspot does not appear, restart Personal Hotspot on the iPhone.",
        "USB tethering requires a data-capable cable and a trusted computer.",
        "Lyca Connect cannot see traffic from connected devices; iOS does not expose it."
    ]

    static let carrierPolicy: [ExplanationItem] = [
        ExplanationItem(title: "Unlimited data does not always mean unlimited hotspot",
                        body: "A mobile plan can describe its phone data as unlimited while tethering has a separate allowance, speed limit or exclusion. Lyca Connect cannot read your contract, so confirm the hotspot terms with Lyca."),
        ExplanationItem(title: "Where to check",
                        body: "Use your Lyca account, the official Lyca website or Lyca support to confirm whether tethering is included. Save the answer in Plan Assistant so the app can show it to you later."),
        ExplanationItem(title: "What this app can measure",
                        body: "Lyca Connect can measure the connection quality of this iPhone and guide you through the iOS hotspot settings. It cannot see connected devices or bill you for their traffic.")
    ]

    static let securityExplanations: [ExplanationItem] = [
        ExplanationItem(title: "No firewall, VPN or malware scanner",
                        body: "This app does not contain a firewall, a VPN or a malware scanner, and it does not claim to. Building or claiming those features without a real implementation would be misleading."),
        ExplanationItem(title: "HTTPS checks",
                        body: "HTTPS checks make a real TLS request and let iOS validate the certificate chain. A success means the system-trusted request completed; it is not a security audit of every app on the phone."),
        ExplanationItem(title: "Keychain",
                        body: "Your optional phone number and the encrypted-export key are stored in the iOS Keychain with device-only protection. They are never written to UserDefaults and never sent anywhere."),
        ExplanationItem(title: "Encrypted export",
                        body: "Secure export encrypts your local app data with AES-GCM using a key held in the Keychain on this device. Keep the exported file private; it can only be decrypted with this device's key.")
    ]

    static let planPolicyNotes: [String] = [
        "Lyca Connect never logs into Lyca and never reads a bill, contract or allowance from the carrier.",
        "Plan details in this app are entered by you and stored only on this device.",
        "Renewal reminders are local notifications, not messages from Lyca.",
        "Unlimited phone data may still have hotspot limits. Confirm the terms with Lyca."
    ]
}
