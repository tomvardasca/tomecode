#if TOME_TAILNET
import Foundation
import Network
import React
import TomeTailnet

private struct TailnetStatus: Decodable {
  let Port: UInt16
  let Password: String
  let Login: String
  let Error: String
}

// Keep proxy credentials inside the native process. The JS layer only sees
// the sign-in link and readiness, never the loopback proxy password.
final class TomeTailnetSession {
  private var proxy: ProxyConfiguration?

  func start() throws {
    var folder = URL.applicationSupportDirectory.appending(path: "Tailnet")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true,
      attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
    var flags = URLResourceValues()
    flags.isExcludedFromBackup = true
    try folder.setResourceValues(flags)
    var path = folder.path.utf8CString
    path.withUnsafeMutableBufferPointer { StartTailnet($0.baseAddress) }
  }

  func poll() throws -> [String: String] {
    guard let pointer = TailnetState() else { return ["error": "Tailscale did not start."] }
    defer { free(pointer) }
    let status = try JSONDecoder().decode(TailnetStatus.self,
      from: Data(bytes: pointer, count: strlen(pointer)))
    if !status.Error.isEmpty { return ["error": status.Error] }
    guard let port = NWEndpoint.Port(rawValue: status.Port), status.Port > 0 else {
      return ["login": status.Login]
    }
    var config = ProxyConfiguration(httpCONNECTProxy: .hostPort(host: "127.0.0.1", port: port))
    config.matchDomains = ["ts.net"]
    config.allowFailover = false
    config.applyCredential(username: "tome", password: status.Password)
    proxy = config
    NWParameters.PrivacyContext.default.proxyConfigurations = [config]
    RCTSetCustomNSURLSessionConfigurationProvider {
      let session = URLSessionConfiguration.default
      session.proxyConfigurations = [config]
      return session
    }
    return ["ready": "yes"]
  }

  func configure(_ configuration: URLSessionConfiguration) {
    if let proxy { configuration.proxyConfigurations = [proxy] }
  }
}
#endif
