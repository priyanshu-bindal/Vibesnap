import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import 'create_story_event.dart';
import 'create_story_state.dart';

class CreateStoryBloc extends Bloc<CreateStoryEvent, CreateStoryState> {
  final ApiClient apiClient;

  CreateStoryBloc({required this.apiClient}) : super(CreateStoryInitial()) {
    on<MediaCapturedEvent>(_onMediaCaptured);
    on<TextOverlayAddedEvent>(_onTextOverlayAdded);
    on<StickerAddedEvent>(_onStickerAdded);
    on<DrawingCompletedEvent>(_onDrawingCompleted);
    on<PrivacySelectedEvent>(_onPrivacySelected);
    on<SubmitStoryEvent>(_onSubmitStory);
  }

  void _onMediaCaptured(MediaCapturedEvent event, Emitter<CreateStoryState> emit) {
    emit(CreateStoryEditing(
      media: event.file,
      mediaType: event.mediaType,
    ));
  }

  void _onTextOverlayAdded(TextOverlayAddedEvent event, Emitter<CreateStoryState> emit) {
    if (state is CreateStoryEditing) {
      final currentState = state as CreateStoryEditing;
      final newOverlays = List<TextOverlayData>.from(currentState.textOverlays)
        ..add(TextOverlayData(
          text: event.text,
          position: event.position,
          style: event.style,
        ));
      emit(currentState.copyWith(textOverlays: newOverlays));
    }
  }

  void _onStickerAdded(StickerAddedEvent event, Emitter<CreateStoryState> emit) {
    if (state is CreateStoryEditing) {
      final currentState = state as CreateStoryEditing;
      final newStickers = List<StickerData>.from(currentState.stickers)
        ..add(StickerData(
          emoji: event.emoji,
          position: event.position,
        ));
      emit(currentState.copyWith(stickers: newStickers));
    }
  }

  void _onDrawingCompleted(DrawingCompletedEvent event, Emitter<CreateStoryState> emit) {
    if (state is CreateStoryEditing) {
      final currentState = state as CreateStoryEditing;
      emit(currentState.copyWith(drawingPoints: event.points));
    }
  }

  void _onPrivacySelected(PrivacySelectedEvent event, Emitter<CreateStoryState> emit) {
    if (state is CreateStoryEditing) {
      final currentState = state as CreateStoryEditing;
      emit(currentState.copyWith(privacy: event.privacy));
    }
  }

  Future<void> _onSubmitStory(SubmitStoryEvent event, Emitter<CreateStoryState> emit) async {
    if (state is! CreateStoryEditing) return;
    
    // In a real implementation we would convert the overlays, stickers, and drawings 
    // into a JSON payload and upload the media via multipart/form-data.
    
    emit(const CreateStoryUploading(0.5));
    
    try {
      // Mocking the upload delay and API call
      await Future.delayed(const Duration(seconds: 2));
      
      // We would call apiClient.dio.post('/v1/stories', data: formData);
      
      emit(CreateStorySuccess());
    } catch (e) {
      emit(const CreateStoryError('Failed to upload story'));
    }
  }
}
