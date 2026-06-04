import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import 'create_reel_event.dart';
import 'create_reel_state.dart';

class CreateReelBloc extends Bloc<CreateReelEvent, CreateReelState> {
  final ApiClient apiClient;

  CreateReelBloc({required this.apiClient}) : super(CreateReelInitial()) {
    on<VideoSelectedEvent>((event, emit) {
      emit(CreateReelVideoSelected(path: event.path));
    });

    on<VideoEditedEvent>((event, emit) {
      if (state is CreateReelVideoSelected) {
        emit((state as CreateReelVideoSelected).copyWith(editedFile: event.editedFile));
      }
    });

    on<AudioSelectedEvent>((event, emit) {
      if (state is CreateReelVideoSelected) {
        emit((state as CreateReelVideoSelected).copyWith(audioId: event.audioId, audioName: event.audioName));
      }
    });

    on<CaptionUpdatedEvent>((event, emit) {
      if (state is CreateReelVideoSelected) {
        emit((state as CreateReelVideoSelected).copyWith(caption: event.caption));
      }
    });

    on<CoverUpdatedEvent>((event, emit) {
      if (state is CreateReelVideoSelected) {
        emit((state as CreateReelVideoSelected).copyWith(coverFile: event.coverFile));
      }
    });

    on<SubmitReelEvent>(_onSubmitReel);
  }

  Future<void> _onSubmitReel(SubmitReelEvent event, Emitter<CreateReelState> emit) async {
    if (state is! CreateReelVideoSelected) return;
    
    final currentState = state as CreateReelVideoSelected;
    final videoFileToUpload = currentState.editedFile ?? File(currentState.path);
    
    emit(const CreateReelUploading(0.0));

    try {
      // 1. Upload Video
      final videoFormData = FormData.fromMap({
        'file': await MultipartFile.fromFile(videoFileToUpload.path),
      });

      final videoUploadRes = await apiClient.dio.post(
        '/v1/media/upload',
        data: videoFormData,
        onSendProgress: (count, total) {
          // Send up to 80% for video upload
          emit(CreateReelUploading((count / total) * 0.8));
        },
      );

      final videoMediaId = videoUploadRes.data['mediaId'];

      // 2. Upload Cover (if any)
      String? coverMediaId;
      if (currentState.coverFile != null) {
        final coverFormData = FormData.fromMap({
          'file': await MultipartFile.fromFile(currentState.coverFile!.path),
        });
        final coverUploadRes = await apiClient.dio.post('/v1/media/upload', data: coverFormData);
        coverMediaId = coverUploadRes.data['mediaId'];
      }

      emit(const CreateReelUploading(0.9));

      // 3. Create Reel
      await apiClient.dio.post('/v1/reels', data: {
        'videoMediaId': videoMediaId,
        if (coverMediaId != null) 'coverMediaId': coverMediaId,
        if (currentState.caption != null && currentState.caption!.isNotEmpty) 'caption': currentState.caption,
        // Optional audio mapping depending on backend
        // 'audioId': currentState.audioId,
        'durationSeconds': 15, // Approximate or read from actual video
      });

      emit(CreateReelSuccess());
    } catch (e) {
      emit(CreateReelError(e.toString()));
      // Revert state to let user try again
      emit(currentState);
    }
  }
}
