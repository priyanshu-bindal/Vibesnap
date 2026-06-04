import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import 'save_event.dart';
import 'save_state.dart';

class SaveBloc extends Bloc<SaveEvent, SaveState> {
  final ApiClient _apiClient;

  SaveBloc({required ApiClient apiClient})
      : _apiClient = apiClient,
        super(SaveInitial()) {
    on<ToggleSaveEvent>(_onToggleSave);
  }

  Future<void> _onToggleSave(ToggleSaveEvent event, Emitter<SaveState> emit) async {
    final newState = !event.currentlySaved;
    
    // Optimistic UI update
    emit(SaveToggled(postId: event.postId, isSaved: newState));

    try {
      if (newState) {
        await _apiClient.dio.post('/v1/posts/${event.postId}/save');
      } else {
        await _apiClient.dio.delete('/v1/posts/${event.postId}/save');
      }
    } catch (e) {
      // Rollback on failure
      emit(SaveError(
        postId: event.postId,
        message: 'Failed to update save status',
        fallbackState: event.currentlySaved,
      ));
    }
  }
}
