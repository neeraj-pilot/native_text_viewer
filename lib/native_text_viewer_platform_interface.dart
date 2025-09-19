import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'native_text_viewer_method_channel.dart';

abstract class NativeTextViewerPlatform extends PlatformInterface {
  /// Constructs a NativeTextViewerPlatform.
  NativeTextViewerPlatform() : super(token: _token);

  static final Object _token = Object();

  static NativeTextViewerPlatform _instance = MethodChannelNativeTextViewer();

  /// The default instance of [NativeTextViewerPlatform] to use.
  ///
  /// Defaults to [MethodChannelNativeTextViewer].
  static NativeTextViewerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [NativeTextViewerPlatform] when
  /// they register themselves.
  static set instance(NativeTextViewerPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
