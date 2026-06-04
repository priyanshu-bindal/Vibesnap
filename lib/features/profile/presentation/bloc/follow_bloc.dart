import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/profile_repository.dart';
import 'follow_event.dart';
import 'follow_state.dart';

class FollowBloc extends Bloc<FollowEvent, FollowState> {
  final ProfileRepository repository;

  FollowBloc({required this.repository}) : super(FollowInitial()) {
    on<ToggleFollowEvent>(_onToggleFollow);
  }

  Future<void> _onToggleFollow(
    ToggleFollowEvent event,
    Emitter<FollowState> emit,
  ) async {
    final newState = !event.currentlyFollowing;
    
    // 1. Optimistic UI update (immediately assume success)
    emit(FollowOptimisticUpdate(
      userId: event.userId,
      isFollowing: newState,
    ));

    // 2. Perform API call
    try {
      if (newState) {
        await repository.followUser(event.userId);
      } else {
        await repository.unfollowUser(event.userId);
      }
      // If successful, the optimistic state remains valid.
      // (Optional: emit a confirmed state if needed by the UI)
    } catch (e) {
      // 3. Rollback on failure
      emit(FollowError(
        userId: event.userId,
        originalState: event.currentlyFollowing,
        message: 'Failed to update follow status. Please try again.',
      ));
    }
  }
}
