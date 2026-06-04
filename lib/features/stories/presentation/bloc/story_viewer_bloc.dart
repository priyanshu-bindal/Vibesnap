import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/story_model.dart';
import 'story_viewer_event.dart';
import 'story_viewer_state.dart';

class StoryViewerBloc extends Bloc<StoryViewerEvent, StoryViewerState> {
  final ApiClient apiClient;

  StoryViewerBloc({
    required this.apiClient,
    required List<StoryUser> storyUsers,
    required int initialUserIndex,
  }) : super(StoryViewerState(
          storyUsers: storyUsers,
          currentUserIndex: initialUserIndex,
          currentSegmentIndex: 0,
        )) {
    on<NextSegmentEvent>(_onNextSegment);
    on<PreviousSegmentEvent>(_onPreviousSegment);
    on<NextUserEvent>(_onNextUser);
    on<PreviousUserEvent>(_onPreviousUser);
    on<PauseStoryEvent>((event, emit) => emit(state.copyWith(isPaused: true)));
    on<ResumeStoryEvent>((event, emit) => emit(state.copyWith(isPaused: false)));
    on<StoryViewedEvent>(_onStoryViewed);
  }

  void _onNextSegment(NextSegmentEvent event, Emitter<StoryViewerState> emit) {
    final user = state.storyUsers[state.currentUserIndex];
    if (state.currentSegmentIndex < user.stories.length - 1) {
      emit(state.copyWith(
        currentSegmentIndex: state.currentSegmentIndex + 1,
        isPaused: false,
      ));
    } else {
      add(NextUserEvent());
    }
  }

  void _onPreviousSegment(PreviousSegmentEvent event, Emitter<StoryViewerState> emit) {
    if (state.currentSegmentIndex > 0) {
      emit(state.copyWith(
        currentSegmentIndex: state.currentSegmentIndex - 1,
        isPaused: false,
      ));
    } else {
      add(PreviousUserEvent());
    }
  }

  void _onNextUser(NextUserEvent event, Emitter<StoryViewerState> emit) {
    if (state.currentUserIndex < state.storyUsers.length - 1) {
      emit(state.copyWith(
        currentUserIndex: state.currentUserIndex + 1,
        currentSegmentIndex: 0,
        isPaused: false,
      ));
    } else {
      // Reached the end. The UI can listen to this and pop.
      // We could add an isFinished flag, but UI checking index is fine.
    }
  }

  void _onPreviousUser(PreviousUserEvent event, Emitter<StoryViewerState> emit) {
    if (state.currentUserIndex > 0) {
      emit(state.copyWith(
        currentUserIndex: state.currentUserIndex - 1,
        currentSegmentIndex: 0,
        isPaused: false,
      ));
    } else {
      // At the very beginning, maybe just stay or pop.
      emit(state.copyWith(currentSegmentIndex: 0, isPaused: false));
    }
  }

  Future<void> _onStoryViewed(StoryViewedEvent event, Emitter<StoryViewerState> emit) async {
    try {
      await apiClient.dio.post('/v1/stories/${event.storyId}/view');
    } catch (e) {
      // Ignore background view tracking errors
    }
  }
}
