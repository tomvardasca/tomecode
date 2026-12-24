Pod::Spec.new do |s|
  s.name = 'T3WebSocket'
  s.version = '1.0.0'
  s.summary = 'WebSocket client with permessage-deflate for T3 Code mobile.'
  s.description = 'React Native ships SocketRocket on iOS, which never negotiates compression. This module dials the T3 server through URLSessionWebSocketTask, which offers permessage-deflate on its own.'
  s.author = 'T3 Tools'
  s.homepage = 'https://t3tools.com'
  s.platform = :ios, '18.0'
  s.source = { :path => '.' }
  s.static_framework = true
  s.dependency 'ExpoModulesCore'
  if File.directory?(File.join(__dir__, 'TomeTailnet.xcframework'))
    s.vendored_frameworks = 'TomeTailnet.xcframework'
    s.libraries = 'resolv'
    s.frameworks = 'Security', 'SystemConfiguration'
    s.pod_target_xcconfig = { 'OTHER_SWIFT_FLAGS' => '$(inherited) -D TOME_TAILNET' }
  end
  s.source_files = '*.swift'
end
