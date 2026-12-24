import { GTProvider, useGT } from "gt-react-native";
import { requireNativeModule } from "expo";
import * as SplashScreen from "expo-splash-screen";
import { useEffect, useState, type ReactNode } from "react";
import { ActivityIndicator, Image, Linking, Pressable, Text, View } from "react-native";

interface Tailnet {
  startTailnet(): void;
  pollTailnet(): { login?: string; error?: string; ready?: string };
}

export function TailnetGate({ children }: { children?: ReactNode }) {
  const [login, setLogin] = useState("");
  const [error, setError] = useState("");
  const [ready, setReady] = useState(false);
  // oxlint-disable-next-line t3code/no-unreasoned-state-sync -- poll the native Tailscale node until its authenticated proxy is ready, cancelling the timer on unmount.
  useEffect(() => {
    let timer: ReturnType<typeof setTimeout> | undefined;
    let session: Tailnet | undefined;
    const poll = () => {
      try {
        if (!session) {
          session = requireNativeModule<Tailnet>("T3WebSocket");
          session.startTailnet();
        }
        const status = session.pollTailnet();
        if (status.ready) {
          setReady(true);
          return;
        }
        if (status.error) {
          setError("network");
          return;
        }
        setLogin(status.login ?? "");
        timer = setTimeout(poll, 750);
      } catch {
        setError("network");
      }
    };
    timer = setTimeout(poll, 0);
    return () => clearTimeout(timer);
  }, []);
  if (ready) return children;
  return (
    <GTProvider>
      <SignIn login={login} error={error} onError={() => setError("browser")} />
    </GTProvider>
  );
}

function SignIn({ login, error, onError }: { login: string; error: string; onError: () => void }) {
  const gt = useGT();
  return (
    <View
      onLayout={() => SplashScreen.hide()}
      style={{
        flex: 1,
        backgroundColor: "#101113",
        alignItems: "center",
        justifyContent: "center",
        padding: 32,
        gap: 16,
      }}
    >
      <Image
        source={require("../../../../assets/nightly/nightly-ios-1024.png")}
        style={{ width: 78, height: 78, borderRadius: 18 }}
      />
      <Text style={{ color: "white", fontSize: 30, fontWeight: "700" }}>Tomecode</Text>
      <Text
        style={{
          color: "#c1c5cb",
          fontSize: 16,
          lineHeight: 23,
          textAlign: "center",
          maxWidth: 320,
        }}
      >
        {error === "network"
          ? gt`Could not join Tailscale. Reopen Tomecode to retry.`
          : error === "browser"
            ? gt`Could not open Tailscale sign-in.`
            : login
              ? gt`Sign in to the same Tailscale network as your Mac, then return here to pair it.`
              : gt`Connecting to your Tailscale network…`}
      </Text>
      {error ? null : login ? (
        <Pressable
          accessibilityRole="button"
          onPress={() => {
            void Linking.openURL(login).catch(onError);
          }}
          style={{
            paddingHorizontal: 24,
            paddingVertical: 14,
            backgroundColor: "white",
            borderRadius: 28,
          }}
        >
          <Text style={{ color: "#16171a", fontWeight: "600", fontSize: 16 }}>
            {gt`Sign in to Tailscale`}
          </Text>
        </Pressable>
      ) : (
        <ActivityIndicator color="white" />
      )}
    </View>
  );
}
