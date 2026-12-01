import 'package:flutter/rendering.dart' show PlatformViewHitTestBehavior;
import 'package:flutter/services.dart' show StandardMessageCodec;
import 'package:flutter/widgets.dart';

/// macOS host view for the native Metal-backed FOTUFILM photo layer.
class NativePhotoLayer extends StatelessWidget {
  const NativePhotoLayer({super.key, required this.layer});
  final String layer;

  @override
  Widget build(BuildContext context) => AppKitView(
        key: ValueKey(layer),
        viewType: 'fotufilm/photo-layer',
        creationParams: {'layer': layer},
        creationParamsCodec: const StandardMessageCodec(),
        hitTestBehavior: PlatformViewHitTestBehavior.transparent,
      );
}

