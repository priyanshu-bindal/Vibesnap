import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/network/api_client.dart';
import '../bloc/reel_bloc.dart';
import '../bloc/reel_event.dart';
import '../bloc/reel_state.dart';
import '../widgets/reel_card.dart';

class ReelsFeedScreen extends StatefulWidget {
  const ReelsFeedScreen({super.key});

  @override
  State<ReelsFeedScreen> createState() => _ReelsFeedScreenState();
}

class _ReelsFeedScreenState extends State<ReelsFeedScreen> {
  late ReelBloc _reelBloc;
  final PageController _pageController = PageController();
  
  // Cache of VideoPlayerControllers
  final Map<int, VideoPlayerController> _controllers = {};
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _reelBloc = ReelBloc(apiClient: GetIt.I<ApiClient>())
      ..add(FetchReelsFeedEvent());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _reelBloc.close();
    // Dispose all initialized controllers
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    super.dispose();
  }

  void _onPageChanged(int index, int totalReels) {
    setState(() {
      _currentIndex = index;
    });

    // Fetch more if near the end
    if (index >= totalReels - 2) {
      _reelBloc.add(FetchReelsFeedEvent());
    }

    // Manage controllers: Pre-load current + next 2, dispose others
    final state = _reelBloc.state;
    if (state is ReelLoaded) {
      _manageControllers(index, state.reels);
    }
  }

  Future<void> _manageControllers(int currentIndex, List reels) async {
    // Determine which indices we should keep alive (current, next 1, next 2, prev 1)
    final indicesToKeep = {
      currentIndex - 1,
      currentIndex,
      currentIndex + 1,
      currentIndex + 2
    };

    // Dispose controllers that are out of bounds
    final keysToRemove = _controllers.keys.where((k) => !indicesToKeep.contains(k)).toList();
    for (final k in keysToRemove) {
      _controllers[k]?.dispose();
      _controllers.remove(k);
    }

    // Initialize missing controllers
    for (final idx in indicesToKeep) {
      if (idx >= 0 && idx < reels.length) {
        if (!_controllers.containsKey(idx)) {
          final url = reels[idx].videoMedia.url;
          if (url != null) {
            final controller = VideoPlayerController.networkUrl(Uri.parse(url));
            _controllers[idx] = controller;
            controller.initialize().then((_) {
              controller.setLooping(true);
              controller.setVolume(0.0); // Start muted by default
              if (mounted) setState(() {});
              
              // Auto-play if it's the current index
              if (idx == _currentIndex) {
                controller.play();
              }
            }).catchError((e) {
              debugPrint('Failed to initialize video: $e');
            });
          }
        } else {
          // If already exists, ensure it plays/pauses correctly
          if (idx == _currentIndex) {
            _controllers[idx]?.play();
          } else {
            _controllers[idx]?.pause();
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _reelBloc,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocConsumer<ReelBloc, ReelState>(
          listener: (context, state) {
            if (state is ReelLoaded && _controllers.isEmpty && state.reels.isNotEmpty) {
              _manageControllers(0, state.reels);
            }
          },
          builder: (context, state) {
            if (state is ReelInitial || (state is ReelLoading && _controllers.isEmpty)) {
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }

            if (state is ReelError && _controllers.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error, color: Colors.white, size: 48),
                    const SizedBox(height: 16),
                    Text(state.message, style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => _reelBloc.add(FetchReelsFeedEvent()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is ReelLoaded) {
              if (state.reels.isEmpty) {
                return const Center(child: Text("No reels found", style: TextStyle(color: Colors.white)));
              }

              return PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                pageSnapping: true,
                itemCount: state.reels.length,
                onPageChanged: (index) => _onPageChanged(index, state.reels.length),
                itemBuilder: (context, index) {
                  final reel = state.reels[index];
                  final controller = _controllers[index];

                  if (controller == null) {
                    // Still loading controller map or hasn't reached it yet
                    return Container(
                      color: Colors.black,
                      child: const Center(child: CircularProgressIndicator(color: Colors.white54)),
                    );
                  }

                  return ReelCard(
                    key: ValueKey(reel.id),
                    reel: reel,
                    controller: controller,
                    isPlaying: index == _currentIndex,
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
