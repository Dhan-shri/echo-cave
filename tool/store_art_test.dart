// Draws Echo Cave's launcher icons and Google Play graphics from code, so
// they always match Goonj in the app. Run from the project folder:
//
//   flutter test tool/store_art_test.dart
//
// It writes the Android launcher icons into android/app/src/main/res and the
// Play Console images into docs/play-store/graphics.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:echo_cave/widgets/goonj.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _bg1 = Color(0xFF2D1B69);
const _bg2 = Color(0xFF0D0620);

Future<void> _loadFont() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto')
    ..addFont(
      File('$dir/Roboto-Black.ttf').readAsBytes().then(ByteData.sublistView),
    )
    ..addFont(
      File('$dir/Roboto-Medium.ttf').readAsBytes().then(ByteData.sublistView),
    );
  await loader.load();
}

Future<void> _render(
  WidgetTester tester,
  Widget child,
  Size size,
  List<(String, int)> outputs,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox.fromSize(size: size, child: child),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 450)); // Wings half open.
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  for (final (path, pixels) in outputs) {
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: pixels / size.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }
}

/// A small glowing crystal, drawn as a diamond.
class _Crystal extends StatelessWidget {
  const _Crystal(this.color, this.size);
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * 0.7, size),
    painter: _CrystalPainter(color),
  );
}

class _CrystalPainter extends CustomPainter {
  _CrystalPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width / 2, 0)
      ..lineTo(s.width, s.height * 0.4)
      ..lineTo(s.width / 2, s.height)
      ..lineTo(0, s.height * 0.4)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      Path()
        ..moveTo(s.width / 2, 0)
        ..lineTo(s.width * 0.75, s.height * 0.4)
        ..lineTo(s.width / 2, s.height * 0.55)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_CrystalPainter old) => false;
}

/// Goonj with crystals, for the icon. [inset] leaves room for the launcher's
/// mask on adaptive icons.
Widget _iconArt({required bool background, double inset = 0}) {
  return Container(
    decoration: background
        ? const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, 0.2),
              radius: 0.9,
              colors: [Color(0xFF7C4DFF), _bg1, _bg2],
              stops: [0, 0.55, 1],
            ),
          )
        : null,
    padding: EdgeInsets.all(inset),
    child: LayoutBuilder(
      builder: (context, c) {
        final s = c.maxWidth;
        return Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: s * 0.12,
              bottom: s * 0.12,
              child: _Crystal(const Color(0xFF40C4FF), s * 0.2),
            ),
            Positioned(
              right: s * 0.12,
              bottom: s * 0.14,
              child: _Crystal(const Color(0xFFFF4081), s * 0.17),
            ),
            Positioned(
              right: s * 0.33,
              bottom: s * 0.06,
              child: _Crystal(const Color(0xFFFFD740), s * 0.13),
            ),
            Positioned(
              top: s * 0.16,
              child: Goonj(size: s * 0.5, happy: true, hat: ''),
            ),
          ],
        );
      },
    ),
  );
}

void main() {
  const res = 'android/app/src/main/res';
  const densities = {
    'mdpi': 1.0,
    'hdpi': 1.5,
    'xhdpi': 2.0,
    'xxhdpi': 3.0,
    'xxxhdpi': 4.0,
  };

  testWidgets('launcher icons', (tester) async {
    // Older Android: a rounded square icon, 48 dp.
    await _render(
      tester,
      ClipRRect(
        borderRadius: BorderRadius.circular(90),
        child: _iconArt(background: true),
      ),
      const Size(432, 432),
      [
        for (final d in densities.entries)
          ('$res/mipmap-${d.key}/ic_launcher.png', (48 * d.value).round()),
      ],
    );
    // Android 8 and later: Goonj on a separate layer, 108 dp with the
    // middle 66 dp always visible.
    await _render(
      tester,
      _iconArt(background: false, inset: 432 * 21 / 108),
      const Size(432, 432),
      [
        for (final d in densities.entries)
          (
            '$res/mipmap-${d.key}/ic_launcher_foreground.png',
            (108 * d.value).round(),
          ),
      ],
    );
  });

  testWidgets('Play Store icon and feature graphic', (tester) async {
    await tester.runAsync(_loadFont);
    await _render(tester, _iconArt(background: true), const Size(512, 512), [
      ('docs/play-store/graphics/icon-512.png', 512),
    ]);
    final random = Random(3);
    await _render(
      tester,
      Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bg2, _bg1, Color(0xFF4A2C9E)],
          ),
        ),
        child: Stack(
          children: [
            for (var i = 0; i < 40; i++)
              Positioned(
                left: random.nextDouble() * 1024,
                top: random.nextDouble() * 500,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: HSVColor.fromAHSV(
                      0.7,
                      random.nextDouble() * 360,
                      0.5,
                      1,
                    ).toColor(),
                  ),
                ),
              ),
            const Positioned(
              left: 60,
              top: 110,
              child: Goonj(size: 230, happy: true, hat: ''),
            ),
            const Positioned(
              left: 470,
              top: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Echo Cave',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w900,
                      fontSize: 96,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Learn letters, numbers, colours\nand shapes by playing',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w500,
                      fontSize: 32,
                      color: Color(0xFFD1C4E9),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 390,
              bottom: 40,
              child: _Crystal(const Color(0xFF40C4FF), 70),
            ),
            Positioned(
              right: 60,
              bottom: 60,
              child: _Crystal(const Color(0xFFFF4081), 60),
            ),
            Positioned(
              right: 130,
              top: 40,
              child: _Crystal(const Color(0xFFFFD740), 50),
            ),
          ],
        ),
      ),
      const Size(1024, 500),
      [('docs/play-store/graphics/feature-graphic-1024x500.png', 1024)],
    );
  });
}
