import 'package:flutter/material.dart';

class ScannerHolePainter extends CustomPainter {
  final Rect scanWindow;
  final double borderRadius;
  final Color overlayColor;

  ScannerHolePainter({
    required this.scanWindow,
    required this.borderRadius,
    required this.overlayColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final holePath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(scanWindow, Radius.circular(borderRadius)),
      );
    final overlayPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      holePath,
    );

    final paint = Paint()..color = overlayColor;
    canvas.drawPath(overlayPath, paint);
  }

  @override
  bool shouldRepaint(covariant ScannerHolePainter oldDelegate) {
    return oldDelegate.scanWindow != scanWindow ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.overlayColor != overlayColor;
  }
}

class ScannerCornerPainter extends CustomPainter {
  final Color color;
  final double cornerLength;
  final double strokeWidth;
  final double radius;

  ScannerCornerPainter({
    required this.color,
    this.cornerLength = 32.0,
    this.strokeWidth = 4.0,
    this.radius = 20.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    final pathTL = Path()
      ..moveTo(0, cornerLength)
      ..lineTo(0, radius)
      ..arcToPoint(
        Offset(radius, 0),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(cornerLength, 0);
    canvas.drawPath(pathTL, paint);

    final pathTR = Path()
      ..moveTo(w - cornerLength, 0)
      ..lineTo(w - radius, 0)
      ..arcToPoint(
        Offset(w, radius),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(w, cornerLength);
    canvas.drawPath(pathTR, paint);

    final pathBR = Path()
      ..moveTo(w, h - cornerLength)
      ..lineTo(w, h - radius)
      ..arcToPoint(
        Offset(w - radius, h),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(w - cornerLength, h);
    canvas.drawPath(pathBR, paint);

    final pathBL = Path()
      ..moveTo(cornerLength, h)
      ..lineTo(radius, h)
      ..arcToPoint(
        Offset(0, h - radius),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(0, h - cornerLength);
    canvas.drawPath(pathBL, paint);
  }

  @override
  bool shouldRepaint(covariant ScannerCornerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.cornerLength != cornerLength ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.radius != radius;
  }
}

