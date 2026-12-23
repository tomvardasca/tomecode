import { assert, it } from "@effect/vitest";
import * as ConfigProvider from "effect/ConfigProvider";
import * as Effect from "effect/Effect";
import * as Otel from "./otelEnvironment.ts";

const env = {
  T3CODE_TELEMETRY_ENABLED: "true",
  T3CODE_TELEMETRY_TIER: "full",
  T3CODE_OTEL_SDK_DISABLED: "false",
  OTEL_EXPORTER_OTLP_ENDPOINT: "http://localhost:4318",
};
it("locks product telemetry off even with explicit opt-ins", () => {
  for (const configuredTier of ["minimal", "full", "off"] as const) {
    const status = Otel.resolveTelemetryStatus({ configuredTier, env });
    assert.strictEqual(status.effectiveTier, "off");
    assert.strictEqual(status.lockedBy, "managed_policy");
  }
});
it.effect("disables the SDK and rejects every configured export endpoint", () =>
  Effect.gen(function* () {
    const otel = yield* Otel.load.pipe(
      Effect.provide(ConfigProvider.layer(ConfigProvider.fromEnv({ env }))),
    );
    assert.isTrue(otel.disabled);
    for (const signal of ["logs", "metrics", "traces"] as const) {
      assert.isUndefined(
        Otel.resolveSignalEndpoint(
          { ...otel, disabled: false },
          signal,
          {
            url: "http://localhost:4318",
            export: { protocol: "http/json", headers: {}, exportIntervalMs: 5000 },
          },
          { bootstrapUrl: undefined, settingsUrl: undefined },
        ),
      );
    }
  }),
);
