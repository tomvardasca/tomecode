/** Only the bundled userspace node may publish a Tomecode backend. */
export function supportsRemoteAccess(
  method: "lan" | "ssh" | "connect" | "external-tailscale" | "embedded-tailscale",
): boolean {
  return method === "embedded-tailscale";
}
