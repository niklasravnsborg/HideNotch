import Foundation

/// User-facing strings, localized via Resources/<lang>.lproj/Localizable.strings.
public enum L10n {
    static let supportedLanguages = ["en", "ja", "ko", "fr", "de", "es", "it", "pt", "th", "vi", "id"]
    static let keys = [
        "menu.hideNotch", "menu.roundedScreenCorners", "menu.displaysWithoutNotch", "menu.launchAtLogin", "menu.launchAtLogin.failed",
        "menu.launchAtLogin.needsApproval", "menu.showMenuBarIcon", "menu.quit", "panel.description",
        "panel.update", "hint.hideNotch", "menu.checkForUpdates", "panel.animatedWallpaper", "panel.stillWallpaper", "panel.useStill", "panel.convertAnimated", "panel.convertedWallpaper", "warning.dontShowAgain", "menu.visitWebsite",
        "alert.systemBackground.title", "alert.systemBackground.message",
        "alert.hiddenIcon.title", "alert.hiddenIcon.message", "alert.hiddenIcon.confirm", "alert.hiddenIcon.cancel",
        "alert.disallowedIcon.title", "alert.disallowedIcon.message", "alert.disallowedIcon.openSettings",
    ]

    static var hideNotch: String { tr("menu.hideNotch") }
    static var roundedScreenCorners: String { tr("menu.roundedScreenCorners") }
    static var displaysWithoutNotch: String { tr("menu.displaysWithoutNotch") }
    static var launchAtLogin: String { tr("menu.launchAtLogin") }
    static var launchAtLoginFailed: String { tr("menu.launchAtLogin.failed") }
    static var launchAtLoginNeedsApproval: String { tr("menu.launchAtLogin.needsApproval") }
    static var quit: String { tr("menu.quit") }
    static var showMenuBarIcon: String { tr("menu.showMenuBarIcon") }
    static var description: String { tr("panel.description") }
    static var update: String { tr("panel.update") }
    static var animatedWallpaper: String { tr("panel.animatedWallpaper") }
    static var stillWallpaper: String { tr("panel.stillWallpaper") }
    static var useStill: String { tr("panel.useStill") }
    static var convertAnimated: String { tr("panel.convertAnimated") }
    static var convertedWallpaper: String { tr("panel.convertedWallpaper") }
    static var dontShowAgain: String { tr("warning.dontShowAgain") }
    static var hint: String { tr("hint.hideNotch") }
    static var checkForUpdates: String { tr("menu.checkForUpdates") }
    static var visitWebsite: String { tr("menu.visitWebsite") }
    static var systemBackgroundAlertTitle: String { tr("alert.systemBackground.title") }
    static var systemBackgroundAlertMessage: String { tr("alert.systemBackground.message") }
    static var hiddenIconAlertTitle: String { tr("alert.hiddenIcon.title") }
    static var hiddenIconAlertMessage: String { tr("alert.hiddenIcon.message") }
    static var hiddenIconAlertConfirm: String { tr("alert.hiddenIcon.confirm") }
    static var hiddenIconAlertCancel: String { tr("alert.hiddenIcon.cancel") }

    static var disallowedIconAlertTitle: String { tr("alert.disallowedIcon.title") }
    static var disallowedIconAlertMessage: String { tr("alert.disallowedIcon.message") }
    static var disallowedIconAlertOpenSettings: String { tr("alert.disallowedIcon.openSettings") }

    /// SwiftPM's Bundle.module only looks next to the .app and in the build directory,
    /// so the packaged app has to find the resource bundle in Contents/Resources itself.
    static let resources = Bundle.main.url(forResource: "HideNotch_HideNotchCore", withExtension: "bundle")
        .flatMap(Bundle.init(url:)) ?? .module

    static func tr(_ key: String, bundle: Bundle = resources) -> String {
        bundle.localizedString(forKey: key, value: nil, table: nil)
    }
}
