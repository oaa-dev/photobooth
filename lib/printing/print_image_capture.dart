import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Rasterizes whatever is wrapped in the `RepaintBoundary` that owns [key]
/// into full-resolution PNG bytes — used to turn the live `PrintPreviewCard`
/// widget tree into an actual image for Bluetooth printing (and later, R2
/// upload) instead of relying on `Image.file`/`Image.asset` sources alone.
///
/// [pixelRatio] oversamples beyond the widget's logical size so the printed
/// output isn't limited to on-screen resolution.
Future<Uint8List> capturePng(GlobalKey key, {double pixelRatio = 3}) async {
  final boundary =
      key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    throw StateError(
        'capturePng: no RepaintBoundary mounted under the given key.');
  }

  final image = await boundary.toImage(pixelRatio: pixelRatio);
  try {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('capturePng: failed to encode the captured image.');
    }
    return byteData.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
