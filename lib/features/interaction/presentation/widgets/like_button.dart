import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/constants/app_icons.dart';
import '../bloc/like_bloc.dart';
import '../bloc/like_event.dart';
import '../bloc/like_state.dart';

class LikeButton extends StatefulWidget {
  final String postId;
  final bool initialLikedState;
  final int initialLikeCount;
  
  final bool isVertical;
  
  /// Callback if the parent wants to handle UI updates when state changes
  final void Function(bool isLiked)? onLikeToggled;

  const LikeButton({
    super.key,
    required this.postId,
    required this.initialLikedState,
    required this.initialLikeCount,
    this.isVertical = false,
    this.onLikeToggled,
  });

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> with TickerProviderStateMixin {
  late bool _isLiked;
  late int _likeCount;

  // Lottie Animation Controller
  late final AnimationController _lottieController;

  // Scale Pulse Animation Controller (for the like count)
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.initialLikedState;
    _likeCount = widget.initialLikeCount;

    _lottieController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0).chain(CurveTween(curve: Curves.easeInCubic)), weight: 50),
    ]).animate(_scaleController);
  }

  @override
  void dispose() {
    _lottieController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _handleTap() {
    final newState = !_isLiked;
    
    // Optimistic internal state update
    setState(() {
      _isLiked = newState;
      if (_isLiked) {
        _likeCount++;
      } else {
        _likeCount--;
      }
    });

    widget.onLikeToggled?.call(newState);

    // Trigger animations if becoming liked
    if (newState) {
      if (!MediaQuery.disableAnimationsOf(context)) {
        _lottieController.forward(from: 0.0);
      }
      _scaleController.forward(from: 0.0);
    } else {
      _lottieController.stop();
      _lottieController.reset();
    }

    // Fire event to bloc
    context.read<LikeBloc>().add(
      ToggleLikeEvent(
        postId: widget.postId,
        currentlyLiked: !newState, // Pass the previous state
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    // Sync with Bloc state (in case of rollback)
    return BlocListener<LikeBloc, LikeState>(
      listenWhen: (previous, current) => current is LikeError && current.postId == widget.postId,
      listener: (context, state) {
        if (state is LikeError) {
          // Rollback local state
          setState(() {
            _isLiked = state.fallbackState;
            if (_isLiked) {
              _likeCount++;
            } else {
              _likeCount--;
            }
          });
          widget.onLikeToggled?.call(_isLiked);
          if (!_isLiked) {
             _lottieController.stop();
             _lottieController.reset();
          }
        }
      },
      child: widget.isVertical
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIcon(disableAnimations),
              if (_likeCount > 0) ...[
                const SizedBox(height: 4),
                _buildCount(),
              ],
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIcon(disableAnimations),
              if (_likeCount > 0) ...[
                const SizedBox(width: 4),
                _buildCount(),
              ],
            ],
          ),
    );
  }

  Widget _buildIcon(bool disableAnimations) {
    return SizedBox(
      width: 44,
      height: 44,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _handleTap,
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: _isLiked
                ? (disableAnimations
                    ? Icon(AppIcons.heartFilled, size: 24, color: const Color(0xFFFF6584))
                    : Lottie.asset(
                        'assets/animations/like_button.lottie',
                        controller: _lottieController,
                        fit: BoxFit.contain,
                      ))
                : Icon(
                    AppIcons.heartOutline,
                    size: 24,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCount() {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Text(
        '$_likeCount',
        style: widget.isVertical 
            ? const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)
            : Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
      ),
    );
  }
}
