import AppKit
import CoreGraphics

/// Consolidated window positioning calculations extracted from NotchWindowController.
/// Centralizes frame math, Y-position, width selection, and frame-delta checks.
@MainActor
internal enum WindowPositioning {
    /// Horizontal gap between the screen edge and the window in the top-left and top-right positions.
    static let cornerMargin: CGFloat = 8

    /// Whether the window uses the inside-notch style and widths.
    /// Corners on a notched display always use it; at the center, "Below notch" turns it off.
    static func usesInsideNotchStyle(screen: NSScreen?, showBelowNotch: Bool, position: WindowPosition) -> Bool {
        guard screen?.hasNotch == true else { return false }
        return position != .center || !showBelowNotch
    }

    /// Calculate Y position for notch-first UI.
    static func calculateYPosition(
        for screen: NSScreen?,
        height: CGFloat,
        alwaysOnTop: Bool,
        showBelowNotch: Bool = false,
        position: WindowPosition = .center
    ) -> CGFloat {
        guard let screen else { return 0 }

        // Corners sit below the menu bar so they never cover app menus or status items.
        if position != .center {
            return screen.visibleFrame.maxY - height
        }

        if screen.hasNotch {
            if showBelowNotch {
                return screen.visibleFrame.maxY - height
            } else {
                let notchHeight = screen.safeAreaInsets.top
                if height < notchHeight {
                    return screen.frame.maxY - notchHeight
                }
                return screen.frame.maxY - height
            }
        }

        if alwaysOnTop {
            return screen.visibleFrame.maxY - height
        }
        return screen.frame.maxY - height
    }

    /// Determine collapsed and expanded widths for the given screen.
    static func widths(
        for screen: NSScreen?,
        showBelowNotch: Bool,
        position: WindowPosition = .center
    ) -> (collapsed: CGFloat, expanded: CGFloat) {
        if usesInsideNotchStyle(screen: screen, showBelowNotch: showBelowNotch, position: position) {
            return (
                collapsed: NotchLayout.insideNotchCollapsedWidth,
                expanded: NotchLayout.insideNotchExpandedWidth
            )
        }
        return (collapsed: NotchLayout.collapsedWidth, expanded: NotchLayout.expandedWidth)
    }

    /// Compute initial widths based on the preset settings.
    static func initialWidths(for settings: PresetSettingsStore) -> (collapsed: CGFloat, expanded: CGFloat) {
        let initialScreen = NSScreen.screen(
            for: settings.displayTarget,
            preferredDisplayID: settings.preferredDisplayID(for: settings.displayTarget)
        )
        return widths(
            for: initialScreen,
            showBelowNotch: settings.showBelowNotch,
            position: settings.windowPosition
        )
    }

    /// Build the full window frame for a given state.
    static func calculateFrame(
        screen: NSScreen?,
        width: CGFloat,
        height: CGFloat,
        alwaysOnTop: Bool,
        showBelowNotch: Bool,
        position: WindowPosition = .center
    ) -> NSRect {
        let xPosition: CGFloat = switch position {
        case .center:
            (screen?.frame ?? .zero).midX - (width / 2)
        case .topLeft:
            (screen?.visibleFrame ?? .zero).minX + cornerMargin
        case .topRight:
            (screen?.visibleFrame ?? .zero).maxX - width - cornerMargin
        }
        let yPosition = calculateYPosition(
            for: screen,
            height: height,
            alwaysOnTop: alwaysOnTop,
            showBelowNotch: showBelowNotch,
            position: position
        )
        return NSRect(x: xPosition, y: yPosition, width: width, height: height)
    }

    /// Check whether a frame update should actually be applied (avoids redundant work).
    static func shouldApplyFrameUpdate(
        current: NSRect,
        target: NSRect,
        forceReposition: Bool
    ) -> Bool {
        if forceReposition {
            return true
        }

        return abs(current.minX - target.minX) > 0.5
            || abs(current.minY - target.minY) > 0.5
            || abs(current.width - target.width) > 0.5
            || abs(current.height - target.height) > 0.5
    }
}
