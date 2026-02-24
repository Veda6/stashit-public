// lib/presentation/reels_feed/widgets/s_loading_animation.dart

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A custom loading animation that shows the app's "S" logo being filled
/// from the bottom upward — the logo image is revealed progressively.
class SLoadingAnimation extends StatefulWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const SLoadingAnimation({
    super.key,
    this.size = 48,
    this.color = Colors.white,
    this.strokeWidth = 3.5,
  });

  @override
  State<SLoadingAnimation> createState() => _SLoadingAnimationState();
}

class _SLoadingAnimationState extends State<SLoadingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  ui.Image? _logoImage;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
    _loadLogoImage();
  }

  Future<void> _loadLogoImage() async {
    try {
      final data = await rootBundle.load('assets/icons/1024_transperant.png');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: (widget.size * 3).toInt(),
        targetHeight: (widget.size * 3).toInt(),
      );
      final frame = await codec.getNextFrame();
      if (mounted) {
        setState(() => _logoImage = frame.image);
      }
    } catch (e) {
      debugPrint('Failed to load logo image for animation: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _logoImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          if (_logoImage == null) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _LogoFillPainter(
              progress: _controller.value,
              logoImage: _logoImage!,
            ),
          );
        },
      ),
    );
  }
}

class _LogoFillPainter extends CustomPainter {
  final double progress;
  final ui.Image logoImage;

  _LogoFillPainter({
    required this.progress,
    required this.logoImage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final srcRect = Rect.fromLTWH(
      0, 0,
      logoImage.width.toDouble(),
      logoImage.height.toDouble(),
    );
    final dstRect = Rect.fromLTWH(0, 0, w, h);

    // Animation phases:
    // 0.00 – 0.65: Fill rises from bottom to top
    // 0.65 – 0.80: Hold fully revealed
    // 0.80 – 1.00: Fade out and reset
    double fillLevel;
    double fullOpacity;

    if (progress < 0.65) {
      fillLevel = Curves.easeInOut.transform(progress / 0.65);
      fullOpacity = 1.0;
    } else if (progress < 0.80) {
      fillLevel = 1.0;
      fullOpacity = 1.0;
    } else {
      fillLevel = 1.0;
      fullOpacity = 1.0 - Curves.easeIn.transform((progress - 0.80) / 0.20);
    }

    // 1) Draw faint ghost of the full logo (always visible)
    final ghostPaint = Paint()
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: 0.15),
        BlendMode.modulate,
      );
    canvas.drawImageRect(logoImage, srcRect, dstRect, ghostPaint);

    // 2) Draw the revealed portion — clipped from bottom upward
    final fillY = h * (1.0 - fillLevel);

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, fillY, w, h));

    final fillPaint = Paint()
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: fullOpacity),
        BlendMode.modulate,
      );
    canvas.drawImageRect(logoImage, srcRect, dstRect, fillPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoFillPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
