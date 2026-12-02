import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class CanvasBackground extends StatelessWidget {
  const CanvasBackground({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppColors.darkBackgroundGradient,
      ),
      child: Stack(
        children: [
          Positioned(
            top: ScreenSize.height(context, 0.14),
            left: ScreenSize.width(context, 0.13),
            child: _CanvasStar(size: ScreenSize.width(context, 0.006)),
          ),
          Positioned(
            top: ScreenSize.height(context, 0.25),
            right: ScreenSize.width(context, 0.11),
            child: _CanvasStar(size: ScreenSize.width(context, 0.005)),
          ),
          Positioned(
            top: ScreenSize.height(context, 0.43),
            right: ScreenSize.width(context, 0.19),
            child: _CanvasStar(size: ScreenSize.width(context, 0.007)),
          ),
          Positioned(
            top: ScreenSize.height(context, 0.55),
            right: ScreenSize.width(context, 0.37),
            child: _CanvasStar(size: ScreenSize.width(context, 0.006)),
          ),
          Positioned(
            top: ScreenSize.height(context, 0.66),
            left: ScreenSize.width(context, 0.09),
            child: _CanvasStar(size: ScreenSize.width(context, 0.007)),
          ),
          child,
        ],
      ),
    );
  }
}

class CanvasConnectorLines extends StatelessWidget {
  const CanvasConnectorLines({
    required this.centers,
    super.key,
  });

  final List<Offset> centers;

  @override
  Widget build(BuildContext context) {
    if (centers.length < 2) return const SizedBox.shrink();

    return IgnorePointer(
      child: CustomPaint(
        painter: _ConnectorLinesPainter(centers: centers),
      ),
    );
  }
}

class _CanvasStar extends StatelessWidget {
  const _CanvasStar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.darkText,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _ConnectorLinesPainter extends CustomPainter {
  const _ConnectorLinesPainter({required this.centers});

  final List<Offset> centers;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.dottedLine.withValues(alpha: 0.65)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < centers.length - 1; i++) {
      final start = centers[i];
      final end = centers[i + 1];
      final mid = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
      final dx = end.dx - start.dx;
      final dy = end.dy - start.dy;
      final control = Offset(
        mid.dx - dy * 0.14,
        mid.dy + dx * 0.14,
      );

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

      _drawDashedPath(canvas, path, paint);
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    const dashLength = 4.0;
    const gapLength = 6.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectorLinesPainter oldDelegate) {
    if (oldDelegate.centers.length != centers.length) return true;
    for (var i = 0; i < centers.length; i++) {
      if (oldDelegate.centers[i] != centers[i]) return true;
    }
    return false;
  }
}
