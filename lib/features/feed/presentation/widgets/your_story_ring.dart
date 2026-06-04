import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class YourStoryRing extends StatelessWidget {
  const YourStoryRing({super.key});

  @override
  Widget build(BuildContext context) {
    // Assuming AuthBloc provides current user info. 
    // If not, we can use a dummy or generic avatar.
    final authState = context.watch<AuthBloc>().state;
    String? profileUrl;
    
    // Simplistic fallback for user avatar if not available in AuthState
    // We will just use the fallback circle avatar for this implementation
    
    return GestureDetector(
      onTap: () => context.push('/create/story'),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Dashed Border
                  CustomPaint(
                    size: const Size(64, 64),
                    painter: _DashedRingPainter(color: Colors.grey.shade400),
                  ),
                  
                  // White gap
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      shape: BoxShape.circle,
                    ),
                  ),

                  // Avatar
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: ClipOval(
                      child: Container(
                        color: Colors.grey.shade800,
                        alignment: Alignment.center,
                        child: const Icon(Icons.person, color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                  
                  // Plus Badge
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF), // Brand Purple
                        shape: BoxShape.circle,
                        border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
                      ),
                      child: const Center(
                        child: Icon(Icons.add, color: Colors.white, size: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Your story',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  final Color color;

  _DashedRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final double radius = size.width / 2 - 1;
    final double circumference = 2 * 3.141592653589793 * radius;
    
    // Dash: 4dp drawn, 3dp gap = 7dp total per segment
    final double dashLength = 4.0;
    final double gapLength = 3.0;
    final int dashCount = (circumference / (dashLength + gapLength)).floor();
    
    final double sweepAngle = (dashLength / circumference) * 2 * 3.141592653589793;
    final double gapAngle = (gapLength / circumference) * 2 * 3.141592653589793;

    double startAngle = -3.141592653589793 / 2; // Start at top

    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRingPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
