import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

/// Normalized (0..1) cut coordinates that split a static humanoid sprite into
/// an intact `upperBody` (head, torso, arms, coat tails) plus swinging
/// `backLeg` and `frontLeg` layers drawn behind the hip seam.
class WalkSplitSpec {
  final double splitY;
  final double splitX;
  final double backHipX;
  final double frontHipX;
  final double minLegX;
  final double overlap;

  const WalkSplitSpec({
    required this.splitY,
    required this.splitX,
    required this.backHipX,
    required this.frontHipX,
    this.minLegX = 0.0,
    this.overlap = 0.03,
  });
}

class SplitWalkRig {
  final ui.Image upperBody;
  final ui.Image backLeg;
  final ui.Image frontLeg;
  final WalkSplitSpec spec;

  const SplitWalkRig({
    required this.upperBody,
    required this.backLeg,
    required this.frontLeg,
    required this.spec,
  });
}

/// Slices a pixel-art body PNG once into 3 cached `ui.Image` layers
/// (`upperBody`, `backLeg`, `frontLeg`) with a small hip overlap tucked behind
/// `upperBody` so leg rotation never exposes a seam gap.
class WalkSplitCache {
  WalkSplitCache._();

  static final Map<String, Future<SplitWalkRig>> _cache = {};

  static Future<SplitWalkRig> load(String assetPath, WalkSplitSpec spec) {
    final key =
        '$assetPath|${spec.splitY}|${spec.splitX}|${spec.minLegX}|${spec.overlap}';
    return _cache.putIfAbsent(key, () => _build(assetPath, spec));
  }

  static Future<SplitWalkRig> _build(
    String assetPath,
    WalkSplitSpec spec,
  ) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    final src = frame.image;

    final w = src.width;
    final h = src.height;
    final byteData = await src.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (byteData == null) {
      throw StateError('Failed to read RGBA bytes for $assetPath');
    }

    final srcBytes = byteData.buffer.asUint8List();
    final byteLen = w * h * 4;
    final upperBytes = Uint8List(byteLen);
    final backLegBytes = Uint8List(byteLen);
    final frontLegBytes = Uint8List(byteLen);
    final legStartY = (spec.splitY - spec.overlap).clamp(0.0, 1.0);

    for (int y = 0; y < h; y++) {
      final ny = y / h;
      final rowOffset = y * w * 4;
      for (int x = 0; x < w; x++) {
        final idx = rowOffset + x * 4;
        final a = srcBytes[idx + 3];
        if (a == 0) continue;

        final nx = x / w;
        final isUpper = ny < spec.splitY || nx < spec.minLegX;
        if (isUpper) {
          upperBytes[idx] = srcBytes[idx];
          upperBytes[idx + 1] = srcBytes[idx + 1];
          upperBytes[idx + 2] = srcBytes[idx + 2];
          upperBytes[idx + 3] = a;
        }
        if (ny >= legStartY && nx >= spec.minLegX) {
          final dst = nx < spec.splitX ? backLegBytes : frontLegBytes;
          dst[idx] = srcBytes[idx];
          dst[idx + 1] = srcBytes[idx + 1];
          dst[idx + 2] = srcBytes[idx + 2];
          dst[idx + 3] = a;
        }
      }
    }

    final results = await Future.wait([
      _decodeRgba(upperBytes, w, h),
      _decodeRgba(backLegBytes, w, h),
      _decodeRgba(frontLegBytes, w, h),
    ]);

    return SplitWalkRig(
      upperBody: results[0],
      backLeg: results[1],
      frontLeg: results[2],
      spec: spec,
    );
  }

  static Future<ui.Image> _decodeRgba(Uint8List bytes, int width, int height) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}
