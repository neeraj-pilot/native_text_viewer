import Flutter
import UIKit

public class NativeTextViewerPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "native_text_viewer", binaryMessenger: registrar.messenger())
    let instance = NativeTextViewerPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)

    // Register the platform view factory
    let factory = NativeTextImageViewFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "native_text_image_view")
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "getIOSVersion":
      result(UIDevice.current.systemVersion)
    case "isLiveTextSupported":
      if #available(iOS 15.0, *) {
        result(true)
      } else {
        result(false)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
