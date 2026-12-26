import { assert, it } from "@effect/vitest";

import { withLocalOnlyPolicy } from "./remoteAccessPolicy.ts";

it("keeps the build's restrictions over an administrator's looser policy", () => {
  const strict = withLocalOnlyPolicy(undefined);
  const loosened = withLocalOnlyPolicy({
    schemaVersion: 1,
    organization: "Example Corp",
    settings: {
      guestSharingEnabled: { value: true, locked: true },
      agentFeedback: { value: { mode: "auto" }, locked: true },
      defaultRuntimeMode: { value: "auto", locked: true },
    },
    limits: {
      clients: ["desktop", "local-browser", "remote"],
      connect: true,
      telemetry: true,
      previewTunnel: true,
      updates: { mode: "auto", feedUrl: "https://updates.example" },
      maxRuntimeMode: "auto-accept-edits",
    },
  });

  assert.strictEqual(loosened.organization, "Example Corp");
  assert.deepStrictEqual(loosened.limits, {
    ...strict.limits,
    maxRuntimeMode: "auto-accept-edits",
  });
  assert.deepStrictEqual(loosened.settings, {
    ...strict.settings,
    defaultRuntimeMode: { value: "auto", locked: true },
  });
  // A stricter administrator still wins: without the desktop client, nothing may connect.
  assert.deepStrictEqual(
    withLocalOnlyPolicy({
      schemaVersion: 1,
      organization: "Example Corp",
      limits: { clients: ["local-browser"] },
    }).limits?.clients,
    ["local-browser"],
  );
});
