import Foundation
import UIKit

@MainActor
final class HotspotViewModel: ObservableObject {
    /// Opens the iOS Settings app using the only public API available.
    /// This does NOT open the Personal Hotspot page directly — iOS does not
    /// allow apps to deep-link there. The user then taps Personal Hotspot.
    func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
