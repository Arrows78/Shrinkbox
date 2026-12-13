import SwiftUI

/// Design tokens ("Design" is short for design system): the radii, type sizes, spacings and secondary colours the
/// views share, so a view asks for a role instead of a number. Adapted for Shrinkbox; nothing is shared with other apps.
/// Every value equals the literal it replaced, so the tokens change no pixel.
enum Design {
    // MARK: Radii

    /// Radius scale: chip < control < tile < card < panel < shell. A view picks a role, never a number.
    enum Radius {
        /// Small icon tiles, chips.
        static let chip: CGFloat = 6
        /// Icon tiles of the Settings sidebar, selected rows.
        static let control: CGFloat = 7
        /// Previews, grouped cards of the Settings window.
        static let tile: CGFloat = 10
        /// Inset panels, the crop window.
        static let card: CGFloat = 12
        /// The drop zone and other floating panels.
        static let panel: CGFloat = 16
        /// The large floating shells, like the preset zones.
        static let shell: CGFloat = 26
    }

    // MARK: Type scale

    /// Secondary lines and controls.
    static let label = Font.system(size: 11)
    static let labelStrong = Font.system(size: 11, weight: .semibold)
    static let labelRounded = Font.system(size: 11, design: .rounded)
    /// Running text.
    static let body = Font.system(size: 12)
    static let bodyStrong = Font.system(size: 12, weight: .semibold)
    /// Row titles.
    static let title = Font.system(size: 13)
    static let titleStrong = Font.system(size: 13, weight: .semibold)
    /// Fine print: badges.
    static let microStrong = Font.system(size: 9, weight: .bold)

    // MARK: Secondary colours

    /// Text and fills that follow the system appearance (light or dark), used in the Settings window.
    enum Adaptive {
        static let muted = Color.primary.opacity(0.6)
        static let faint = Color.primary.opacity(0.45)
        /// A resting fill: a field, a chip.
        static let fill = Color.primary.opacity(0.08)
        static let hairline = Color.primary.opacity(0.07)
        /// The selected row of a list.
        static let selected = Color.primary.opacity(0.1)
    }
}

extension Design {
    /// Spacing on a 4 pt grid, with a 2 pt step for hairlines. `tight` (6) and `snug` (10) are the two off-grid steps the
    /// existing layouts already use; they stay so that moving to tokens leaves every view where it was.
    enum Space {
        static let hairline: CGFloat = 2
        static let xs: CGFloat = 4
        static let tight: CGFloat = 6
        static let s: CGFloat = 8
        static let snug: CGFloat = 10
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 20
    }
}
