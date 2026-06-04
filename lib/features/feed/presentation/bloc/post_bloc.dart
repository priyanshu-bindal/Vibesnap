import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/post_model.dart';
import 'post_event.dart';
import 'post_state.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final ApiClient _apiClient;
  
  String? _nextCursor;
  bool _isFetching = false;
  final List<PostModel> _posts = [];

  PostBloc({required ApiClient apiClient}) 
    : _apiClient = apiClient, 
      super(PostInitial()) {
    on<FetchFeedEvent>(_onFetchFeed);
    on<RefreshFeedEvent>(_onRefreshFeed);
  }

  Future<void> _onFetchFeed(FetchFeedEvent event, Emitter<PostState> emit) async {
    if (_isFetching || (_nextCursor == null && state is PostLoaded)) return;
    
    _isFetching = true;
    
    if (state is PostInitial) {
      emit(PostLoading());
    }

    try {
      final queryParams = _nextCursor != null ? <String, dynamic>{'cursor': _nextCursor} : <String, dynamic>{};
      final response = await _apiClient.dio.get('/v1/feed', queryParameters: queryParams);
      
      final data = response.data['data'] as List;
      final newPosts = data.map((e) => PostModel.fromJson(e)).toList();
      
      _nextCursor = response.data['pagination']['nextCursor'];
      _posts.addAll(newPosts);
      
      emit(PostLoaded(posts: List.from(_posts), nextCursor: _nextCursor));
    } catch (e) {
      if (state is PostInitial) {
        emit(PostError(message: e.toString()));
      } else {
        // Just emit current state to clear fetching flag, or handle error nicely
        emit(PostLoaded(posts: List.from(_posts), nextCursor: _nextCursor));
      }
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _onRefreshFeed(RefreshFeedEvent event, Emitter<PostState> emit) async {
    _isFetching = true;
    _nextCursor = null;
    _posts.clear();
    
    try {
      final response = await _apiClient.dio.get('/v1/feed');
      
      final data = response.data['data'] as List;
      final newPosts = data.map((e) => PostModel.fromJson(e)).toList();
      
      _nextCursor = response.data['pagination']['nextCursor'];
      _posts.addAll(newPosts);
      
      emit(PostLoaded(posts: List.from(_posts), nextCursor: _nextCursor));
    } catch (e) {
      emit(PostError(message: e.toString()));
    } finally {
      _isFetching = false;
    }
  }
}
