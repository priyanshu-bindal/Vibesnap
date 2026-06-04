import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../stories/data/models/story_model.dart';

class StoryRing extends StatefulWidget {
  final StoryUser user;
  final bool isViewed;
  final VoidCallback onTap;

  const StoryRing({
    super.key,
    required this.user,
    required this.isViewed,
    required this.onTap,
  });

  @override
  State<StoryRing> createState() => _StoryRingState();
}

class _StoryRingState extends State<StoryRing> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (!widget.isViewed) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(StoryRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isViewed != widget.isViewed) {
      if (widget.isViewed) {
        _controller.stop();
      } else {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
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
                  // Outer Ring
                  if (widget.isViewed)
                    CustomPaint(
                      size: const Size(64, 64),
                      painter: _StaticRingPainter(color: Colors.grey.shade600),
                    )
                  else
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return CustomPaint(
                            size: const Size(64, 64),
                            painter: _GradientRingPainter(animationValue: _controller.value),
                          );
                        },
                      ),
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
                  Hero(
                    tag: 'story_avatar_${widget.user.id}',
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: ClipOval(
                        child: widget.user.profilePicture != null
                            ? CachedNetworkImage(
                                imageUrl: widget.user.profilePicture!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(color: Colors.grey.shade800),
                                errorWidget: (context, url, error) => _buildFallbackAvatar(context),
                              )
                            : _buildFallbackAvatar(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _truncateUsername(widget.user.username),
              style: TextStyle(
                fontSize: 11,
                color: widget.isViewed ? Colors.grey : Theme.of(context).colorScheme.onSurface,
              ),
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackAvatar(BuildContext context) {
    return Container(
      color: Colors.grey.shade800,
      alignment: Alignment.center,
      child: Text(
        widget.user.username.isNotEmpty ? widget.user.username[0].toUpperCase() : '?',
        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _truncateUsername(String name) {
    if (name.length > 8) {
      return '${name.substring(0, 8)}...';
    }
    return name;
  }
}

class _StaticRingPainter extends CustomPainter {
  final Color color;

  _StaticRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
      
    canvas.drawCircle(rect.center, size.width / 2 - 1, paint);
  }

  @override
  bool shouldRepaint(covariant _StaticRingPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _GradientRingPainter extends CustomPainter {
  final double animationValue;

  _GradientRingPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    // Story ring gradient — intentional hardcoded brand colours
    // matching Instagram-style gradient spec in docs/04_UIUX.md
    final gradient = SweepGradient(
      colors: const [
        Color(0xFFF09433),
        Color(0xFFE6683C),
        Color(0xFFDC2743),
        Color(0xFFCC2366),
        Color(0xFFBC1888),
        Color(0xFFF09433), // Wrap around to match the start color
      ],
      transform: GradientRotation(animationValue * 2 * pi),
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(rect.center, size.width / 2 - 1.5, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientRingPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
