# CLI reference (`tomecode`)

The `tomecode` command runs and manages Tomecode servers, background services, remote access, threads, workflows, and diagnostics. Run `tomecode --help` or `tomecode <command> --help` for full flags.

See [Install Tomecode](./install.md#command-line) for installation.

## Running and connecting

| Command                              | Description                                                                                                                        |
| ------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------- |
| `tomecode [path]` / `tomecode start` | Start a foreground server and open the web app (optionally in a project directory).                                                |
| `tomecode serve`                     | Start the server without opening a browser (`--lan`, `--tailscale-serve`, `--host`, `--port`, `--base-dir`).                       |
| `tomecode app [path]`                | Open a directory as a project/thread in the running desktop app.                                                                   |
| `tomecode up`                        | Interactive setup for remote access (Tome Connect and/or LAN) plus background service (`--connect`, `--lan`, `--no-lan`, `--yes`). |
| `tomecode connect`                   | Manage Tome Connect (`tomecode connect`, `--for <email>`, `request`, `status`, `login`, `logout`, `link`, `unlink`).               |
| `tomecode status`                    | Show how other devices can reach this host (`--json`).                                                                             |
| `tomecode pair`                      | Generate a one-time pairing URL / QR code (`--tailscale`, `--scope <scope>`).                                                      |

## Background service and updates

| Command                     | Description                                                                                                                                         |
| --------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| `tomecode service`          | Manage the background service (`install`, `status`, `restart`, `uninstall`, `protect [--undo]`). See [Background service](./background-service.md). |
| `tomecode update [version]` | Update `tomecode` and the service (`--channel nightly`, `--allow-downgrade`, `--yes`).                                                              |
| `tomecode install`          | Install this version as the `tomecode` command. To install the background service, run `tomecode service install`.                                  |
| `tomecode uninstall`        | Remove the launcher, background service, and downloaded versions (keeps `~/.tomecode/userdata` and `service.env`).                                  |

## Threads, projects, and workflows

| Command             | Description                                                                                                                                                                                                                                                 |
| ------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `tomecode thread`   | Script threads on the host (`start`, `send`, `show`, `configure`, `settle`, `unsettle`, `list`; supports `--wait`, `--json`, `--worktree`, `--local`, `--provider`, `--model`, `--option`). See [Host scripts](./outside-agents.md#host-scripts-t3-thread). |
| `tomecode project`  | Manage projects on the host (e.g. `tomecode project add <path> --track <folder>`).                                                                                                                                                                          |
| `tomecode workflow` | Start and steer durable workflows (`start`, `list`, `show`, `resume`, `cancel`, `questions`, `signal`, `withdraw`, `hooks`, `store`). See [Workflows](./workflows.md).                                                                                      |

## Environments, auth, themes, and policy

| Command                | Description                                                                                                                                                                                 |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `tomecode environment` | Name this environment on every device (`tomecode environment name "Big Box"`, `--reset`), or link peer environments (`link <addr> --pairing-code <code> --access <mode>`, `--from <file>`). |
| `tomecode auth`        | Manage pairing codes, sessions, and Tome Connect device approvals (`pairing create`, `session list/revoke/issue`, `connect-device list/approve/revoke`).                                    |
| `tomecode theme`       | Manage server-published themes (`set <id>`, `clear`, `show`). See [Appearance](./appearance.md#environment-themes).                                                                         |
| `tomecode policy`      | Validate, inspect, sign, and generate MDM/GPO templates for [managed policies](./managed-policy.md) (`check`, `show`, `settings`, `templates`, `sign`).                                     |

## Diagnostics and maintenance

| Command                  | Description                                                                                                |
| ------------------------ | ---------------------------------------------------------------------------------------------------------- |
| `tomecode doctor`        | Inspect database size and reclaim disk space (`--dry-run`, `--fix`); names a settings file it cannot read. |
| `tomecode browser setup` | One-time Linux host setup (AppArmor sandbox profile, libraries, fonts) for the headless preview browser.   |
| `tomecode browser open`  | Open a URL in the thread's built-in browser or the default browser; Linux terminals use it as `BROWSER`.   |
| `tomecode trace summary` | Summarize local server trace latency and errors (`--since 30m`, `--limit 50`).                             |
| `tomecode triage`        | Launch Claude Code, Codex, or Antigravity in your terminal with the Tome triage playbook.                  |
| `tomecode feedback`      | Send or inspect agent feedback reports (`list [--json]`, `--kind`, `--subject`, `--expected`, `--actual`). |
