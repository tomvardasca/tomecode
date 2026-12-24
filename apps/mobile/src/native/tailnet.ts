export const embeddedTailnet = process.env.EXPO_PUBLIC_TOME_TAILNET === "1";

export function isTailnetPairingLink(input: string): boolean {
  try {
    const url = new URL(input);
    return (
      url.protocol === "https:" &&
      !url.username &&
      !url.password &&
      /^[a-z0-9-]+(?:\.[a-z0-9-]+)+\.ts\.net$/i.test(url.hostname)
    );
  } catch {
    return false;
  }
}
