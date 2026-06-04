import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lottie/lottie.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/post_model.dart';
import '../../../interaction/presentation/bloc/like_bloc.dart';
import '../../../interaction/presentation/bloc/like_event.dart';
import '../../../interaction/presentation/bloc/like_state.dart';
import '../../../interaction/presentation/bloc/save_bloc.dart';
import '../../../interaction/presentation/bloc/save_event.dart';
import '../../../interaction/presentation/bloc/save_state.dart';
import '../../../interaction/presentation/widgets/comment_bottom_sheet.dart';
import '../../../interaction/presentation/widgets/like_button.dart';

class PostCard extends StatefulWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with SingleTickerProviderStateMixin {
  late LikeBloc _likeBloc;
  late SaveBloc _saveBloc;
  
  bool _showHeartAnimation = false;
  Offset _heartPosition = Offset.zero;
  late AnimationController _heartAnimationController;

  @override
  void initState() {
    super.initState();
    _likeBloc = LikeBloc(apiClient: GetIt.I<ApiClient>());
    _saveBloc = SaveBloc(apiClient: GetIt.I<ApiClient>());
    
    _heartAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _likeBloc.close();
    _saveBloc.close();
    _heartAnimationController.dispose();
    super.dispose();
  }

  void _handleDoubleTapLike(TapDownDetails details, bool isCurrentlyLiked) {
    setState(() {
      _heartPosition = details.localPosition;
      _showHeartAnimation = true;
    });
    
    _heartAnimationController.forward(from: 0.0).then((_) {
      if (mounted) {
        setState(() {
          _showHeartAnimation = false;
        });
      }
    });

    if (!isCurrentlyLiked) {
      _likeBloc.add(ToggleLikeEvent(postId: widget.post.id, currentlyLiked: false));
    }
  }

  void _showComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentBottomSheet(postId: widget.post.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _likeBloc),
        BlocProvider.value(value: _saveBloc),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  backgroundImage: widget.post.user.profilePicture != null
                    ? CachedNetworkImageProvider('http://10.0.2.2:3000/uploads/${widget.post.user.profilePicture}')
                    : null,
                  child: widget.post.user.profilePicture == null
                    ? Icon(AppIcons.profileOutline, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant)
                    : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.post.user.username,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 14),
                      ),
                      if (widget.post.locationName != null)
                        Text(
                          widget.post.locationName!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(AppIcons.more),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          // 2. Media with Double Tap to Like
          BlocBuilder<LikeBloc, LikeState>(
            builder: (context, likeState) {
              final isLiked = likeState is LikeToggled ? likeState.isLiked : widget.post.isLikedByMe;
              
              return GestureDetector(
                onDoubleTapDown: (details) => _handleDoubleTapLike(details, isLiked),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 600),
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: widget.post.media.isNotEmpty && widget.post.media.first.mediaFile.url != null
                          ? CachedNetworkImage(
                              imageUrl: widget.post.media.first.mediaFile.url!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) => const Icon(Icons.error),
                            )
                          : Center(child: Icon(AppIcons.createPost, size: 48)),
                    ),
                    
                    if (_showHeartAnimation)
                      Positioned(
                        left: _heartPosition.dx - 50,
                        top: _heartPosition.dy - 50,
                        child: Icon(
                          AppIcons.heartFilled,
                          size: 100,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),

          // 3. Action Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                LikeButton(
                  postId: widget.post.id,
                  initialLikedState: widget.post.isLikedByMe,
                  initialLikeCount: widget.post.likeCount,
                ),
                const SizedBox(width: 16),
                _ActionButton(
                  icon: AppIcons.comment,
                  onTap: _showComments,
                ),
                const SizedBox(width: 16),
                _ActionButton(icon: AppIcons.share, onTap: () {}),
                const Spacer(),
                BlocBuilder<SaveBloc, SaveState>(
                  builder: (context, state) {
                    final isSaved = state is SaveToggled ? state.isSaved : widget.post.isSavedByMe;
                    return _ActionButton(
                      icon: isSaved ? AppIcons.bookmarkFilled : AppIcons.bookmarkOutline,
                      onTap: () {
                        _saveBloc.add(ToggleSaveEvent(postId: widget.post.id, currentlySaved: isSaved));
                      },
                    );
                  },
                ),
              ],
            ),
          ),



          // 5. Caption
          if (widget.post.caption != null && widget.post.caption!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: RichText(
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                  children: [
                    TextSpan(
                      text: '${widget.post.user.username} ',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: widget.post.caption),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),

          // 6. Timestamp
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Just now', // Replace with real time ago calculation
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        icon,
        size: 24,
        color: color ?? Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
