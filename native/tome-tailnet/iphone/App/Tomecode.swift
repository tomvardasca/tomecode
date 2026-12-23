import Network
import SwiftUI
import VisionKit
import WebKit

struct Connection: Decodable {
  let Port: UInt16
  let Login: String
  let Password: String
  let Error: String
}

@main
struct Tomecode: App {
  var body: some Scene { WindowGroup { Home() } }
}

struct Home: View {
  @State private var connection: Connection?
  @State private var started = false
  @State private var address = ""
  @State private var destination: URL?
  @State private var scanning = false
  @State private var error = ""
  @AppStorage("computer") private var computer = ""

  var body: some View {
    NavigationStack {
      if let destination, let connection, connection.Port != 0 {
        Browser(destination: destination, connection: connection, error: $error)
          .ignoresSafeArea(.container, edges: .bottom)
          .toolbar {
            ToolbarItem(placement: .topBarLeading) {
              Button("Computers", systemImage: "chevron.left") { self.destination = nil }
            }
            ToolbarItem(placement: .principal) {
              Text(destination.host ?? "Tomecode").font(.caption.bold())
            }
          }
      } else {
        VStack(alignment: .leading, spacing: 20) {
          Spacer()
          Image("Brand").resizable().frame(width: 76, height: 76).clipShape(
            RoundedRectangle(cornerRadius: 18))
          Text("Tomecode").font(.largeTitle.bold())
          if let connection, connection.Port != 0 {
            Label("Connected to Tailscale", systemImage: "checkmark.circle.fill").foregroundStyle(
              .green)
            if !computer.isEmpty {
              Button("Open " + computer) { open("https://" + computer) }.buttonStyle(
                .borderedProminent)
            }
            Text(
              "On your Mac, open Sharing & access and create a pairing link for the Tailscale HTTPS address."
            )
            if DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
              Button("Scan pairing code", systemImage: "qrcode.viewfinder") { scanning = true }
                .buttonStyle(.bordered)
            }
            SecureField("Paste private pairing link", text: $address)
              .textInputAutocapitalization(.never).autocorrectionDisabled().textFieldStyle(
                .roundedBorder)
            Button("Pair Mac") { open(address) }.disabled(address.isEmpty).buttonStyle(
              .borderedProminent)
          } else if started {
            if let connection, !connection.Error.isEmpty {
              Text(connection.Error)
            } else if let login = connection?.Login, !login.isEmpty, let url = URL(string: login) {
              Text(
                "Sign in to the same tailnet as your Mac. Return here after approving this device.")
              Link("Sign in to Tailscale", destination: url).buttonStyle(.borderedProminent)
            } else {
              ProgressView("Joining your tailnet…")
            }
          } else {
            Text(
              "Reach your Mac over a private connection. Only Tomecode uses this Tailscale session."
            )
            Button("Connect to Tailscale") { started = true }.buttonStyle(.borderedProminent)
          }
          Spacer()
        }.padding(28).frame(maxWidth: 520)
          .sheet(isPresented: $scanning) {
            Scanner { link in
              scanning = false
              open(link)
            }.ignoresSafeArea()
          }
      }
    }
    .alert(
      "Connection problem",
      isPresented: Binding(get: { !error.isEmpty }, set: { if !$0 { error = "" } })
    ) {
      Button("OK") { destination = nil }
    } message: {
      Text(error)
    }
    .task(id: started) {
      guard started else { return }
      do {
        var folder = URL.applicationSupportDirectory.appending(path: "Tailnet")
        try FileManager.default.createDirectory(
          at: folder, withIntermediateDirectories: true,
          attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
        var flags = URLResourceValues()
        flags.isExcludedFromBackup = true
        try folder.setResourceValues(flags)
        var path = folder.path.utf8CString
        path.withUnsafeMutableBufferPointer { StartTailnet($0.baseAddress) }
        while !Task.isCancelled {
          guard let pointer = TailnetState() else { return }
          let data = Data(bytes: pointer, count: strlen(pointer))
          free(pointer)
          let state = try JSONDecoder().decode(Connection.self, from: data)
          connection = state
          if state.Port != 0 || !state.Error.isEmpty { return }
          try await Task.sleep(for: .seconds(1))
        }
      } catch { self.error = error.localizedDescription }
    }
  }

  private func open(_ input: String) {
    var raw = input.trimmingCharacters(in: .whitespacesAndNewlines)
    if let parts = URLComponents(string: raw), parts.scheme == "t3code", parts.host == "pair" {
      raw = parts.queryItems?.first(where: { $0.name == "pairingUrl" })?.value ?? ""
    }
    guard let url = URL(string: raw), url.scheme == "https", let host = url.host,
      host.hasSuffix(".ts.net"), url.user == nil, url.password == nil
    else {
      error = "Use the HTTPS pairing link ending in .ts.net from your Mac."
      return
    }
    computer = host + (url.port.map { ":\($0)" } ?? "")
    destination = url
    address = ""
  }
}

struct Browser: UIViewRepresentable {
  let destination: URL
  let connection: Connection
  @Binding var error: String
  func makeCoordinator() -> Coordinator { Coordinator(error: $error) }
  func makeUIView(context: Context) -> WKWebView {
    var proxy = ProxyConfiguration(
      httpCONNECTProxy: .hostPort(
        host: "127.0.0.1", port: NWEndpoint.Port(rawValue: connection.Port)!))
    proxy.allowFailover = false
    proxy.applyCredential(username: "tome", password: connection.Password)
    let config = WKWebViewConfiguration()
    config.websiteDataStore.proxyConfigurations = [proxy]
    let view = WKWebView(frame: .zero, configuration: config)
    view.navigationDelegate = context.coordinator
    view.load(URLRequest(url: destination))
    return view
  }
  func updateUIView(_ view: WKWebView, context: Context) {}
  final class Coordinator: NSObject, WKNavigationDelegate {
    var error: Binding<String>
    init(error: Binding<String>) { self.error = error }
    func webView(
      _ view: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
      withError failure: Error
    ) {
      if (failure as NSError).code != NSURLErrorCancelled {
        error.wrappedValue = failure.localizedDescription
      }
    }
  }
}

struct Scanner: UIViewControllerRepresentable {
  let found: (String) -> Void
  func makeCoordinator() -> Coordinator { Coordinator(found) }
  func makeUIViewController(context: Context) -> DataScannerViewController {
    let scanner = DataScannerViewController(
      recognizedDataTypes: [.barcode(symbologies: [.qr])], recognizesMultipleItems: false)
    scanner.delegate = context.coordinator
    try? scanner.startScanning()
    return scanner
  }
  func updateUIViewController(_ controller: DataScannerViewController, context: Context) {}
  final class Coordinator: NSObject, DataScannerViewControllerDelegate {
    let found: (String) -> Void
    init(_ found: @escaping (String) -> Void) { self.found = found }
    func dataScanner(
      _ scanner: DataScannerViewController, didAdd addedItems: [RecognizedItem],
      allItems: [RecognizedItem]
    ) {
      for case .barcode(let code) in addedItems {
        if let payload = code.payloadStringValue {
          scanner.stopScanning()
          found(payload)
          return
        }
      }
    }
  }
}
