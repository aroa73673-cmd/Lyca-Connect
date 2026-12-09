import SwiftUI
import WidgetKit

@main
struct LycaWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ConnectivityWidget()
        SpeedWidget()
    }
}
