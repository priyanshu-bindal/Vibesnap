import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../data/models/story_model.dart';
import '../../../../core/constants/app_icons.dart';

class StoryUserHeader extends StatelessWidget {
  final StoryUser user;
  final StoryModel currentStory;

  const StoryUserHeader({
    super.key,
    required this.user,
    required this.currentStory,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Hero(
                tag: 'story_avatar_${user.id}',
                child: CircleAvatar(
                  radius: 16, // 32dp diameter
                  backgroundColor: Colors.grey.shade800,
                  backgroundImage: user.profilePicture != null
                      ? CachedNetworkImageProvider('http://10.0.2.2:3000/uploads/${user.profilePicture}')
                      : null,
                  child: user.profilePicture == null
                      ? Icon(AppIcons.profileOutline, size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                user.username,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timeago.format(currentStory.createdAt, locale: 'en_short'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          IconButton(
            icon: Icon(LucideIcons.x, color: Colors.white, size: 24),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
