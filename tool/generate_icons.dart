import 'dart:io';
import 'dart:math';

// ignore: depend_on_referenced_packages
import 'package:image/image.dart' as img;

void main() {
  Directory('assets/icon').createSync(recursive: true);

  final appIcon = _buildNavyEmblem(512, withBackground: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(appIcon));

  final splash = _buildNavyEmblem(512, withBackground: false);
  File('assets/icon/splash.png').writeAsBytesSync(img.encodePng(splash));

  stdout.writeln('Generated assets/icon/app_icon.png and assets/icon/splash.png');
}

img.Image _buildNavyEmblem(int size, {required bool withBackground}) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  final navy = img.ColorRgba8(11, 25, 44, 255);
  final royal = img.ColorRgba8(30, 62, 98, 255);
  final gold = img.ColorRgba8(229, 169, 60, 255);
  final white = img.ColorRgba8(245, 248, 252, 255);
  final transparent = img.ColorRgba8(0, 0, 0, 0);

  img.fill(image, color: withBackground ? navy : transparent);

  final cx = size ~/ 2;
  final cy = size ~/ 2;

  // Inner royal navy circle
  img.fillCircle(image, x: cx, y: cy, radius: (size * 0.38).round(), color: royal);

  // Gold academic ring
  for (var r = (size * 0.34).round(); r <= (size * 0.37).round(); r++) {
    img.drawCircle(image, x: cx, y: cy, radius: r, color: gold);
  }

  // Stylized open book / planner card in center
  final left = (size * 0.30).round();
  final right = (size * 0.70).round();
  final top = (size * 0.33).round();
  final bottom = (size * 0.67).round();

  img.fillRect(image, x1: left, y1: top, x2: right, y2: bottom, color: white);
  // Spine line
  img.fillRect(
    image,
    x1: cx - 5,
    y1: top,
    x2: cx + 5,
    y2: bottom,
    color: navy,
  );
  // Gold bookmark ribbon on top-right page
  img.fillRect(
    image,
    x1: cx + 28,
    y1: top - 10,
    x2: cx + 56,
    y2: top + 72,
    color: gold,
  );
  // Subtle planner lines on left page
  for (var i = 0; i < 4; i++) {
    final y = top + 34 + i * 28;
    img.fillRect(
      image,
      x1: left + 18,
      y1: y,
      x2: min(cx - 18, right),
      y2: y + 8,
      color: royal,
    );
  }

  return image;
}
