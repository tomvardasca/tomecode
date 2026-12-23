# Tomecode embedded Tailscale

The Mac package builds a Go tsnet helper. The backend listens locally. The helper publishes HTTPS to your tailnet while sharing is enabled. Both devices register as nodes. Neither needs a system VPN profile. Enable MagicDNS and HTTPS certificates in Tailscale and allow the phone to reach the Mac node on the chosen HTTPS port. Use only on company-approved devices and networks.

## iPhone

To rebuild the project on Apple silicon, install Go, Xcode and the xcodeproj Ruby gem (included in Homebrew CocoaPods). Run `./iphone/build.sh`, then open the project in `iphone/Build`. The prebuilt Xcode archive already includes the Go libraries.

1. Open Tomecode.xcodeproj in Xcode. Add your Apple account in Settings, select the Tomecode target, then choose your Personal Team under Signing & Capabilities. Use automatic signing and a unique bundle identifier. Keep that identifier on subsequent builds.
2. Connect and trust your iPhone (iOS 18+), enable Developer Mode and select the phone as the destination. Choose Product → Run. Repeat before the seven-day Personal Team profile expires.
3. On the Mac, enable embedded Tailscale in Settings → Sharing & access and approve the browser sign-in. Refresh the status. Create a pairing link for the HTTPS address ending in .ts.net.
4. Tap Connect to Tailscale on the phone and join the same tailnet. Scan the pairing code or paste the private link. Keep Tomecode running on the Mac.

The iPhone app uses a SwiftUI shell and a web view with a local authenticated proxy. Remove the nodes in the Tailscale admin console to revoke network access. Revoke paired sessions separately in Tomecode.
