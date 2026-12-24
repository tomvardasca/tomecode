# Tomecode embedded Tailscale

The Mac package builds a Go tsnet helper. The backend listens locally. The helper publishes HTTPS to your tailnet while sharing is enabled. Both devices register as nodes. Neither needs a system VPN profile. Enable MagicDNS and HTTPS certificates in Tailscale and allow the phone to reach the Mac node on the chosen HTTPS port. Use only on company-approved devices and networks.

## Native iPhone app

Use `apps/mobile/scripts/build-tomecode-ipa.sh` from the repository root on Apple silicon with Xcode, Go, CocoaPods and workspace dependencies installed. It builds the React Native client with embedded Tailscale for AltStore Classic. The unsigned output is `release/Tomecode-Native.ipa`. The app uses the same bundle identifier as the original web wrapper, so refresh it under the same Apple account. Keep the existing app installed until you have saved any local data you need.

Open the IPA with AltStore Classic. Sign in to the Mac’s tailnet in Tomecode and use the native pairing screen to scan the Mac’s HTTPS pairing QR code. The personal build omits push, widgets and share extensions. The Mac hosts the coding agents and must stay awake and connected.

## Legacy SwiftUI web wrapper

These instructions build the earlier web wrapper only. Use the script above for the full mobile client.

To rebuild the project on Apple silicon, install Go, Xcode and the xcodeproj Ruby gem (included in Homebrew CocoaPods). Run `./iphone/build.sh`, then open the project in `iphone/Build`. The prebuilt Xcode archive already includes the Go libraries.

1. Open Tomecode.xcodeproj in Xcode. Add your Apple account in Settings, select the Tomecode target, then choose your Personal Team under Signing & Capabilities. Use automatic signing and a unique bundle identifier. Keep that identifier on subsequent builds.
2. Connect and trust your iPhone (iOS 18+), enable Developer Mode and select the phone as the destination. Choose Product → Run. Repeat before the seven-day Personal Team profile expires.
3. On the Mac, enable embedded Tailscale in Settings → Sharing & access and approve the browser sign-in. Refresh the status. Create a pairing link for the HTTPS address ending in .ts.net.
4. Tap Connect to Tailscale on the phone and join the same tailnet. Scan the pairing code or paste the private link. Keep Tomecode running on the Mac.

The iPhone app uses a SwiftUI shell and a web view with a local authenticated proxy. Remove the nodes in the Tailscale admin console to revoke network access. Revoke paired sessions separately in Tomecode.
