import 'dart:math';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class MayaAvatar extends StatelessWidget {
  final double size;
  final Color accent;
  final bool isSpeaking;
  final bool isListening;
  final bool isProcessing;
  final double soundLevel;
  final Animation<double>? animation;

  const MayaAvatar({
    super.key,
    required this.size,
    required this.accent,
    this.isSpeaking = false,
    this.isListening = false,
    this.isProcessing = false,
    this.soundLevel = 0,
    this.animation,
  });

  @override
  Widget build(BuildContext context) {
    Transform painter(double tick) {
      final tilt = isListening
          ? (soundLevel.clamp(0.0, 1.0) * 0.08)
          : sin(tick * 2 * pi) * 0.025;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateY(tilt)
          ..rotateX(isSpeaking ? sin(tick * 2 * pi) * 0.018 : 0),
        child: CustomPaint(
          size: Size.square(size),
          painter: _MayaAvatarPainter(
            accent: accent,
            tick: tick,
            isSpeaking: isSpeaking,
            isListening: isListening,
            isProcessing: isProcessing,
            soundLevel: soundLevel.clamp(0.0, 1.0),
          ),
        ),
      );
    }

    if (animation == null) {
      return painter(0);
    }

    return AnimatedBuilder(
      animation: animation!,
      builder: (context, _) => painter(animation!.value),
    );
  }
}

class _MayaAvatarPainter extends CustomPainter {
  final Color accent;
  final double tick;
  final bool isSpeaking;
  final bool isListening;
  final bool isProcessing;
  final double soundLevel;

