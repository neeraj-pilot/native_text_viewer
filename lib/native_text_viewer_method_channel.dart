import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'native_text_viewer_platform_interface.dart';

/// An implementation of [NativeTextViewerPlatform] that uses method channels.
class MethodChannelNativeTextViewer extends NativeTextViewerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('native_text_viewer');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
