import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum ImageSource {
  file,
  asset,
  network,
}

class NativeTextImageViewer extends StatefulWidget {
  final String imagePath;
  final ImageSource source;
  final Function(String)? onTextCopied;
  final bool enableInteraction;
  final String? fallbackMessage;

  const NativeTextImageViewer({
    Key? key,
    required this.imagePath,
    this.source = ImageSource.file,
    this.onTextCopied,
    this.enableInteraction = true,
    this.fallbackMessage,
  }) : super(key: key);

  @override
  State<NativeTextImageViewer> createState() => _NativeTextImageViewerState();
}

class _NativeTextImageViewerState extends State<NativeTextImageViewer> {
  MethodChannel? _methodChannel;
  int? _viewId;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return Container(
        color: Colors.grey[200],
        child: const Center(
          child: Text(
            'Native Text Viewer is only supported on iOS',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    return Container(
      color: Colors.black,
      child: UiKitView(
        viewType: 'native_text_image_view',
        onPlatformViewCreated: _onPlatformViewCreated,
        creationParams: <String, dynamic>{
          'path': widget.imagePath,
          'source': widget.source.name,
          'enableInteraction': widget.enableInteraction,
        },
        creationParamsCodec: const StandardMessageCodec(),
      ),
    );
  }

  void _onPlatformViewCreated(int viewId) {
    _viewId = viewId;
    _methodChannel = MethodChannel('native_text_viewer_$viewId');
    _methodChannel?.setMethodCallHandler(_handleMethodCall);

    // Image is now auto-loaded in the native init
    // If path changes, we still need to reload
  }

  Future<void> _loadImage() async {
    try {
      await _methodChannel?.invokeMethod('loadImage', {
        'path': widget.imagePath,
        'source': widget.source.name,
      });
    } catch (e) {
      debugPrint('Error loading image: $e');
    }
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onTextCopied':
        widget.onTextCopied?.call('Text copied from image');
        break;
      default:
        debugPrint('Unhandled method ${call.method}');
    }
  }

  @override
  void didUpdateWidget(NativeTextImageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.source != widget.source) {
      _loadImage();
    }
  }

  @override
  void dispose() {
    _methodChannel?.setMethodCallHandler(null);
    super.dispose();
  }
}