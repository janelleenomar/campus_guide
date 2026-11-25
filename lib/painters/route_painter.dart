import 'package:flutter/material.dart';
import '../models/navigation_node.dart';

class RoutePainter extends CustomPainter {
  final List<NavigationNode> route;

  RoutePainter({required this.route});

  @override
  void paint(Canvas canvas, Size size) {
    if (route.length < 2) return;

    final routePaint = Paint()
      ..color = const Color(0xFF16A34A)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    path.moveTo(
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

    // Starting point
    final startPaint = Paint()
      ..color = Colors.blue;

    canvas.drawCircle(
      Offset(
        route.first.x * size.width,
        route.first.y * size.height,
      ),
      5,
      startPaint,
    );

    // Destination point
    final endPaint = Paint()
      ..color = Colors.red;

    canvas.drawCircle(
      Offset(
        route.last.x * size.width,
        route.last.y * size.height,
      ),
      5,
      endPaint,
    );
  }

  @override
  bool shouldRepaint(covariant RoutePainter oldDelegate) {
    return oldDelegate.route != route;
  }
}