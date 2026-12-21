import Cocoa
import ServiceManagement
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var tunnelChannel: FlutterMethodChannel?

  private func ensureTunnelService() async throws -> Bool {
    guard #available(macOS 13.0, *) else { return false }
    // Retire the incompatible v1 service before requesting v2 approval.
    let legacy = SMAppService.daemon(plistName: "com.zerotier.one.zerotierOneFlutter.tunnel.plist")
    if legacy.status == .enabled || legacy.status == .requiresApproval {
      try await legacy.unregister()
    }
    let service = SMAppService.daemon(plistName: "com.zerotier.one.zerotierOneFlutter.tunnel.v2.plist")
    // A running daemon pins its matching core. Reload the pair on a bundle update.
    let key = "registeredTunnelBuildV2"
    let build = Bundle.main.url(forAuxiliaryExecutable: "zt-tunnel-v2")
      .flatMap { try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate }
    if service.status == .enabled, let build,
       UserDefaults.standard.object(forKey: key) as? Date != build {
      try await service.unregister()
    }
    if service.status == .notRegistered || service.status == .notFound {
      // ServiceManagement can finish removing the previous job asynchronously.
      for attempt in 0...3 {
        do {
          try service.register()
          break
        } catch {
          if service.status == .requiresApproval || service.status == .enabled { break }
          guard attempt < 3 && (error as NSError).code == Int(EPERM) else { throw error }
          try await Task.sleep(nanoseconds: 500_000_000)
        }
      }
    }
    if service.status == .enabled || service.status == .requiresApproval {
      UserDefaults.standard.set(build, forKey: key)
    }
    if service.status == .requiresApproval {
      SMAppService.openSystemSettingsLoginItems()
    }
    return service.status == .enabled
  }

  private var accentChannel: FlutterMethodChannel?

  @objc private func systemColorsChanged(_ notification: Notification) {
    accentChannel?.invokeMethod("changed", arguments: nil)
  }

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.isReleasedWhenClosed = false
    self.title = "ZeroTier One"
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let tunnel = FlutterMethodChannel(name: "com.zerotier.one.flutter/tunnel",
        binaryMessenger: flutterViewController.engine.binaryMessenger)
    tunnelChannel = tunnel
    tunnel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "ensureService" else { result(FlutterMethodNotImplemented); return }
      Task { @MainActor in
        do {
          result(try await self?.ensureTunnelService() ?? false)
        } catch {
          result(FlutterError(code: "registration", message: error.localizedDescription, details: nil))
        }
      }
    }

    let channel = FlutterMethodChannel(
      name: "com.zerotier.one.flutter/accent",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    accentChannel = channel
    channel.setMethodCallHandler { call, result in
      guard call.method == "getAccent" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let color = NSColor.controlAccentColor.usingColorSpace(.sRGB) else {
        result(nil)
        return
      }
      let red = Int((color.redComponent * 255).rounded())
      let green = Int((color.greenComponent * 255).rounded())
      let blue = Int((color.blueComponent * 255).rounded())
      result(0xff000000 | (red << 16) | (green << 8) | blue)
    }
    NotificationCenter.default.addObserver(self, selector: #selector(systemColorsChanged(_:)),
      name: NSColor.systemColorsDidChangeNotification, object: nil)

    super.awakeFromNib()
  }
}
