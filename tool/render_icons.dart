// Draws the launcher icon and store art from the same Pip used in the app.
// Run after changing Pip:  flutter test tool/render_icons.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketquest/app/theme.dart';
import 'package:pocketquest/features/quest/pip.dart';

const _res = 'android/app/src/main/res';
const _store = 'docs/release/store-assets';

Future<void> _save(
  String path,
  Size size,
  void Function(Canvas canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    size.width.toInt(),
    size.height.toInt(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(png!.buffer.asUint8List());
}

void _background(Canvas canvas, Rect rect, {double radius = 0}) =>
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PqColors.light.heroStart, PqColors.light.heroEnd],
        ).createShader(rect),
    );

void _pip(Canvas canvas, Offset center, double size, {Color? mono}) {
  canvas
    ..save()
    ..translate(center.dx - size / 2, center.dy - size / 2);
  // The monochrome face is cut out, so it needs its own layer.
  if (mono != null) canvas.saveLayer(null, Paint());
  PipPainter(mono: mono).paint(canvas, Size.square(size));
  if (mono != null) canvas.restore();
  canvas.restore();
}

void main() => testWidgets('render icons', (tester) async {
  await tester.runAsync(() async {
    // Adaptive layers are 108 dp; Android may crop all but the middle 66 dp.
    for (final (name, mono) in [
      ('foreground', null),
      ('monochrome', Colors.white),
    ]) {
      await _save(
        '$_res/mipmap-xxxhdpi/ic_launcher_$name.png',
        const Size.square(432),
        (c) => _pip(c, const Offset(216, 218), 250, mono: mono),
      );
    }
    for (final (density, px) in [
      ('mdpi', 48.0),
      ('hdpi', 72.0),
      ('xhdpi', 96.0),
      ('xxhdpi', 144.0),
      ('xxxhdpi', 192.0),
    ]) {
      await _save('$_res/mipmap-$density/ic_launcher.png', Size.square(px), (
        c,
      ) {
        _background(c, Offset.zero & Size.square(px), radius: px * 0.22);
        _pip(c, Offset(px / 2, px * 0.51), px * 0.74);
      });
    }
    await _save('$_store/icon-512.png', const Size.square(512), (c) {
      _background(c, Offset.zero & const Size.square(512));
      _pip(c, const Offset(256, 262), 370);
    });

    final font = FontLoader('PlusJakartaSans')
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'));
    await font.load();
    await _save('$_store/feature-graphic-1024x500.png', const Size(1024, 500), (
      c,
    ) {
      _background(c, Offset.zero & const Size(1024, 500));
      _pip(c, const Offset(800, 252), 330);
      void text(String text, double size, double y, FontWeight weight) =>
          (TextPainter(
            textDirection: TextDirection.ltr,
            text: TextSpan(
              text: text,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                color: Colors.white,
                fontSize: size,
                fontWeight: weight,
              ),
            ),
          )..layout()).paint(c, Offset(72, y));
      text('PocketQuest', 84, 160, FontWeight.w700);
      text('Make every coin count.', 36, 278, FontWeight.w500);
    });
  });
});
