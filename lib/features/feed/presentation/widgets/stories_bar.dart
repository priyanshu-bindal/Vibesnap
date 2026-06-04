import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'story_ring.dart';
import 'your_story_ring.dart';
import '../../../stories/presentation/bloc/stories_feed_bloc.dart';
import '../../../stories/presentation/bloc/stories_feed_state.dart';
import '../../../stories/presentation/pages/story_viewer_screen.dart';
import '../../../stories/presentation/bloc/stories_feed_event.dart';

class StoriesBar extends StatelessWidget {
  const StoriesBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: Stack(
        children: [
          BlocBuilder<StoriesFeedBloc, StoriesFeedState>(
            builder: (context, state) {
              if (state is StoriesFeedLoading || state is StoriesFeedInitial) {
                return _buildLoading();
              }
              
              if (state is StoriesFeedLoaded) {
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 12, right: 40), // Extra right padding for gradient fade
                  itemCount: state.stories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return const Padding(
                        padding: EdgeInsets.only(right: 8.0),
                        child: YourStoryRing(),
                      );
                    }
                    
                    final userIndex = index - 1;
                    final user = state.stories[userIndex];
                    final isViewed = state.viewedUserIds.contains(user.id);
                    
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: StoryRing(
                        user: user,
                        isViewed: isViewed,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StoryViewerScreen(
                                storyUsers: state.stories,
                                initialUserIndex: userIndex,
                              ),
                            ),
                          ).then((_) {
                            if (context.mounted) {
                              context.read<StoriesFeedBloc>().add(StoryViewedEvent(user.id));
                            }
                          });
                        },
                      ),
                    );
                  },
                );
              }
              
              return const SizedBox();
            },
          ),
          
          // Fade gradient at right edge
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 32,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Theme.of(context).colorScheme.surface.withValues(alpha: 0.0),
                      Theme.of(context).colorScheme.surface,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 12, right: 8),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: SizedBox(
            width: 72,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade800,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 48,
                  height: 8,
                  color: Colors.grey.shade800,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
