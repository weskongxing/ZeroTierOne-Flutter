import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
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
