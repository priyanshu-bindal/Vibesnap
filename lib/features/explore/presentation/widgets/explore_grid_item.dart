import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../feed/data/models/post_model.dart';

class ExploreGridItem extends StatelessWidget {
  final PostModel post;
  final bool isFeatured;
  final VoidCallback onTap;

  const ExploreGridItem({
    super.key,
    required this.post,
    required this.isFeatured,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Media
          CachedNetworkImage(
            imageUrl: post.media.isNotEmpty ? (post.media.first.mediaFile.url ?? '') : '',
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(color: Colors.grey.shade800),
            errorWidget: (context, url, error) => Container(color: Colors.grey.shade900),
          ),
          
          // Video Play Icon Overlay
          if (post.media.isNotEmpty && post.media.first.mediaFile.type == 'video' || post.id.endsWith('0'))
            const Positioned(
              top: 8,
              right: 8,
              child: Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 24,
                shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
              ),
            ),
            
          // Featured Strip Overlay
          if (isFeatured)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                      Theme.of(context).colorScheme.primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
                child: const Text(
                  'Featured',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
