import 'package:equatable/equatable.dart';
import '../../data/models/story_model.dart';

class StoryViewerState extends Equatable {
  final List<StoryUser> storyUsers;
  final int currentUserIndex;
  final int currentSegmentIndex;
  final bool isPaused;
  final bool isLoading;

  const StoryViewerState({
    required this.storyUsers,
    required this.currentUserIndex,
    required this.currentSegmentIndex,
    this.isPaused = false,
    this.isLoading = false,
  });

  StoryViewerState copyWith({
    List<StoryUser>? storyUsers,
    int? currentUserIndex,
    int? currentSegmentIndex,
    bool? isPaused,
    bool? isLoading,
  }) {
    return StoryViewerState(
      storyUsers: storyUsers ?? this.storyUsers,
      currentUserIndex: currentUserIndex ?? this.currentUserIndex,
      currentSegmentIndex: currentSegmentIndex ?? this.currentSegmentIndex,
      isPaused: isPaused ?? this.isPaused,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        storyUsers,
        currentUserIndex,
        currentSegmentIndex,
        isPaused,
        isLoading,
      ];
}
