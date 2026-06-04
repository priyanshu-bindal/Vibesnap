import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import 'like_event.dart';
import 'like_state.dart';

class LikeBloc extends Bloc<LikeEvent, LikeState> {
  final ApiClient _apiClient;

  LikeBloc({required ApiClient apiClient})
      : _apiClient = apiClient,
        super(LikeInitial()) {
    on<ToggleLikeEvent>(_onToggleLike);
  }

  Future<void> _onToggleLike(ToggleLikeEvent event, Emitter<LikeState> emit) async {
    final newState = !event.currentlyLiked;
    
    // Optimistic UI update
    emit(LikeToggled(postId: event.postId, isLiked: newState));

    try {
      if (newState) {
        await _apiClient.dio.post('/v1/posts/${event.postId}/like');
      } else {
        await _apiClient.dio.delete('/v1/posts/${event.postId}/like');
      }
    } catch (e) {
      // Rollback on failure
      emit(LikeError(
        postId: event.postId,
        message: 'Failed to update like status',
        fallbackState: event.currentlyLiked,
      ));
    }
  }
}
