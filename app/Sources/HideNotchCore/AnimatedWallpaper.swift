import AVFoundation
import AppKit
import ImageIO
import UniformTypeIdentifiers

/// Turns an aerial, which macOS reports as its default desktop picture, into a still image that can be painted.
/// The frame comes from the aerial's video in the macOS wallpaper store.
enum AnimatedWallpaper {
    static let store = URL.applicationSupportDirectory.appending(path: "com.apple.wallpaper", directoryHint: .isDirectory)
    static let aerialProvider = "com.apple.wallpaper.choice.aerials"
    static let index = store.appending(path: "Store/Index.plist")

    /// Changes whenever the user picks a wallpaper. macOS reports every aerial as the same default desktop
    /// picture, so switching between aerials shows up only here.
    static var indexModified: Date? {
        (try? index.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
    }

    /// The downloaded video of the aerial on the display with this UUID.
    static func aerialVideo(forDisplay display: String) -> (assetID: String, url: URL)? {
        guard let data = try? Data(contentsOf: index),
              let index = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let assetID = aerialAssetID(in: index, display: display) else { return nil }
        let video = store.appending(path: "aerials/videos/\(assetID).mov")
        return FileManager.default.fileExists(atPath: video.path) ? (assetID, video) : nil
    }

    /// The aerial set most recently for the display, in any space. The store doesn't say which space is current,
    /// but the user picked the wallpaper on screen last.
    static func aerialAssetID(in index: [String: Any], display: String) -> String? {
        func choices(_ owner: Any?) -> [[String: Any]] {
            guard let owner = owner as? [String: Any] else { return [] }
            return ["Desktop", "Linked"].compactMap { owner[$0] as? [String: Any] }
        }
        func displays(_ owner: Any?) -> Any? {
            ((owner as? [String: Any])?["Displays"] as? [String: Any])?[display]
        }
        var candidates = choices(displays(index))
            + choices(index["AllSpacesAndDisplays"]) + choices(index["SystemDefault"])
        for space in (index["Spaces"] as? [String: Any] ?? [:]).values {
            candidates += choices(displays(space)) + choices((space as? [String: Any])?["Default"])
        }
        let latest = candidates.max {
            ($0["LastSet"] as? Date ?? .distantPast) < ($1["LastSet"] as? Date ?? .distantPast)
        }
        guard let choice = ((latest?["Content"] as? [String: Any])?["Choices"] as? [[String: Any]])?.first,
              choice["Provider"] as? String == aerialProvider,
              let data = choice["Configuration"] as? Data,
              let configuration = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        else { return nil }
        return configuration["assetID"] as? String
    }

    /// WindowServer draws light menu bar text over a wallpaper whose average color behind the menu bar has a
    /// relative luminance below this. SkyLight's `DesktopEffectsDesktopHasDarkBackgroundInRect` compares against
    /// 0.334 after a step the disassembly doesn't show. Measured on macOS 26: plain gray flips between
    /// sRGB 0.743 and 0.745, a luminance of 0.512 to 0.515.
    nonisolated static let darkLuminance = 0.513

    /// Relative luminance of an sRGB color, computed the way SkyLight's `luminance_for_color` does.
    nonisolated static func luminance(red: Double, green: Double, blue: Double) -> Double {
        func linear(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// Whether macOS draws light menu bar text over the image filling a screen of this size, like an aerial does.
    /// WindowServer averages the strip behind the menu bar in the display's color space.
    nonisolated static func hasLightMenuBarText(_ image: CGImage, screen: CGSize, barHeight: CGFloat,
                                                colorSpace: CGColorSpace? = nil) -> Bool {
        // A small copy of the screen is enough for the average.
        let width = 256
        let height = max(1, Int((CGFloat(width) * screen.height / screen.width).rounded()))
        guard let space = colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: space,
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue),
              let pixels = context.data?.assumingMemoryBound(to: UInt8.self) else { return false }
        let canvas = CGSize(width: width, height: height)
        context.interpolationQuality = .high
        context.draw(image, in: WallpaperPainter.placement(of: CGSize(width: image.width, height: image.height),
                                                           in: canvas, scaling: .scaleProportionallyUpOrDown,
                                                           allowsClipping: true))
        // The bitmap's first rows are the top of the screen.
        let rows = max(1, Int((CGFloat(height) * barHeight / screen.height).rounded()))
        var sums = [0.0, 0.0, 0.0]
        for index in 0..<(rows * width) {
            for channel in 0..<3 { sums[channel] += Double(pixels[index * 4 + channel]) }
        }
        let count = Double(rows * width) * 255
        return luminance(red: sums[0] / count, green: sums[1] / count, blue: sums[2] / count) < darkLuminance
    }

    /// Saves the video's first frame, which macOS shows on the desktop while the aerial isn't playing.
    nonisolated static func writeStill(of video: URL, to target: URL) async -> Bool {
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: video))
        generator.appliesPreferredTrackTransform = true
        generator.requestedTimeToleranceBefore = .zero
        generator.requestedTimeToleranceAfter = .zero
        guard let frame = try? await generator.image(at: .zero).image else { return false }
        do {
            try FileManager.default.createDirectory(at: target.deletingLastPathComponent(),
                                                    withIntermediateDirectories: true)
        } catch {
            return false
        }
        guard let destination = CGImageDestinationCreateWithURL(target as CFURL, UTType.heic.identifier as CFString,
                                                                1, nil) else { return false }
        CGImageDestinationAddImage(destination, frame, nil)
        return CGImageDestinationFinalize(destination)
    }
}
