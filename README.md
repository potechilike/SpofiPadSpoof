# SpofiPadSpoof

**English** | [日本語](README.ja.md)

![Made with Muse](https://img.shields.io/badge/Made%20with-Muse%20from%20Meta-blueviolet)
![AI Disclosure](https://img.shields.io/badge/AI-vibe--coded-orange)

**Spoof Spotify into iPad mode on iOS 7!**

## Overview

SpofiPadSpoof spoofs the device model as an iPad Air (`iPad4,1`) inside Spotify only, while keeping the iPhone layout. On iOS 7 with Spotify v1.8.1, this unlocks the iPad free-tier behavior: on-demand track selection instead of shuffle-only playback.

It spoofs the model only — it does **not** spoof `userInterfaceIdiom`, so Spotify keeps rendering the iPhone UI (spoofing the idiom renders the broken iPad layout on a phone screen). It does not touch screen size, network, or login behavior, and injects only into `com.spotify.client`.

**This tweak is vibe-coded.** It may contain serious bugs, so please **install it at your OWN RISK!**

## Environment

- Works only on iOS 7.x (jailbroken, with MobileSubstrate).
- Fat armv7+arm64 (Spotify v1.8.1 is armv7-only, so the armv7 slice is what actually injects).
- Tested on iPhone 5S (iOS 7.0.4), Spotify v1.8.1.

## Installation

1. Download the `.deb` file from [Releases](../../releases) and install it on your device with iFile (or any other .deb installer).
2. REBOOT your device.
3. Open Spotify. If playback does not work with your existing login state, reinstall Spotify and do the **first login while this tweak is installed** — the streaming rules appear to be cached at login time.
4. Fun!

Note: repeat-one was not found in this era of Spotify's UI, even with iPad spoofing. On-demand track selection is what this unlocks.

## AI Disclosure

This tweak was made through **vibe-coding by [Muse from Meta](https://muse.ai/), a generative AI.**

## Building

Built with [Theos](https://theos.dev/). The included `build.sh` builds a fat armv7+arm64 dylib with an iOS 7.0 deployment target and packages it as a gzip-compressed `.deb` (iOS 7-era dpkg cannot unpack zstd debs).

One important note for anyone building iOS 7 tweaks with a newer SDK: `-fno-autolink` paired with `-Wl,-undefined,dynamic_lookup` is **required**. The iPhoneOS 9.3 SDK's autolink binds Foundation class symbols (e.g. `NSURLProtocol`) to CFNetwork, which iOS 7's CFNetwork does not export — dyld then silently fails to load the dylib, with no log and no crash. Both flags are already set in the `Makefile`.

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.

- This software is provided "as is", without warranty of any kind. Use it at your own risk.
- Spoofing your device model may violate Spotify's Terms of Service; your account could be warned or restricted. Use at your own risk.
- This project is not affiliated with, endorsed by, or sponsored by Spotify AB. Spotify is a trademark of Spotify AB.
