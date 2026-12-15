import CoreGraphics
@testable import HideNotchCore

@MainActor
final class FakeScreens: ScreenProviding {
    var list: [ScreenMetrics] = []
    func currentScreens() -> [ScreenMetrics] { list }
}

@MainActor
final class FakeWindow: BarWindowHosting {
    var frame: CGRect = .zero
    var isShown = false
    var menuBarHeight: CGFloat = 0
    var roundedCornersEnabled = true
    var animatedShow = true
    var delaysHide = false
    var isBarVisible = true
    var isCovered = false
    func setBarVisible(_ visible: Bool) { isBarVisible = visible }
    func setCovered(_ covered: Bool) { isCovered = covered }
    private var hideCompletions: [@MainActor () -> Void] = []
    func show(at rect: CGRect, menuBarHeight: CGFloat, roundedCornersEnabled: Bool, animated: Bool) {
        frame = rect
        self.menuBarHeight = menuBarHeight
        self.roundedCornersEnabled = roundedCornersEnabled
        self.animatedShow = animated
        isShown = true
    }
    func hide() { isShown = false }
    func hide(animated: Bool, completion: @escaping @MainActor () -> Void) {
        if animated && delaysHide {
            hideCompletions.append(completion)
        } else {
            hide()
            completion()
        }
    }
    func completeHide() {
        hide()
        let completions = hideCompletions
        hideCompletions.removeAll()
        completions.forEach { $0() }
    }
}

@MainActor
final class WindowFactory {
    var made: [FakeWindow] = []
    func make() -> BarWindowHosting {
        let window = FakeWindow()
        made.append(window)
        return window
    }
}

enum Screens {
    static let notched = ScreenMetrics(
        frame: CGRect(x: 0, y: 0, width: 1800, height: 1169),
        visibleFrame: CGRect(x: 0, y: 0, width: 1800, height: 1130),
        safeAreaTop: 38)
    static let external = ScreenMetrics(
        frame: CGRect(x: 1800, y: 0, width: 1920, height: 1080),
        visibleFrame: CGRect(x: 1800, y: 0, width: 1920, height: 1055),
        safeAreaTop: 0)
}

struct LoginItemError: Error {}

@MainActor
final class ConfirmSpy {
    var answer = true
    var calls = 0
    func ask() -> Bool { calls += 1; return answer }
}

@MainActor
final class FakeLoginItem: LoginItemControlling {
    var state: LoginItemState = .disabled
    var shouldFail = false
    /// What `setEnabled(true)` transitions to, to simulate approval pending.
    var stateAfterEnable: LoginItemState = .enabled
    var openedSettings = 0

    func setEnabled(_ on: Bool) throws {
        if shouldFail { throw LoginItemError() }
        state = on ? stateAfterEnable : .disabled
    }

    func openSystemSettings() {
        openedSettings += 1
    }
}
