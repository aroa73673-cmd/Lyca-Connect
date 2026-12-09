import SwiftUI

/// Clean system typography. Supports Dynamic Type throughout.
enum LCTypography {
    static func largeTitle() -> Font { .largeTitle.bold() }
    static func title() -> Font { .title2.bold() }
    static func headline() -> Font { .headline }
    static func body() -> Font { .body }
    static func caption() -> Font { .caption }
    static func footnote() -> Font { .footnote }
    static func statValue() -> Font { .system(size: 28, weight: .bold, design: .rounded) }
    static func statLabel() -> Font { .caption }
}
