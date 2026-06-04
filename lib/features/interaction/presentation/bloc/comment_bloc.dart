import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/comment_model.dart';
import 'comment_event.dart';
import 'comment_state.dart';

class CommentBloc extends Bloc<CommentEvent, CommentState> {
  final ApiClient _apiClient;
  
  String? _nextCursor;
  bool _isFetching = false;
  final List<CommentModel> _comments = [];

  CommentBloc({required ApiClient apiClient})
      : _apiClient = apiClient,
        super(CommentInitial()) {
    on<FetchCommentsEvent>(_onFetchComments);
    on<LoadMoreCommentsEvent>(_onLoadMoreComments);
    on<AddCommentEvent>(_onAddComment);
  }

  Future<void> _onFetchComments(FetchCommentsEvent event, Emitter<CommentState> emit) async {
    _isFetching = true;
    _nextCursor = null;
    _comments.clear();
    emit(CommentLoading());

    try {
      final response = await _apiClient.dio.get('/v1/posts/${event.postId}/comments');
      
      final data = response.data['data'] as List;
      final newComments = data.map((e) => CommentModel.fromJson(e)).toList();
      
      _nextCursor = response.data['pagination']['nextCursor'];
      _comments.addAll(newComments);
      
      emit(CommentLoaded(comments: List.from(_comments), nextCursor: _nextCursor));
    } catch (e) {
      emit(CommentError(message: e.toString()));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _onLoadMoreComments(LoadMoreCommentsEvent event, Emitter<CommentState> emit) async {
    if (_isFetching || _nextCursor == null) return;
    _isFetching = true;

    try {
      final response = await _apiClient.dio.get(
        '/v1/posts/${event.postId}/comments',
        queryParameters: {'cursor': _nextCursor},
      );
      
      final data = response.data['data'] as List;
      final newComments = data.map((e) => CommentModel.fromJson(e)).toList();
      
      _nextCursor = response.data['pagination']['nextCursor'];
      _comments.addAll(newComments);
      
      emit(CommentLoaded(comments: List.from(_comments), nextCursor: _nextCursor));
    } catch (e) {
      // Just emit current state to avoid full error screen on pagination fail
      emit(CommentLoaded(comments: List.from(_comments), nextCursor: _nextCursor));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _onAddComment(AddCommentEvent event, Emitter<CommentState> emit) async {
    try {
      final response = await _apiClient.dio.post(
        '/v1/posts/${event.postId}/comments',
        data: {
          'body': event.body,
          if (event.parentCommentId != null) 'parentCommentId': event.parentCommentId,
        },
      );

      final newComment = CommentModel.fromJson(response.data);
      
      if (event.parentCommentId == null) {
        // Top-level comment
        _comments.insert(0, newComment);
      } else {
        // We'd have to find the parent comment and add to replies in a full implementation.
        // For now, refreshing the whole list is simpler if we want accurate threaded state,
        // but optimistic insert is better for UX.
        final parentIndex = _comments.indexWhere((c) => c.id == event.parentCommentId);
        if (parentIndex != -1) {
          final parent = _comments[parentIndex];
          final updatedParent = CommentModel(
            id: parent.id,
            user: parent.user,
            body: parent.body,
            likeCount: parent.likeCount,
            createdAt: parent.createdAt,
            replies: [...parent.replies, newComment],
          );
          _comments[parentIndex] = updatedParent;
        }
      }

      emit(CommentLoaded(comments: List.from(_comments), nextCursor: _nextCursor));
    } catch (e) {
      // Error handling for add comment could be a separate listener state (e.g. snackbar)
    }
  }
}