  const _MayaAvatarPainter({
    required this.accent,
    required this.tick,
    required this.isSpeaking,
    required this.isListening,
    required this.isProcessing,
    required this.soundLevel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final scale = w / 180;
    final pulse = isSpeaking
        ? (0.55 + sin(tick * 2 * pi * 5).abs() * 0.45)
        : isListening
            ? soundLevel
            : 0.2;

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.34 + pulse * 0.22),
          AppColors.pinkPrimary.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 86 * scale));
    canvas.drawCircle(center, 86 * scale, glowPaint);

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.89),
        width: 96 * scale,
        height: 20 * scale,
      ),
      shadowPaint,
    );

    _drawShoulders(canvas, size, scale);
    _drawHairBack(canvas, size, scale);
    _drawNeck(canvas, size, scale);
    _drawFace(canvas, size, scale);
    _drawHairFront(canvas, size, scale);
    _drawFeatures(canvas, size, scale);
    _drawStatusRing(canvas, size, scale, pulse);
  }

  void _drawShoulders(Canvas canvas, Size size, double scale) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accent, AppColors.pinkPrimary],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(42 * scale, 168 * scale)
      ..cubicTo(54 * scale, 132 * scale, 126 * scale, 132 * scale, 138 * scale,
          168 * scale)
      ..lineTo(42 * scale, 168 * scale)
      ..close();
    canvas.drawPath(path, paint);

    final highlight = Paint()..color = Colors.white.withValues(alpha: 0.10);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(90 * scale, 149 * scale),
        width: 60 * scale,
        height: 14 * scale,
      ),
      highlight,
    );
  }

  void _drawHairBack(Canvas canvas, Size size, double scale) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF271122), Color(0xFF5A243D), Color(0xFF1A0B17)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(43 * scale, 86 * scale)
      ..cubicTo(36 * scale, 38 * scale, 78 * scale, 16 * scale, 108 * scale,
          24 * scale)
      ..cubicTo(148 * scale, 34 * scale, 151 * scale, 82 * scale, 135 * scale,
          122 * scale)
      ..cubicTo(126 * scale, 145 * scale, 58 * scale, 146 * scale, 45 * scale,
          119 * scale)
      ..cubicTo(39 * scale, 106 * scale, 39 * scale, 97 * scale, 43 * scale,
          86 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawNeck(Canvas canvas, Size size, double scale) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFC5A6), Color(0xFFE99B79)],
      ).createShader(
          Rect.fromLTWH(72 * scale, 110 * scale, 36 * scale, 38 * scale));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(72 * scale, 108 * scale, 36 * scale, 46 * scale),
        Radius.circular(18 * scale),
      ),
      paint,
    );
  }

  void _drawFace(Canvas canvas, Size size, double scale) {
    final faceRect = Rect.fromCenter(
      center: Offset(90 * scale, 82 * scale),
      width: 76 * scale,
      height: 92 * scale,
    );
    final paint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.35),
        radius: 0.95,
        colors: [Color(0xFFFFD7BD), Color(0xFFF4AE8F), Color(0xFFD8876D)],
      ).createShader(faceRect);
    canvas.drawOval(faceRect, paint);

    final cheekPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.pinkPrimary.withValues(alpha: 0.22),
          Colors.transparent,
        ],
      ).createShader(faceRect);
    canvas.drawCircle(Offset(64 * scale, 91 * scale), 11 * scale, cheekPaint);
    canvas.drawCircle(Offset(116 * scale, 91 * scale), 11 * scale, cheekPaint);
  }

  void _drawHairFront(Canvas canvas, Size size, double scale) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF351426), Color(0xFF7A3157), Color(0xFF24101D)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final bang = Path()
      ..moveTo(51 * scale, 65 * scale)
      ..cubicTo(58 * scale, 31 * scale, 93 * scale, 23 * scale, 118 * scale,
          38 * scale)
      ..cubicTo(100 * scale, 41 * scale, 91 * scale, 55 * scale, 78 * scale,
          63 * scale)
      ..cubicTo(68 * scale, 69 * scale, 59 * scale, 68 * scale, 51 * scale,
          65 * scale)
      ..close();
    canvas.drawPath(bang, paint);

    final side = Path()
      ..moveTo(118 * scale, 39 * scale)
      ..cubicTo(142 * scale, 52 * scale, 143 * scale, 93 * scale, 128 * scale,
          118 * scale)
      ..cubicTo(123 * scale, 100 * scale, 126 * scale, 76 * scale, 118 * scale,
          39 * scale)
      ..close();
    canvas.drawPath(side, paint);
  }

  void _drawFeatures(Canvas canvas, Size size, double scale) {
    final eyePaint = Paint()..color = const Color(0xFF20141B);
    final blink = sin(tick * 2 * pi * 0.45) > 0.96 && !isSpeaking;
    final eyeHeight = blink ? 1.8 * scale : 6 * scale;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(73 * scale, 78 * scale),
        width: 11 * scale,
        height: eyeHeight,
      ),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(107 * scale, 78 * scale),
        width: 11 * scale,
        height: eyeHeight,
      ),
      eyePaint,
    );

    final eyeSpark = Paint()..color = Colors.white.withValues(alpha: 0.85);
    if (!blink) {
      canvas.drawCircle(Offset(76 * scale, 76 * scale), 1.8 * scale, eyeSpark);
      canvas.drawCircle(Offset(110 * scale, 76 * scale), 1.8 * scale, eyeSpark);
    }

    final browPaint = Paint()
      ..color = const Color(0xFF271122)
      ..strokeWidth = 2.2 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(65 * scale, 66 * scale),
      Offset(80 * scale, 64 * scale),
      browPaint,
    );
    canvas.drawLine(
      Offset(100 * scale, 64 * scale),
      Offset(115 * scale, 66 * scale),
      browPaint,
    );

    final nosePaint = Paint()
      ..color = const Color(0xFFB96854).withValues(alpha: 0.45)
      ..strokeWidth = 1.4 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final nose = Path()
      ..moveTo(91 * scale, 81 * scale)
      ..quadraticBezierTo(96 * scale, 92 * scale, 88 * scale, 95 * scale);
    canvas.drawPath(nose, nosePaint);

    final mouthPaint = Paint()
      ..color = const Color(0xFF9B2448)
      ..style = PaintingStyle.fill;
    final speakingOpen = isSpeaking ? 5 + sin(tick * 2 * pi * 7).abs() * 11 : 0;
    final listeningSmile = isListening ? 2.5 + soundLevel * 3 : 0.0;

    if (speakingOpen > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(90 * scale, 108 * scale),
            width: 22 * scale,
            height: speakingOpen * scale,
          ),
          Radius.circular(10 * scale),
        ),
        mouthPaint,
      );
      final teeth = Paint()..color = Colors.white.withValues(alpha: 0.9);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(90 * scale, 104 * scale),
            width: 17 * scale,
            height: 3.4 * scale,
          ),
          Radius.circular(2 * scale),
        ),
        teeth,
      );
    } else {
      final smilePaint = Paint()
        ..color = const Color(0xFF9B2448)
        ..strokeWidth = 2.4 * scale
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final smile = Path()
        ..moveTo(78 * scale, 105 * scale)
        ..quadraticBezierTo(90 * scale, (111 + listeningSmile) * scale,
            102 * scale, 105 * scale);
      canvas.drawPath(smile, smilePaint);
    }
  }

  void _drawStatusRing(Canvas canvas, Size size, double scale, double pulse) {
    final color = isProcessing
        ? AppColors.warning
        : isListening
            ? AppColors.listening
            : accent;
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.18 + pulse * 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * scale;

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      (82 + pulse * 4) * scale,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MayaAvatarPainter oldDelegate) {
    return oldDelegate.tick != tick ||
        oldDelegate.accent != accent ||
        oldDelegate.isSpeaking != isSpeaking ||
        oldDelegate.isListening != isListening ||
        oldDelegate.isProcessing != isProcessing ||
        oldDelegate.soundLevel != soundLevel;
  }
}
