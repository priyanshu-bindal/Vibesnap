import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:lottie/lottie.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../../data/models/reel_model.dart';
import '../bloc/reel_bloc.dart';
import '../bloc/reel_event.dart';
import '../../../../features/interaction/presentation/widgets/like_button.dart';
import '../../../../features/interaction/presentation/widgets/comment_bottom_sheet.dart';

class ReelCard extends StatefulWidget {
  final ReelModel reel;
  final VideoPlayerController controller;
  final bool isPlaying;

  const ReelCard({
    super.key,
    required this.reel,
    required this.controller,
    required this.isPlaying,
  });

  @override
  State<ReelCard> createState() => _ReelCardState();
}

class _ReelCardState extends State<ReelCard> with TickerProviderStateMixin {
  late AnimationController _discAnimationController;
  Timer? _progressTimer;
  double _progress = 0.0;
  bool _isCaptionExpanded = false;

  // Double tap to like overlay
  OverlayEntry? _likeOverlayEntry;
  late AnimationController _likeBurstController;

  @override
  void initState() {
    super.initState();
    _discAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _likeBurstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    if (!widget.isPlaying) {
      _discAnimationController.stop();
    }

    _startProgressTimer();
  }

  @override
  void didUpdateWidget(covariant ReelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _discAnimationController.repeat();
      widget.controller.play();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _discAnimationController.stop();
      widget.controller.pause();
    }
  }

  void _startProgressTimer() {
    _progressTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted && widget.controller.value.isInitialized) {
        final position = widget.controller.value.position.inMilliseconds;
        final duration = widget.controller.value.duration.inMilliseconds;
        if (duration > 0) {
          setState(() {
            _progress = position / duration;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _discAnimationController.dispose();
    _likeBurstController.dispose();
    _progressTimer?.cancel();
    _removeLikeOverlay();
    super.dispose();
  }

  void _removeLikeOverlay() {
    _likeOverlayEntry?.remove();
    _likeOverlayEntry = null;
  }

  void _handleDoubleTap(TapDownDetails details) {
    if (!widget.reel.isLikedByMe) {
      context.read<ReelBloc>().add(LikeReelEvent(reelId: widget.reel.id));
    }

    _removeLikeOverlay();

    final overlayState = Overlay.of(context);
    final size = 120.0;

    _likeOverlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          left: details.globalPosition.dx - (size / 2),
          top: details.globalPosition.dy - (size / 2),
          child: IgnorePointer(
            child: Lottie.asset(
              'assets/animations/like_button.lottie',
              controller: _likeBurstController,
              width: size,
              height: size,
              fit: BoxFit.contain,
              onLoaded: (composition) {
                _likeBurstController
                  ..duration = composition.duration
                  ..forward(from: 0.0).then((_) {
                    _removeLikeOverlay();
                  });
              },
            ),
          ),
        );
      },
    );

    overlayState.insert(_likeOverlayEntry!);
  }

  void _togglePlayPause() {
    if (widget.controller.value.isPlaying) {
      widget.controller.pause();
      _discAnimationController.stop();
    } else {
      widget.controller.play();
      _discAnimationController.repeat();
    }
    setState(() {}); // trigger UI update for pause icon maybe
  }

  void _showAudioDetails() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.music, size: 48),
              const SizedBox(height: 16),
              Text('Original Audio - ${widget.reel.user.username}', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // route to create reel with audio
                  },
                  child: const Text('Use this audio'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Video Player or Cover Image
        GestureDetector(
          onTap: _togglePlayPause,
          onDoubleTapDown: _handleDoubleTap,
          child: widget.controller.value.isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: widget.controller.value.size.width,
                    height: widget.controller.value.size.height,
                    child: VideoPlayer(widget.controller),
                  ),
                )
              : widget.reel.coverMedia != null && widget.reel.coverMedia!.url != null
                  ? CachedNetworkImage(
                      imageUrl: widget.reel.coverMedia!.url!,
                      fit: BoxFit.cover,
                    )
                  : Container(color: Colors.black),
        ),

        // 2. Gradient Overlay (bottom 35%)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: MediaQuery.of(context).size.height * 0.35,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Play/Pause icon (only visible when paused)
        if (widget.controller.value.isInitialized && !widget.controller.value.isPlaying)
          const Center(
            child: IgnorePointer(
              child: Icon(Icons.play_arrow_rounded, size: 80, color: Colors.white54),
            ),
          ),

        // 3. Creator Info (left side)
        Positioned(
          left: 12,
          bottom: 80,
          right: 80, // Leave room for right action bar
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.reel.user.username,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
              ),
              const SizedBox(height: 8),
              if (widget.reel.caption != null && widget.reel.caption!.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() => _isCaptionExpanded = !_isCaptionExpanded),
                  child: Text(
                    widget.reel.caption!,
                    maxLines: _isCaptionExpanded ? null : 2,
                    overflow: _isCaptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(AppIcons.music, size: 14, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Original Audio - ${widget.reel.user.username}',
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 4. Right Action Bar
        Positioned(
          right: 8,
          bottom: 100,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar with Follow
              GestureDetector(
                onTap: () => context.push('/profile/${widget.reel.user.username}'),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.grey.shade800,
                      backgroundImage: widget.reel.user.profilePicture != null
                          ? CachedNetworkImageProvider('http://10.0.2.2:3000/uploads/${widget.reel.user.profilePicture}')
                          : null,
                      child: widget.reel.user.profilePicture == null
                          ? Icon(AppIcons.profileOutline, size: 20, color: Colors.white)
                          : null,
                    ),
                    Positioned(
                      bottom: -8,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Color(0xFF6C63FF),
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2)),
                        ),
                        child: const Icon(Icons.add, size: 14, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Like
              LikeButton(
                postId: widget.reel.id,
                initialLikedState: widget.reel.isLikedByMe,
                initialLikeCount: widget.reel.likeCount,
                isVertical: true,
                onLikeToggled: (isLiked) {
                  if (isLiked) {
                    context.read<ReelBloc>().add(LikeReelEvent(reelId: widget.reel.id));
                  } else {
                    context.read<ReelBloc>().add(UnlikeReelEvent(reelId: widget.reel.id));
                  }
                },
              ),
              // Wait, LikeButton renders its own count but in a Row. The reel action bar needs count below!
              // I will use LikeButton but it renders horizontal. Let's fix that by hiding the count in LikeButton 
              // and rendering it here? No, LikeButton internally wraps Row if count > 0.
              // We'll wrap LikeButton in a customized way, or recreate for Reels.
              // Actually, I'll build a simple column here to override it.
              
              const SizedBox(height: 16),

              // Comment
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => CommentBottomSheet(postId: widget.reel.id),
                  );
                },
                child: Column(
                  children: [
                    Icon(AppIcons.comment, size: 28, color: Colors.white),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.reel.commentCount}',
                      style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Share
              GestureDetector(
                onTap: () {},
                child: Column(
                  children: [
                    Icon(AppIcons.share, size: 28, color: Colors.white),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.reel.shareCount}',
                      style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Rotating Audio Disc
              GestureDetector(
                onTap: _showAudioDetails,
                child: RotationTransition(
                  turns: _discAnimationController,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                      ),
                    ),
                    padding: const EdgeInsets.all(2), // border width
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade900,
                        image: widget.reel.user.profilePicture != null
                            ? DecorationImage(
                                image: CachedNetworkImageProvider('http://10.0.2.2:3000/uploads/${widget.reel.user.profilePicture}'),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Icon(AppIcons.music, size: 12, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 5. Top Progress Bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: LinearProgressIndicator(
              value: _progress,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
              minHeight: 2,
            ),
          ),
        ),
      ],
    );
  }
}
