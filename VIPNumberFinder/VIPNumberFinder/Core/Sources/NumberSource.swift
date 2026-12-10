import Foundation

protocol NumberSource: Sendable {
    var id: String { get }
    var name: String { get }
    func search(query: String, limit: Int) async throws -> [NumberOffer]
}

enum SupportLinks {
    static let ofcomSwitching = URL(string: "https://www.ofcom.org.uk/phones-and-broadband/switching-provider/switching-mobile-phone-provider")!
    static let lycaPortInGuide = URL(string: "https://www.lycamobile.co.uk/en/help/how-to-transfer-your-number")!
    static let lycaPortInForm = URL(string: "https://lycamobile.co.uk/en/help/transfer-your-number/")!
    static let lycaESIM = URL(string: "https://www.lycamobile.co.uk/en/esim")!
    static let lycaESIMActivation = URL(string: "https://lycamobile.co.uk/esim/how-do-i-activate-my-esim/")!
    static let lycaConnectScheme = URL(string: "lycaconnect://")!
}
