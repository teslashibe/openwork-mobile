# S’more OpenWork for iOS and Android

Use your phone to control sessions on computers running S’more OpenWork or OpenCode. The [Android preview](https://github.com/teslashibe/openwork-mobile/releases/tag/android/v0.1.0-preview.1) is a signed APK for Android 13 and later. The [iOS preview](ios/) is available as source only.

OpenWork is open source. We built these apps on [OpenCode Mobile](https://github.com/anomalyco/opencode-mobile/tree/34e14353b5925e324426523cb4be295436eaab98) under the [MIT license](LICENSE). Thanks to Anomaly and everyone who built [OpenCode](https://github.com/anomalyco/opencode), from the pairing protocol to the native apps. If OpenWork helps you, [give OpenCode a star](https://github.com/anomalyco/opencode).

## Connect a computer

1. On the computer, open **Settings → Pairing → Pair device**. For the OpenCode CLI, run `opencode pair --remote`.
2. In OpenWork on your phone, tap **Scan Code**. You can also paste a pairing link or enter the server address and credentials manually. Treat the link like a password.
3. To add another computer, open the sessions drawer, tap the computer’s name, then choose **Manage Servers… → Add Server**. Tap a saved computer in the drawer menu to switch.

Each computer keeps its own sessions, credentials and server version. Give computers short names in Settings. If two names match, the menu distinguishes them with a port or number. If a computer is offline or refuses sign-in, the app returns to the previous computer. Pairing with a different username or set of addresses creates a separate entry. Use Edit Server to replace a saved entry.

Both apps use the OpenCode V2 API. Each server determines which features it supports. Scan or paste an OpenCode pairing link inside OpenWork if the stock app is also installed. Only `openwork://` links open this app directly.

## Source

Open pull requests against `teslashibe/openwork-mobile:dev`. To bring in changes from OpenCode, add `https://github.com/anomalyco/opencode-mobile.git` as the `upstream` remote, fetch it and merge `upstream/dev` on a new branch. Check pairing with both server versions, app identifiers, entitlements and service destinations before merging.

| Folder | What | Stack |
| --- | --- | --- |
| [ios/](ios/) | OpenWork for iOS 26+ | SwiftUI, TCA, Keel |
| [android/](android/) | OpenWork for Android 13+ | Kotlin, Jetpack Compose, Gradle |
| [relay/](relay/) | Upstream notification relay, disabled | Cloudflare Worker, Bun |
| [packages/voice-logs/](packages/voice-logs/) | Upstream developer log service, disabled | TypeScript, Worker |

## Branches and releases

The apps use `com.makesmores.openwork.mobile` and store their credentials separately from OpenCode. Push delivery, automatic diagnostic uploads and upstream feedback submissions are disabled. The upstream release scripts target Anomaly’s accounts. Do not run them to publish OpenWork.

For Android, use JDK 17 and the Android SDK with platform 37.1 and build tools 37.0.0. From `android/`, run `./gradlew :app:assembleDebug` for a local build or `./gradlew :app:assembleRelease` for an unsigned APK. Use your own signing key for your builds.

For iOS, run `scripts/ensure-project.sh` from `ios/` to generate `OpenCode.xcodeproj`. Building for a device requires Apple signing, app groups and shared keychain access for the app and its extensions. A fork needs its own team and matching identifiers.
