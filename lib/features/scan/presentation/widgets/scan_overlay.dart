import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scanner_app/core/services/motion_service.dart';

class ScanOverlay extends ConsumerStatefulWidget {
  const ScanOverlay({super.key});

  @override
  ConsumerState<ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends ConsumerState<ScanOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motionService = ref.watch(motionServiceProvider);
    
    return StreamBuilder<bool>(
      stream: motionService.isMovingStream,
      initialData: false,
      builder: (context, snapshot) {
        final isMoving = snapshot.data ?? false;
        
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: ReticlePainter(isMoving, _controller.value),
              child: Container(),
            );
          },
        );
      },
    );
  }
}

class ReticlePainter extends CustomPainter {
  final bool isMoving;
  final double pulse; // 0.0 to 1.0

  ReticlePainter(this.isMoving, this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final color = isMoving ? Colors.red.withOpacity(0.8) : Colors.green.withOpacity(0.8);
    
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = isMoving ? 3.0 : 2.0
      ..strokeCap = StrokeCap.round;

    // Pulse effect for stable state
    double radius = 60.0;
    if (!isMoving) {
      radius += (pulse * 5.0); // Breaths 60 -> 65
    } else {
      radius = 70.0; // Expanded when moving
    }
    
    // Draw Center Reticle (Corners)
    const double cornerLength = 20.0;
    
    // Top Left
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - radius, center.dy - radius + cornerLength)
        ..lineTo(center.dx - radius, center.dy - radius)
        ..lineTo(center.dx - radius + cornerLength, center.dy - radius),
      paint,
    );
    
    // Top Right
    canvas.drawPath(
      Path()
        ..moveTo(center.dx + radius - cornerLength, center.dy - radius)
        ..lineTo(center.dx + radius, center.dy - radius)
        ..lineTo(center.dx + radius, center.dy - radius + cornerLength),
      paint,
    );
    
    // Bottom Right
    canvas.drawPath(
      Path()
        ..moveTo(center.dx + radius, center.dy + radius - cornerLength)
        ..lineTo(center.dx + radius, center.dy + radius)
        ..lineTo(center.dx + radius - cornerLength, center.dy + radius),
      paint,
    );
    
    // Bottom Left
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - radius + cornerLength, center.dy + radius)
        ..lineTo(center.dx - radius, center.dy + radius)
        ..lineTo(center.dx - radius, center.dy + radius - cornerLength),
      paint,
    );
    
    // Center Dot
    final dotPaint = Paint()
      ..color = color.withOpacity(isMoving ? 0.5 : 1.0)
      ..style = PaintingStyle.fill;
      
    canvas.drawCircle(center, isMoving ? 2.0 : 3.0, dotPaint);
    
    // Warning Text if Moving
    if (isMoving) {
      final textSpan = TextSpan(
        text: 'HOLD STILL',
        style: TextStyle(
          color: Colors.red,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(blurRadius: 2, color: Colors.black, offset: Offset(1,1))],
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(center.dx - textPainter.width / 2, center.dy + radius + 10));
    }
  }

  @override
  bool shouldRepaint(covariant ReticlePainter oldDelegate) {
    return oldDelegate.isMoving != isMoving || oldDelegate.pulse != pulse;
  }
}
