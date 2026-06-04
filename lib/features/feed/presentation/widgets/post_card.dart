import 'package:flutter/material.dart';

import '../../../../core/constants/app_icons.dart';

class PostCard extends StatelessWidget {
  final int index;

  const PostCard({
    super.key,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18, // 36dp total
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Icon(
                  AppIcons.profileOutline,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'username_$index',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 14,
                          ),
                    ),
                    Text(
                      'Location $index',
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

        // 2. Media
        Container(
          width: double.infinity,
          height: index % 2 == 0 ? 400 : 300, // Simulate different aspect ratios
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: Icon(
              AppIcons.createPost,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        // 3. Action Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              _ActionButton(
                icon: index % 3 == 0 ? AppIcons.heartFilled : AppIcons.heartOutline,
                color: index % 3 == 0 ? Theme.of(context).colorScheme.secondary : null,
              ),
              const SizedBox(width: 16),
              _ActionButton(icon: AppIcons.comment),
              const SizedBox(width: 16),
              _ActionButton(icon: AppIcons.share),
              const Spacer(),
              _ActionButton(icon: AppIcons.bookmarkOutline),
            ],
          ),
        ),

        // 4. Like count
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            '${(index * 123) + 42} likes',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
          ),
        ),
        const SizedBox(height: 6),

        // 5. Caption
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
                  text: 'username_$index ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const TextSpan(
                  text: 'This is a sample caption for the post. It can be long and will truncate after two lines to keep the UI clean.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),

        // 6. Timestamp
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            '${index + 1} hours ago',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color? color;

  const _ActionButton({required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Icon(
        icon,
        size: 24,
        color: color ?? Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
