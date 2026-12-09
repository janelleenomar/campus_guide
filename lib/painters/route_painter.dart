
import 'package:flutter/material.dart';

import '../models/navigation_node.dart';

class RoutePainter extends CustomPainter {
  final List<NavigationNode> route;
  final List<NavigationNode> debugNodes;
  final bool showDebugNodes;
  final bool showDebugLabels;

  RoutePainter({
    required this.route,
    this.debugNodes = const [],
    this.showDebugNodes = false,
    this.showDebugLabels = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (showDebugNodes) {
      _paintDebugNodes(canvas, size);
    }

    if (route.isEmpty) return;

    final routePaint = Paint()
      ..color = const Color(0xFF16A34A)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(
        route.first.x * size.width,
        route.first.y * size.height,
      );

    for (final node in route.skip(1)) {
      path.lineTo(
        node.x * size.width,
        node.y * size.height,
      );
    }

    canvas.drawPath(path, routePaint);

    final startPaint = Paint()..color = Colors.blue;
    final endPaint = Paint()..color = Colors.red;

    canvas.drawCircle(
      Offset(
        route.first.x * size.width,
        route.first.y * size.height,
      ),
      6,
      startPaint,
    );

    canvas.drawCircle(
      Offset(
        route.last.x * size.width,
        route.last.y * size.height,
      ),
      6,
      endPaint,
    );
  }

  void _paintDebugNodes(Canvas canvas, Size size) {
    final nodePaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;

    const labelStyle = TextStyle(
      color: Colors.black,
      fontSize: 8,
      fontWeight: FontWeight.w700,
    );

    for (final node in debugNodes) {
      final offset = Offset(
        node.x * size.width,
        node.y * size.height,
      );

      canvas.drawCircle(offset, 3, nodePaint);

      if (!showDebugLabels) continue;

      final textPainter = TextPainter(
        text: TextSpan(
          text: node.id,
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        offset + const Offset(5, -5),
      );

      textPainter.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant RoutePainter oldDelegate) {
    return oldDelegate.route != route ||
        oldDelegate.debugNodes != debugNodes ||
        oldDelegate.showDebugNodes != showDebugNodes ||
        oldDelegate.showDebugLabels != showDebugLabels;
  }
}
