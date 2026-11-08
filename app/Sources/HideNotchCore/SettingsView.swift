import AppKit
import SwiftUI

/// The status item's popover: the main toggle, then the options.
struct SettingsView: View {
    let controller: StatusItemController

    var body: some View {
        VStack(spacing: 12) {
            header
            hero
            options
            // Only while the bar is gone: macOS shows an animated wallpaper over it.
            if controller.isOverlayEnabled && !controller.isWallpaperPaintable && controller.isMenuBarCrowded {
                if controller.keepsAerial {
                    note(L10n.convertAnimated)
                    Button(L10n.useStill, action: controller.useStillWallpaper)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                } else {
                    note(L10n.animatedWallpaper)
                }
            }
            if controller.isOverlayEnabled && controller.isShowingStill {
                note(L10n.stillWallpaper, systemImage: "info.circle")
            } else if controller.isOverlayEnabled && controller.isShowingConvertedStill {
                note(L10n.convertedWallpaper, systemImage: "info.circle")
            }
        }
        .padding(16)
        .frame(width: 320)
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(verbatim: "HideNotch")
                .font(.title2.weight(.semibold))
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                Text(verbatim: "v\(version)")
                    .font(.callout)
                    .foregroundStyle(.tertiary)
            }
            if controller.updates.isUpdateReady {
                Button(L10n.update, action: controller.updates.installUpdate)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }
            Spacer()
            Menu {
                Toggle(controller.launchAtLoginTitle,
                       isOn: binding(controller.isLaunchAtLoginEnabled, controller.toggleLoginItem))
                Toggle(L10n.showMenuBarIcon, isOn: binding(controller.isMenuBarIconShown, controller.toggleMenuBarIcon))
                Divider()
                Button(L10n.checkForUpdates, action: controller.checkForUpdates)
                Button(L10n.visitWebsite, action: controller.visitWebsite)
                Divider()
                Button(L10n.quit, action: controller.quit)
                    .keyboardShortcut("q")
            } label: {
                Image(systemName: "ellipsis")
                    .font(.title3)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .foregroundStyle(.secondary)
            .fixedSize()
        }
    }

    private var hero: some View {
        VStack(spacing: 12) {
            Toggle(L10n.hideNotch, isOn: binding(controller.isOverlayEnabled, controller.toggleOverlay))
                .toggleStyle(.switch)
                .labelsHidden()
            Text(L10n.description)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .card()
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(L10n.roundedScreenCorners,
                   isOn: binding(controller.isRoundedCornersEnabled, controller.toggleRoundedCorners))
            Toggle(L10n.displaysWithoutNotch,
                   isOn: binding(controller.isScreensWithoutNotchEnabled, controller.toggleScreensWithoutNotch))
        }
        .toggleStyle(.checkbox)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .card()
    }

    private func note(_ text: String, systemImage: String = "exclamationmark.triangle") -> some View {
        Label(text, systemImage: systemImage)
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
    }

    /// The controller owns the state; a toggle only asks it to flip.
    private func binding(_ value: Bool, _ toggle: @escaping () -> Void) -> Binding<Bool> {
        Binding(get: { value }, set: { _ in toggle() })
    }
}

/// Shown on its own the first time an animated wallpaper replaces the black bar.
struct WarningView: View {
    let controller: StatusItemController
    let dismiss: () -> Void
    let dismissForever: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // One action when HideNotch can fix it; clicking elsewhere dismisses the warning.
            Label(controller.keepsAerial ? L10n.convertAnimated : L10n.animatedWallpaper,
                  systemImage: "exclamationmark.triangle")
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                if controller.keepsAerial {
                    Button(L10n.useStill, action: controller.useStillWallpaper)
                        .keyboardShortcut(.defaultAction)
                } else {
                    Button(L10n.dontShowAgain, action: dismissForever)
                    Button(L10n.hiddenIconAlertConfirm, action: dismiss)
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .padding(14)
        .frame(width: 300)
    }
}

/// The launch hint: clicking it opens the panel, like clicking the icon.
struct HintView: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(L10n.hint)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize()
    }
}

extension View {
    /// The popover's own glass lets light windows behind it show through too much to read secondary text.
    func popoverBackground() -> some View {
        background(.thickMaterial)
    }
}

private extension View {
    func card() -> some View {
        background(.quaternary.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
