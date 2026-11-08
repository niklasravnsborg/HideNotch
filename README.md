# HideNotch

![HideNotch before and after: the notch on a MacBook menu bar, then the same menu bar painted black so the notch blends in](.github/readme.png)

HideNotch paints the menu bar black on MacBooks with a notch, so the notch blends into the menu bar. It can also round the corners of your screen.

## Requirements

macOS 26 or later.

## Installation

With [Homebrew](https://brew.sh):

```sh
brew install --cask niklasravnsborg/tap/hidenotch
```

Or manually:

1. Download `HideNotch.dmg` from the [latest release](https://github.com/niklasravnsborg/HideNotch/releases/latest).
2. Open it and drag HideNotch into Applications.
3. Open HideNotch. It runs in the menu bar and has no Dock icon.

HideNotch updates itself in the background.

## Usage

Click the menu bar icon to open the panel:

- The switch turns HideNotch on and off. Turning it on also turns off "Show menu bar background" in System Settings, which would otherwise cover the black bar.
- **Rounded screen corners** adds black rounded corners to the screen.
- **Include displays without notch** also paints the menu bar black on external displays.

HideNotch also paints the bar, and the rounded corners if they are on, into a copy of your wallpaper. macOS shows the wallpaper behind the menu bar once 10 or more windows reach the top of the screen, and the painted copy keeps the bar black then too. Turning HideNotch off or quitting it puts your original wallpaper back.

A light animated wallpaper becomes a still image of itself, so the menu bar text stays white. The still image stays when you turn HideNotch off.

The "…" menu has launch at login, update checks, a link to the website, and an option to hide the menu bar icon. If you hide it, open HideNotch again from Applications or Spotlight to get it back.

## Known limitations

- The notch stays visible on the lock screen and the login window, because macOS doesn't show app windows there.
- Screen Time's Downtime can hide the black overlay while HideNotch's menu bar icon remains visible. To keep it working, add HideNotch to Screen Time's Always Allowed list. If HideNotch doesn't appear in that list, restart your Mac.

## License

See [LICENSE](LICENSE).

The wallpaper in the screenshots is a photo by [Varun Yadav](https://unsplash.com/@vay2250) on [Unsplash](https://unsplash.com/photos/golden-gate-bridge-san-francisco-california-QhYTCG3CTeI).
