import { describe, expect, it } from "vite-plus/test";
import { isTailnetPairingLink } from "./tailnet";

describe("embedded Tailscale pairing", () => {
  it.each([
    "https://tomecode.example.ts.net/#token=abc",
    "https://mac-2.example.ts.net:8443/pair?token=abc",
  ])("accepts %s", (link) => {
    expect(isTailnetPairingLink(link)).toBe(true);
  });
  it.each([
    "http://tomecode.example.ts.net",
    "https://tomecode.example.ts.net.evil.com",
    "https://evil.com@mac.example.ts.net",
    "https://mac.ts.net",
    "http://192.168.1.3",
    "bad url",
  ])("rejects %s", (link) => {
    expect(isTailnetPairingLink(link)).toBe(false);
  });
});
