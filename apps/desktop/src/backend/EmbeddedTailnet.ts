import * as Effect from "effect/Effect";
import * as Stream from "effect/Stream";
import { ChildProcess, ChildProcessSpawner } from "effect/process";

export interface TailnetConfig {
  readonly executable: string;
  readonly home: string;
  readonly port: number;
  readonly https: number;
}

// The desktop cannot probe a userspace-only node through the OS network stack.
const endpoints = new Map<number, { name: string; https: number }>();
export const endpointFor = (port: number) => endpoints.get(port);

export const run = Effect.fn("EmbeddedTailnet.run")(
  function* (config: TailnetConfig) {
    const spawner = yield* ChildProcessSpawner.ChildProcessSpawner;
    const child = yield* spawner.spawn(
      ChildProcess.make(
        config.executable,
        [config.home, String(config.port), String(config.https)],
        {
          extendEnv: false,
          env: { HOME: config.home, PATH: "/usr/bin:/bin", TS_NO_LOGS_NO_SUPPORT: "true" },
          stdin: "pipe",
          stdout: "pipe",
          stderr: "inherit",
          forceKillAfter: "3 seconds",
        },
      ),
    );
    const endpoint = { name: "", https: config.https };
    yield* Effect.addFinalizer(() =>
      Effect.sync(() => {
        if (endpoints.get(config.port) === endpoint) endpoints.delete(config.port);
      }),
    );
    yield* child.stdout.pipe(
      Stream.decodeText(),
      Stream.splitLines,
      Stream.runForEach((name) =>
        Effect.sync(() => {
          if (/^[a-z0-9-]+(?:\.[a-z0-9-]+)+\.ts\.net$/i.test(name)) {
            endpoint.name = name;
            endpoints.set(config.port, endpoint);
          }
        }),
      ),
    );
    const code = yield* child.exitCode;
    yield* Effect.logWarning("Embedded Tailscale stopped", { code });
  },
  Effect.scoped,
  Effect.catchCause((cause) => Effect.logWarning("Embedded Tailscale could not start", cause)),
);
