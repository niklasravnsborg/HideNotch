import AppKit

/// How other apps' windows sit on a covered screen.
struct ScreenWindows: Equatable {
    /// macOS Tahoe paints the wallpaper over the black bar once enough windows reach the menu bar.
    var isCrowded = false
    /// A full-screen window, such as a browser's video, covers the menu bar and the corners.
    var isFullScreen = false
}

enum MenuBarCrowding {
    static let windowLimit = 10
    /// Windows whose top edge lies this close to the top of the screen count.
    static let reach: CGFloat = 60

    /// Frames use window server coordinates: origin at the top left of the main screen, y pointing down.
    static func isCrowded(windows: [CGRect], screens: [CGRect]) -> Bool {
        screens.contains { screen in
            let band = CGRect(x: screen.minX, y: screen.minY, width: screen.width, height: reach)
            return windows.count { band.contains(CGPoint(x: $0.midX, y: $0.minY)) }
                >= windowLimit
        }
    }

    /// Full-screen windows cover the whole screen, menu bar included. Zoomed windows stop below it.
    static func isFullScreen(windows: [CGRect], screen: CGRect) -> Bool {
        windows.contains { $0.contains(screen) }
    }

    @MainActor static func isCrowded(screens: [CGRect]) -> Bool {
        check(screens).contains { $0.isCrowded }
    }

    /// Checks each of the given screens, in AppKit coordinates, against one read of the windows on screen.
    @MainActor static func check(_ screens: [CGRect]) -> [ScreenWindows] {
        guard !screens.isEmpty else { return [] }
        guard let mainHeight = NSScreen.screens.first?.frame.height,
              let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                    kCGNullWindowID) as? [[String: Any]] else {
            return screens.map { _ in ScreenWindows() }
        }
        let windows = info.compactMap { window -> (frame: CGRect, owner: pid_t)? in
            guard window[kCGWindowLayer as String] as? Int == 0,
                  let bounds = window[kCGWindowBounds as String] as? NSDictionary,
                  let frame = CGRect(dictionaryRepresentation: bounds),
                  let owner = window[kCGWindowOwnerPID as String] as? pid_t else { return nil }
            return (frame, owner)
        }
        // Helpers like OpenMausBot's cua-driver lay invisible windows over the whole screen.
        // A full-screen video always belongs to an app with a Dock icon.
        let appWindows = windows.filter {
            NSRunningApplication(processIdentifier: $0.owner)?.activationPolicy == .regular
        }
        return screens.map {
            let flipped = CGRect(x: $0.minX, y: mainHeight - $0.maxY, width: $0.width, height: $0.height)
            return ScreenWindows(isCrowded: isCrowded(windows: windows.map(\.frame), screens: [flipped]),
                                 isFullScreen: isFullScreen(windows: appWindows.map(\.frame), screen: flipped))
        }
    }
}
