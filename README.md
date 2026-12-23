# S’more OpenWork for iOS and Android

Check a build on your laptop, answer your agent and switch to your desktop from the same phone

**[Download the Android APK](https://github.com/teslashibe/openwork-mobile/releases/download/android/v0.1.0-preview.1/Smore-OpenWork-0.1.0-android.apk)** · [Release notes and checksum](https://github.com/teslashibe/openwork-mobile/releases/tag/android/v0.1.0-preview.1) · [OpenWork desktop downloads](https://makesmores.com/openwork/)

OpenWork is a free, open source remote for [OpenWork](https://makesmores.com/openwork/) and [OpenCode](https://opencode.ai/mobile). Your sessions keep running on the computer where you started them. Pair each computer once, then tap its name to switch. You can keep your laptop on one version and try a newer one on your desktop.

<p align="center">
  <img src="docs/openwork/pair.webp" width="31%" alt="Pairing with a computer by scanning a code">
  <img src="docs/openwork/switch.webp" width="31%" alt="Switching between Laptop and Studio above the list of recent sessions">
  <img src="docs/openwork/servers.webp" width="31%" alt="Manage Servers showing a connected laptop running OpenCode 2.5.0 and a second saved computer">
</p>

*Android 0.1.0 preview 1 · Pair a computer, switch sessions and see which server version you’re using*

| Platform | Availability |
| --- | --- |
| Android 13 or later | [Signed APK, 0.1.0 preview 1](https://github.com/teslashibe/openwork-mobile/releases/tag/android/v0.1.0-preview.1) |
| iPhone and iPad, iOS 26 or later | No public install yet · [Swift source](ios/) |

We’ve built the iPhone and iPad app and tested it in Simulator. The device build still needs Apple signing and provisioning. We’ll post the public install link on the [OpenWork page](https://makesmores.com/openwork/#mobile) when it’s available.

## Connect a computer

1. On the computer, open **Settings → Pairing → Pair device**. For the OpenCode CLI, run `opencode pair --remote`. The code works once and expires after five minutes.
2. In OpenWork on your phone, tap **Scan Code**. In Simulator, choose **Copy link** on the Mac, then **Scan Code → Paste Link** in OpenWork. You can also enter the server address and credentials manually. Treat the link like a password.
3. To add another computer, open the sessions drawer, tap the computer’s name, then choose **Manage Servers… → Add Server**. Tap a saved computer in the drawer menu to switch.

Each computer keeps its own sessions, credentials and server version. Give computers short names in Settings. If two names match, the menu distinguishes them with a port or number. If a computer is offline or refuses sign-in, the app returns to the previous computer. Pairing with a different username or set of addresses creates a separate entry. Use Edit Server to replace a saved entry.

Both apps use the OpenCode V2 API. We tested the signed Android preview on an emulator with OpenCode 2.5.0 on one server and OpenWork running OpenCode 2.6.6 on the other. Each server determines which features it supports. Keep it awake and reachable.

If you also use OpenCode Mobile, scan or paste its pairing links inside OpenWork. Only `openwork://` links open this app directly.

## Built on OpenCode Mobile, with love ♥

Anomaly and the OpenCode community built the native apps and the pairing protocol that make this possible. S’more maintains this independent [MIT-licensed](LICENSE) fork of [OpenCode Mobile](https://github.com/anomalyco/opencode-mobile/tree/34e14353b5925e324426523cb4be295436eaab98). If you like OpenWork, [give OpenCode a star](https://github.com/anomalyco/opencode).

## Source

Open pull requests against `teslashibe/openwork-mobile:dev`. To bring in changes from OpenCode, add `https://github.com/anomalyco/opencode-mobile.git` as the `upstream` remote, fetch it and merge `upstream/dev` on a new branch. Check pairing with both server versions, app identifiers, entitlements and service destinations before merging.

| Folder | What | Stack |
| --- | --- | --- |
| [ios/](ios/) | OpenWork for iOS 26+ | SwiftUI, TCA, Keel |
| [android/](android/) | OpenWork for Android 13+ | Kotlin, Jetpack Compose, Gradle |
| [relay/](relay/) | Upstream notification relay, disabled | Cloudflare Worker, Bun |
| [packages/voice-logs/](packages/voice-logs/) | Upstream developer log service, disabled | TypeScript, Worker |

## Branches and releases

We version the apps separately in [GitHub Releases](https://github.com/teslashibe/openwork-mobile/releases). Tags start with `android/v` or `ios/v` and point to the source used for that build.

The apps use `com.makesmores.openwork.mobile` and store their credentials separately from OpenCode. Push delivery, automatic diagnostic uploads and upstream feedback submissions are disabled. The Xcode Cloud and store release instructions in the platform folders describe Anomaly’s accounts. Do not use those scripts to publish OpenWork.

For Android, use JDK 17 and the Android SDK with platform 37.1 and build tools 37.0.0. From `android/`, run `./gradlew :app:assembleDebug` for a local build or `./gradlew :app:assembleRelease` for an unsigned APK. Use your own signing key for your builds.

For iOS, run `scripts/ensure-project.sh` from `ios/` to generate `OpenCode.xcodeproj`. Building for a device requires Apple signing, app groups and shared keychain access for the app and its extensions. A fork needs its own team and matching identifiers.
