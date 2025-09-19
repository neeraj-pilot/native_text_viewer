import 'package:flutter_test/flutter_test.dart';
import 'package:native_text_viewer/native_text_viewer.dart';
import 'package:native_text_viewer/native_text_viewer_platform_interface.dart';
import 'package:native_text_viewer/native_text_viewer_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockNativeTextViewerPlatform
    with MockPlatformInterfaceMixin
    implements NativeTextViewerPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final NativeTextViewerPlatform initialPlatform = NativeTextViewerPlatform.instance;

  test('$MethodChannelNativeTextViewer is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelNativeTextViewer>());
  });

  test('getPlatformVersion', () async {
    NativeTextViewer nativeTextViewerPlugin = NativeTextViewer();
    MockNativeTextViewerPlatform fakePlatform = MockNativeTextViewerPlatform();
    NativeTextViewerPlatform.instance = fakePlatform;

    expect(await nativeTextViewerPlugin.getPlatformVersion(), '42');
  });
}
