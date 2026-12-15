import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

enum RigPartId {
  backLeg,
  frontLeg,
  backArm,
  torso,
  head,
  frontArm,
}

typedef PixelClassifier = RigPartId Function(double nx, double ny);

/// Declarative, pixel-disjoint rig blueprint for partitioning a sprite into
/// articulated anatomical layers with normalized (0..1) pivot points.
class RigBlueprint {
  final Map<RigPartId, Offset> pivots;
  final PixelClassifier classifyPixel;

  const RigBlueprint({
    required this.pivots,
    required this.classifyPixel,
  });

  Offset pivotFor(RigPartId id) => pivots[id] ?? const Offset(0.5, 0.5);

  /// Blueprint tuned for `assets/images/hero.png` (781x940).
  static final RigBlueprint hero = RigBlueprint(
    pivots: const {
      RigPartId.backLeg: Offset(0.26, 0.55),
      RigPartId.frontLeg: Offset(0.47, 0.55),
      RigPartId.backArm: Offset(0.24, 0.30),
      RigPartId.torso: Offset(0.40, 0.42),
      RigPartId.head: Offset(0.36, 0.21),
      RigPartId.frontArm: Offset(0.46, 0.31),
    },
    classifyPixel: (nx, ny) {
      // 1. Head / helmet / visor (stops above rifle scope & collar)
      if (ny < 0.215 && nx >= 0.20 && nx <= 0.48 && !(nx >= 0.46 && ny >= 0.165)) {
        return RigPartId.head;
      }
      // 2. Front arm + entire rifle (scope, receiver, stock, hands, barrel)
      if ((nx >= 0.26 && ny >= 0.17 && ny <= 0.36) ||
          (nx >= 0.36 && ny >= 0.17 && ny <= 0.44)) {
        return RigPartId.frontArm;
      }
      // 3. Back arm / backpack
      if (nx < 0.25 && ny >= 0.14 && ny < 0.54) {
        return RigPartId.backArm;
      }
      // 4. Back leg & Front leg below belt (split cleanly at x=0.36)
      if (ny >= 0.54) {
        return nx < 0.36 ? RigPartId.backLeg : RigPartId.frontLeg;
      }
      // 5. Remaining chest/vest/belt belongs strictly to torso
      return RigPartId.torso;
    },
  );

  /// Blueprint tuned for `assets/images/enemy.png` (971x827).
  static final RigBlueprint enemy = RigBlueprint(
    pivots: const {
      RigPartId.backLeg: Offset(0.40, 0.56),
      RigPartId.frontLeg: Offset(0.58, 0.56),
      RigPartId.backArm: Offset(0.30, 0.32),
      RigPartId.torso: Offset(0.50, 0.42),
      RigPartId.head: Offset(0.53, 0.24),
      RigPartId.frontArm: Offset(0.64, 0.34),
    },
    classifyPixel: (nx, ny) {
      if (ny < 0.26 && nx >= 0.40 && nx <= 0.66) {
        return RigPartId.head;
      }
      if (nx < 0.32 && ny >= 0.05 && ny < 0.68) {
        return RigPartId.backArm;
      }
      if (nx >= 0.62 && ny >= 0.24 && ny < 0.66) {
        return RigPartId.frontArm;
      }
      if (ny >= 0.56) {
        return nx < 0.48 ? RigPartId.backLeg : RigPartId.frontLeg;
      }
      return RigPartId.torso;
    },
  );

  static RigBlueprint forAsset(String assetPath) =>
      assetPath.contains('enemy') ? enemy : hero;
}

class PartitionedRig {
  final ui.Image sourceImage;
  final RigBlueprint blueprint;
  final Map<RigPartId, ui.Image> parts;

  const PartitionedRig({
    required this.sourceImage,
    required this.blueprint,
    required this.parts,
  });
}

/// Loads and partitions sprite assets into disjoint [ui.Image] layers once,
/// caching the result for all [ScoutRigView] instances.
class SpriteRigCache {
  SpriteRigCache._();

  static final Map<String, Future<PartitionedRig>> _cache = {};

  static Future<PartitionedRig> load(String assetPath) =>
      _cache.putIfAbsent(assetPath, () => _build(assetPath));

  static Future<PartitionedRig> _build(String assetPath) async {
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
    final blueprint = RigBlueprint.forAsset(assetPath);
    final buffers = {
      for (final id in RigPartId.values) id: Uint8List(w * h * 4),
    };

    for (int y = 0; y < h; y++) {
      final ny = y / h;
      final rowOffset = y * w * 4;
      for (int x = 0; x < w; x++) {
        final idx = rowOffset + x * 4;
        final a = srcBytes[idx + 3];
        if (a == 0) continue;

        final id = blueprint.classifyPixel(x / w, ny);
        final dst = buffers[id]!;
        dst[idx] = srcBytes[idx];
        dst[idx + 1] = srcBytes[idx + 1];
        dst[idx + 2] = srcBytes[idx + 2];
        dst[idx + 3] = a;
      }
    }

    final parts = <RigPartId, ui.Image>{};
    for (final entry in buffers.entries) {
      parts[entry.key] = await _decodeRgba(entry.value, w, h);
    }

    return PartitionedRig(
      sourceImage: src,
      blueprint: blueprint,
      parts: parts,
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
