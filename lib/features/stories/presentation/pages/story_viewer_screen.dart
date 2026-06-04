import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/network/api_client.dart';
import '../../data/models/story_model.dart';
import '../bloc/story_viewer_bloc.dart';
import '../bloc/story_viewer_event.dart';
import '../bloc/story_viewer_state.dart';
import '../widgets/story_progress_bars.dart';
import '../widgets/story_user_header.dart';

class StoryViewerScreen extends StatelessWidget {
  final List<StoryUser> storyUsers;
  final int initialUserIndex;

  const StoryViewerScreen({
    super.key,
    required this.storyUsers,
    required this.initialUserIndex,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StoryViewerBloc(
        apiClient: di.sl<ApiClient>(),
        storyUsers: storyUsers,
        initialUserIndex: initialUserIndex,
      ),
      child: const _StoryViewerBody(),
    );
  }
}

class _StoryViewerBody extends StatefulWidget {
  const _StoryViewerBody();

  @override
  State<_StoryViewerBody> createState() => _StoryViewerBodyState();
}

class _StoryViewerBodyState extends State<_StoryViewerBody> {
  late PageController _pageController;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<StoryViewerBloc>();
    _pageController = PageController(initialPage: bloc.state.currentUserIndex);
    _initializeMedia(bloc.state);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  void _initializeMedia(StoryViewerState state) {
    final user = state.storyUsers[state.currentUserIndex];
    final story = user.stories[state.currentSegmentIndex];

    _videoController?.dispose();
    _videoController = null;

    if (story.media.type == 'video' && story.media.url.isNotEmpty) {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(story.media.url))
        ..initialize().then((_) {
          if (mounted) {
            _videoController!.setVolume(0); // muted by default
            if (!state.isPaused) {
              _videoController!.play();
            }
            setState(() {});
          }
        });
    }

    context.read<StoryViewerBloc>().add(StoryViewedEvent(story.id));
  }

  void _onTapUp(TapUpDetails details, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bloc = context.read<StoryViewerBloc>();

    if (details.globalPosition.dx < screenWidth / 2) {
      bloc.add(PreviousSegmentEvent());
    } else {
      bloc.add(NextSegmentEvent());
    }
  }

  void _onVerticalDragEnd(DragEndDetails details, BuildContext context) {
    if ((details.primaryVelocity ?? 0) > 300) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocConsumer<StoryViewerBloc, StoryViewerState>(
        listenWhen: (previous, current) {
          return previous.currentUserIndex != current.currentUserIndex ||
                 previous.currentSegmentIndex != current.currentSegmentIndex ||
                 previous.isPaused != current.isPaused;
        },
        listener: (context, state) {
          final previous = context.read<StoryViewerBloc>().state;
          if (previous.currentUserIndex != state.currentUserIndex) {
            _pageController.animateToPage(
              state.currentUserIndex,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
          
          if (previous.currentUserIndex != state.currentUserIndex ||
              previous.currentSegmentIndex != state.currentSegmentIndex) {
            _initializeMedia(state);
          }

          if (previous.isPaused != state.isPaused && _videoController != null) {
            if (state.isPaused) {
              _videoController!.pause();
            } else {
              _videoController!.play();
            }
          }
        },
        builder: (context, state) {
          return PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              if (index > state.currentUserIndex) {
                context.read<StoryViewerBloc>().add(NextUserEvent());
              } else if (index < state.currentUserIndex) {
                context.read<StoryViewerBloc>().add(PreviousUserEvent());
              }
            },
            itemCount: state.storyUsers.length,
            itemBuilder: (context, pageIndex) {
              if (pageIndex != state.currentUserIndex) {
                return const SizedBox(); // Only render current user fully to save resources
              }

              final user = state.storyUsers[state.currentUserIndex];
              final story = user.stories[state.currentSegmentIndex];
              final isVideo = story.media.type == 'video';
              final duration = isVideo && _videoController != null && _videoController!.value.isInitialized
                  ? _videoController!.value.duration
                  : Duration(seconds: story.media.durationSeconds);

              return GestureDetector(
                onTapUp: (details) => _onTapUp(details, context),
                onLongPressStart: (_) => context.read<StoryViewerBloc>().add(PauseStoryEvent()),
                onLongPressEnd: (_) => context.read<StoryViewerBloc>().add(ResumeStoryEvent()),
                onVerticalDragEnd: (details) => _onVerticalDragEnd(details, context),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Layer 1: Media
                    if (isVideo && _videoController != null)
                      FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: _videoController!.value.size.width,
                          height: _videoController!.value.size.height,
                          child: VideoPlayer(_videoController!),
                        ),
                      )
                    else if (!isVideo && story.media.url.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: story.media.url,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(color: Colors.grey.shade900),
                        errorWidget: (context, url, error) => const Center(child: Icon(Icons.error, color: Colors.white)),
                      )
                    else
                      Container(color: Colors.black),

                    // Layer 2: Top gradient
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 120,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.4),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Layer 3: Bottom gradient
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 100,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.3),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Layer 4 & 5: Top UI (Progress Bars & Header)
                    SafeArea(
                      child: Column(
                        children: [
                          StoryProgressBars(
                            segmentCount: user.stories.length,
                            currentSegmentIndex: state.currentSegmentIndex,
                            segmentDuration: duration,
                            isPaused: state.isPaused,
                          ),
                          StoryUserHeader(
                            user: user,
                            currentStory: story,
                          ),
                          const Spacer(),
                          
                          // Layer 6: Reply Bar
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1),
                                    ),
                                    child: const TextField(
                                      style: TextStyle(color: Colors.white, fontSize: 13),
                                      decoration: InputDecoration(
                                        hintText: 'Send message...',
                                        hintStyle: TextStyle(color: Colors.white70),
                                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        filled: false,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  height: 44,
                                  width: 44,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Message sent')),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
