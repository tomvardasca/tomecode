import type { ManagedPolicyDocument } from "@t3tools/contracts/managedPolicy";

/** Tomecode is local only. No route may publish the backend or reach another machine's. */
export function supportsRemoteAccess(
  _method: "lan" | "ssh" | "connect" | "external-tailscale",
): boolean {
  return false;
}

const locked = (value: unknown) => ({ value, locked: true });

/**
 * Lays the build's restrictions over the administrator's policy, or over none. An administrator
 * can restrict further, never loosen: these limits and locks win.
 */
export function withLocalOnlyPolicy(
  document: ManagedPolicyDocument | undefined,
): ManagedPolicyDocument {
  const clients = document?.limits?.clients;
  return {
    schemaVersion: 1,
    organization: document?.organization ?? "Tomecode",
    ...(document?.supportUrl === undefined ? {} : { supportUrl: document.supportUrl }),
    settings: {
      defaultRuntimeMode: { value: "approval-required", locked: false },
      ...document?.settings,
      guestSharingEnabled: locked(false),
      enablePreviewTunnel: locked(false),
      enableDeviceSupport: locked(false),
      enableAgentDeviceAccess: locked(false),
      deviceHosts: locked([]),
      easDeviceHosts: locked([]),
      simlockDeviceHosts: locked([]),
      enableAgentBrowserAccess: locked(false),
      workflowsEnabled: locked(false),
      agentFeedback: locked({ mode: "off" }),
      cloudSpeechCredentials: locked({ openai: "", xai: "", openrouter: "", elevenlabs: "" }),
      enableProviderUpdateChecks: locked(false),
      autoUpdateProviders: locked(false),
    },
    limits: {
      ...document?.limits,
      // A policy that leaves the desktop out keeps its own list, so the app refuses to start.
      clients: clients === undefined || clients.includes("desktop") ? ["desktop"] : clients,
      connect: false,
      webhookTasks: false,
      telemetry: false,
      browserCookieImport: false,
      previewTunnel: false,
      worktreeLayoutCommands: false,
      linkedEnvironments: false,
      mcpGateway: false,
      updates: { mode: "off", allowNightly: false },
    },
  };
}
