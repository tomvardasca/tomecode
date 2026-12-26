# Security restrictions

Tomecode runs on one Mac, for the person using it. The server listens on `127.0.0.1` and accepts only the desktop app. There is no way to reach it from a phone, a browser or another computer.

## What is turned off

No setting, environment variable or managed policy file can turn these back on:

- Network access, Tailscale, Tome Connect, SSH environments, device pairing and links between machines.
- Guest links, preview tunnels, webhook tasks and workflows.
- Agent control of the built-in browser, importing browser cookies, and simulators or remote devices.
- Feedback reports, telemetry, cloud speech and the MCP gateway.
- App updates, provider update checks and automatic provider updates.
- Custom frontends, and opening the app from a link on a web page.

The window connects only to its own server. Remote images in replies and pull requests do not load, because a hostile reply could use one to send data out.

## What remains

- **Agents run commands as you.** New threads start in **Supervised**, which asks before each command. You can change this per thread; the other modes let an agent act without asking.
- **Agents use the network.** Claude Code, Codex and the others send your prompts and code to their providers.
- **Git hosts and MCP servers you set up** keep the access you give them.
- **Updates are manual.** Install new builds yourself to get security fixes.

An administrator can restrict Tomecode further with a [managed policy](./managed-policy.md).
