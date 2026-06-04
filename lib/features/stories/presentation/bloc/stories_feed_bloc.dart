import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import '../../../../core/network/api_client.dart';
import '../../data/models/story_model.dart';
import 'stories_feed_event.dart';
import 'stories_feed_state.dart';

class StoriesFeedBloc extends Bloc<StoriesFeedEvent, StoriesFeedState> {
  final ApiClient apiClient;
  static const String _boxName = 'viewed_stories';

  StoriesFeedBloc({required this.apiClient}) : super(StoriesFeedInitial()) {
    on<FetchStoriesFeedEvent>(_onFetchStoriesFeed);
    on<RefreshStoriesFeedEvent>(_onRefreshStoriesFeed);
    on<StoryViewedEvent>(_onStoryViewed);
  }

  Future<void> _onFetchStoriesFeed(FetchStoriesFeedEvent event, Emitter<StoriesFeedState> emit) async {
    emit(StoriesFeedLoading());
    await _fetchStories(emit);
  }

  Future<void> _onRefreshStoriesFeed(RefreshStoriesFeedEvent event, Emitter<StoriesFeedState> emit) async {
    await _fetchStories(emit);
  }

  Future<void> _fetchStories(Emitter<StoriesFeedState> emit) async {
    try {
      // Mock API call or real API call depending on connectivity
      await Future.delayed(const Duration(milliseconds: 800));
      
      final users = StoryUser.dummy();
      final viewedUsers = await _loadViewedHistory();
      
      emit(StoriesFeedLoaded(
        stories: users,
        viewedUserIds: viewedUsers,
      ));
    } catch (e) {
      emit(StoriesFeedError('Failed to load stories: ${e.toString()}'));
    }
  }

  Future<void> _onStoryViewed(StoryViewedEvent event, Emitter<StoriesFeedState> emit) async {
    if (state is StoriesFeedLoaded) {
      final currentState = state as StoriesFeedLoaded;
      final newSet = Set<String>.from(currentState.viewedUserIds)..add(event.userId);
      
      emit(currentState.copyWith(viewedUserIds: newSet));
      await _saveViewedHistory(event.userId);
    }
  }

  Future<Set<String>> _loadViewedHistory() async {
    try {
      if (!Hive.isBoxOpen(_boxName)) {
        await Hive.openBox<int>(_boxName);
      }
      final box = Hive.box<int>(_boxName);
      final Set<String> viewed = {};
      final now = DateTime.now().millisecondsSinceEpoch;
      
      final keysToRemove = [];
      
      for (final key in box.keys) {
        final timestamp = box.get(key);
        // 24 hours = 86400000 milliseconds
        if (timestamp != null && (now - timestamp) < 86400000) {
          viewed.add(key.toString());
        } else {
          keysToRemove.add(key);
        }
      }
      
      // Cleanup expired
      for (final key in keysToRemove) {
        await box.delete(key);
      }
      
      return viewed;
    } catch (e) {
      return {};
    }
  }

  Future<void> _saveViewedHistory(String userId) async {
    try {
      if (!Hive.isBoxOpen(_boxName)) {
        await Hive.openBox<int>(_boxName);
      }
      final box = Hive.box<int>(_boxName);
      await box.put(userId, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Ignore save errors locally
    }
  }
}
