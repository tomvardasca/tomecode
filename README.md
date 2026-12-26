# Tomecode

An unofficial fork of [T3 Code](https://github.com/pingdotgg/t3code), independent of T3 Tools, Inc. This project is not affiliated with or endorsed by T3 Tools, Inc.

Use the **tomecode** branch for the custom app. The **main** branch tracks upstream. The desktop app uses a separate data directory at `~/.tomecode`, keeps connection credentials in memory and disables automatic upstream binary updates. Product analytics and OpenTelemetry export are disabled.

Tomecode is local only: the desktop app is the only client, and nothing outside the Mac can connect. See [security restrictions](docs/user/remote-access.md).

See the [license](LICENSE), [branding policy](TRADEMARK.md) and [development guide](docs/operations/00_development.md).
