import AppKit
import Testing
@testable import HideNotchCore

struct WallpaperPainterTests {
    let canvas = CGSize(width: 3000, height: 2000)
    let wide = CGSize(width: 4000, height: 2000)

    @Test func fillingCropsToCoverTheScreen() {
        let rect = WallpaperPainter.placement(of: wide, in: canvas, scaling: .scaleProportionallyUpOrDown,
                                              allowsClipping: true)
        #expect(rect == CGRect(x: -500, y: 0, width: 4000, height: 2000))
    }

    @Test func fittingLeavesBarsForTheFillColor() {
        let rect = WallpaperPainter.placement(of: wide, in: canvas, scaling: .scaleProportionallyUpOrDown,
                                              allowsClipping: false)
        #expect(rect == CGRect(x: 0, y: 250, width: 3000, height: 1500))
    }

    @Test func stretchingAndCentering() {
        #expect(WallpaperPainter.placement(of: wide, in: canvas, scaling: .scaleAxesIndependently,
                                           allowsClipping: false) == CGRect(origin: .zero, size: canvas))
        #expect(WallpaperPainter.placement(of: CGSize(width: 1000, height: 1000), in: canvas, scaling: .scaleNone,
                                           allowsClipping: false) == CGRect(x: 1000, y: 500, width: 1000, height: 1000))
    }
}

struct WallpaperRenderingTests {
    let folder = FileManager.default.temporaryDirectory.appending(path: "HideNotchTests-\(UUID().uuidString)")

    func image(_ color: CGColor) -> CGImage {
        let context = CGContext(data: nil, width: 40, height: 20, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!
        context.setFillColor(color)
        context.fill(CGRect(x: 0, y: 0, width: 40, height: 20))
        return context.makeImage()!
    }

    @Test func dynamicWallpapersKeepEveryImageAndTheirSchedule() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let source = folder.appending(path: "dynamic.heic")
        let destination = try #require(CGImageDestinationCreateWithURL(source as CFURL, "public.heic" as CFString, 2, nil))
        let metadata = CGImageMetadataCreateMutable()
        CGImageMetadataRegisterNamespaceForPrefix(metadata, "http://ns.apple.com/namespace/1.0/" as CFString,
                                                  "apple_desktop" as CFString, nil)
        CGImageMetadataSetValueWithPath(metadata, nil, "apple_desktop:apr" as CFString, "schedule" as CFString)
        CGImageDestinationAddImageAndMetadata(destination, image(CGColor(red: 1, green: 1, blue: 1, alpha: 1)), metadata, nil)
        CGImageDestinationAddImage(destination, image(CGColor(red: 0, green: 0, blue: 1, alpha: 1)), nil)
        #expect(CGImageDestinationFinalize(destination))

        let target = folder.appending(path: "painted.heic")
        let wallpaper = Wallpaper(url: source, options: [.allowClipping: true])
        #expect(WallpaperPainter.render(wallpaper, size: CGSize(width: 40, height: 20), barHeight: 4, cornerRadius: 2, to: target,
                                        folder: folder))

        let painted = try #require(CGImageSourceCreateWithURL(target as CFURL, nil))
        #expect(CGImageSourceGetCount(painted) == 2)
        let tags = try #require(CGImageSourceCopyMetadataAtIndex(painted, 0, nil))
        let schedule = CGImageMetadataCopyStringValueWithPath(tags, nil, "apple_desktop:apr" as CFString)
        #expect(schedule as String? == "schedule")
    }
}

struct AnimatedWallpaperTests {
    func entry(_ provider: String, _ configuration: [String: Any], setAt seconds: TimeInterval) -> [String: Any] {
        let data = try! PropertyListSerialization.data(fromPropertyList: configuration, format: .binary, options: 0)
        return [
            "Content": ["Choices": [["Provider": provider, "Configuration": data, "Files": [Any]()]]],
            "LastSet": Date(timeIntervalSince1970: seconds),
        ]
    }

    func aerial(_ id: String, setAt seconds: TimeInterval) -> [String: Any] {
        entry(AnimatedWallpaper.aerialProvider, ["assetID": id], setAt: seconds)
    }

    @Test func picksTheLatestAerialForTheDisplay() {
        let index: [String: Any] = [
            "Displays": ["built-in": ["Desktop": aerial("old", setAt: 1)], "external": ["Desktop": aerial("other", setAt: 9)]],
            "Spaces": ["space": ["Displays": ["built-in": ["Desktop": aerial("new", setAt: 5)]]]],
        ]
        #expect(AnimatedWallpaper.aerialAssetID(in: index, display: "built-in") == "new")
    }

    @Test func ignoresAnImageChosenAfterTheAerial() {
        let image = entry("com.apple.wallpaper.choice.image", ["type": "imageFile"], setAt: 5)
        let index: [String: Any] = ["Displays": ["built-in": ["Desktop": aerial("old", setAt: 1)]],
                                    "AllSpacesAndDisplays": ["Desktop": image]]
        #expect(AnimatedWallpaper.aerialAssetID(in: index, display: "built-in") == nil)
    }
}

struct MenuBarTextTests {
    /// A screen-sized image with its top `bar` points in one color and the rest in another.
    func screen(top: CGColor, rest: CGColor, bar: Int = 10) -> CGImage {
        let context = CGContext(data: nil, width: 160, height: 100, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        context.setFillColor(rest)
        context.fill(CGRect(x: 0, y: 0, width: 160, height: 100))
        context.setFillColor(top)
        context.fill(CGRect(x: 0, y: 100 - bar, width: 160, height: bar))
        return context.makeImage()!
    }

    let black = CGColor(red: 0, green: 0, blue: 0, alpha: 1)
    let white = CGColor(red: 1, green: 1, blue: 1, alpha: 1)

    @Test func onlyTheStripBehindTheMenuBarCounts() {
        let size = CGSize(width: 1600, height: 1000)
        #expect(AnimatedWallpaper.hasLightMenuBarText(screen(top: black, rest: white), screen: size, barHeight: 100))
        #expect(!AnimatedWallpaper.hasLightMenuBarText(screen(top: white, rest: black), screen: size, barHeight: 100))
    }

    @Test func switchesWhereMacOSDoes() {
        // macOS 26 keeps light text over sRGB gray 0.743 and switches to dark text at 0.745.
        #expect(AnimatedWallpaper.luminance(red: 0.743, green: 0.743, blue: 0.743) < AnimatedWallpaper.darkLuminance)
        #expect(AnimatedWallpaper.luminance(red: 0.745, green: 0.745, blue: 0.745) > AnimatedWallpaper.darkLuminance)
        // And over pure green between 0.84 and 0.88.
        #expect(AnimatedWallpaper.luminance(red: 0, green: 0.84, blue: 0) < AnimatedWallpaper.darkLuminance)
        #expect(AnimatedWallpaper.luminance(red: 0, green: 0.88, blue: 0) > AnimatedWallpaper.darkLuminance)
    }
}
