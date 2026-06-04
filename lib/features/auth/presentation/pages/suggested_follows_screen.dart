import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class SuggestedUser {
  final String id;
  final String displayName;
  final String username;
  final String bioSnippet;
  final String avatarUrl;

  SuggestedUser({
    required this.id,
    required this.displayName,
    required this.username,
    required this.bioSnippet,
    required this.avatarUrl,
  });
}

class SuggestedFollowsScreen extends StatefulWidget {
  const SuggestedFollowsScreen({super.key});

  @override
  State<SuggestedFollowsScreen> createState() => _SuggestedFollowsScreenState();
}

class _SuggestedFollowsScreenState extends State<SuggestedFollowsScreen> {
  final List<SuggestedUser> _suggestedUsers = [
    SuggestedUser(
      id: '1',
      displayName: 'Alex Rivers',
      username: 'arivers_photo',
      bioSnippet: 'Capturing light & shadows ✨',
      avatarUrl: 'https://i.pravatar.cc/150?u=1',
    ),
    SuggestedUser(
      id: '2',
      displayName: 'Jordan Lee',
      username: 'jordan_travels',
      bioSnippet: 'Digital nomad exploring the world.',
      avatarUrl: 'https://i.pravatar.cc/150?u=2',
    ),
    SuggestedUser(
      id: '3',
      displayName: 'Mia Wong',
      username: 'mia.codes',
      bioSnippet: 'Tech enthusiast and coffee lover ☕️',
      avatarUrl: 'https://i.pravatar.cc/150?u=3',
    ),
    SuggestedUser(
      id: '4',
      displayName: 'Sam Taylor',
      username: 'sam_t_fit',
      bioSnippet: 'Fitness coach | Daily workouts 💪',
      avatarUrl: 'https://i.pravatar.cc/150?u=4',
    ),
    SuggestedUser(
      id: '5',
      displayName: 'Elena Rostova',
      username: 'elena_art',
      bioSnippet: 'Watercolor artist based in NYC.',
      avatarUrl: 'https://i.pravatar.cc/150?u=5',
    ),
  ];

  final Set<String> _followingIds = {};

  void _toggleFollow(String id) {
    setState(() {
      if (_followingIds.contains(id)) {
        _followingIds.remove(id);
      } else {
        _followingIds.add(id);
      }
    });
  }

  void _followAll() {
    setState(() {
      _followingIds.addAll(_suggestedUsers.map((u) => u.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('People you might like'),
        automaticallyImplyLeading: false, // Prevent going back
        actions: [
          TextButton(
            onPressed: _followAll,
            child: Text(
              'Follow All',
              style: TextStyle(
                color: AppColors.brandPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _suggestedUsers.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final user = _suggestedUsers[index];
                final isFollowing = _followingIds.contains(user.id);

                return Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: NetworkImage(user.avatarUrl),
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '@${user.username}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              user.bioSnippet,
                              style: theme.textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      ElevatedButton(
                        onPressed: () => _toggleFollow(user.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFollowing ? theme.colorScheme.surfaceContainerHighest : AppColors.brandPurple,
                          foregroundColor: isFollowing ? theme.textTheme.bodyMedium?.color : AppColors.white,
                          elevation: 0,
                          minimumSize: const Size(90, 36),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          isFollowing ? 'Following' : 'Follow',
                          style: TextStyle(
                            fontWeight: isFollowing ? FontWeight.w500 : FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPurple,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
