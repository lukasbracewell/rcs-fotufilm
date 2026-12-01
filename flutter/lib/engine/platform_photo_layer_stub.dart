import 'package:flutter/widgets.dart';

/// Fallback for platforms without the native FOTUFILM presenter.
class NativePhotoLayer extends StatelessWidget {
  const NativePhotoLayer({super.key, required this.layer});
  final String layer;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

