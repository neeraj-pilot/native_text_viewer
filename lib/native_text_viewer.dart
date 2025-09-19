
import 'package:flutter/services.dart';
export 'src/native_text_image_viewer.dart';

class NativeTextViewer {
  static const MethodChannel _channel = MethodChannel('native_text_viewer');

  static Future<String?> getPlatformVersion() async {
    final String? version = await _channel.invokeMethod('getPlatformVersion');
    return version;
  }

  static Future<String?> getIOSVersion() async {
    final String? version = await _channel.invokeMethod('getIOSVersion');
    return version;
  }

  static Future<bool> isLiveTextSupported() async {
    final bool? supported = await _channel.invokeMethod('isLiveTextSupported');
    return supported ?? false;
  }
}
