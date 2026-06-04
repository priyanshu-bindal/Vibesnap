import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/reel_model.dart';
import 'reel_event.dart';
import 'reel_state.dart';

class ReelBloc extends Bloc<ReelEvent, ReelState> {
  final ApiClient apiClient;

  ReelBloc({required this.apiClient}) : super(ReelInitial()) {
    on<FetchReelsFeedEvent>(_onFetchReelsFeed);
    on<LikeReelEvent>(_onLikeReel);
    on<UnlikeReelEvent>(_onUnlikeReel);
  }

  Future<void> _onFetchReelsFeed(FetchReelsFeedEvent event, Emitter<ReelState> emit) async {
    final currentState = state;
    String? cursor;
    List<ReelModel> existingReels = [];

    if (currentState is ReelLoaded) {
      if (!currentState.hasMore) return;
      cursor = currentState.nextCursor;
      existingReels = currentState.reels;
    } else {
      emit(ReelLoading());
    }

    try {
      final response = await apiClient.dio.get('/v1/reels/feed', queryParameters: {
        if (cursor != null) 'cursor': cursor,
        'limit': 10,
      });

      if (response.statusCode == 200) {
        final data = response.data['data'] as List;
        final nextCursor = response.data['nextCursor'] as String?;
        final newReels = data.map((json) => ReelModel.fromJson(json)).toList();

        emit(ReelLoaded(
          reels: [...existingReels, ...newReels],
          nextCursor: nextCursor,
          hasMore: nextCursor != null,
        ));
      } else {
        emit(const ReelError(message: 'Failed to fetch reels'));
      }
    } catch (e) {
      // Mock data fallback if API is not reachable
      if (currentState is! ReelLoaded) {
        emit(ReelLoaded(
          reels: [], // Usually we'd return a list of mock models here, but let's let the UI handle empty state
          hasMore: false,
        ));
      }
    }
  }

  void _onLikeReel(LikeReelEvent event, Emitter<ReelState> emit) async {
    if (state is ReelLoaded) {
      final loadedState = state as ReelLoaded;
      final updatedReels = loadedState.reels.map((ReelModel reel) {
        if (reel.id == event.reelId) {
          return ReelModel(
            id: reel.id,
            user: reel.user,
            caption: reel.caption,
            videoMedia: reel.videoMedia,
            coverMedia: reel.coverMedia,
            durationSeconds: reel.durationSeconds,
            likeCount: reel.likeCount + 1,
            commentCount: reel.commentCount,
            viewCount: reel.viewCount,
            shareCount: reel.shareCount,
            isLikedByMe: true,
          );
        }
        return reel;
      }).toList();

      emit(loadedState.copyWith(reels: updatedReels));

      try {
        await apiClient.dio.post('/v1/reels/${event.reelId}/like');
      } catch (e) {
        // Rollback
        emit(loadedState);
      }
    }
  }

  void _onUnlikeReel(UnlikeReelEvent event, Emitter<ReelState> emit) async {
    if (state is ReelLoaded) {
      final loadedState = state as ReelLoaded;
      final updatedReels = loadedState.reels.map((ReelModel reel) {
        if (reel.id == event.reelId) {
          return ReelModel(
            id: reel.id,
            user: reel.user,
            caption: reel.caption,
            videoMedia: reel.videoMedia,
            coverMedia: reel.coverMedia,
            durationSeconds: reel.durationSeconds,
            likeCount: reel.likeCount > 0 ? reel.likeCount - 1 : 0,
            commentCount: reel.commentCount,
            viewCount: reel.viewCount,
            shareCount: reel.shareCount,
            isLikedByMe: false,
          );
        }
        return reel;
      }).toList();

      emit(loadedState.copyWith(reels: updatedReels));

      try {
        await apiClient.dio.delete('/v1/reels/${event.reelId}/like');
      } catch (e) {
        // Rollback
        emit(loadedState);
      }
    }
  }
}
