import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../feed/data/models/post_model.dart';

// EVENTS
abstract class ExploreEvent extends Equatable {
  const ExploreEvent();
  @override
  List<Object> get props => [];
}

class FetchExploreGridEvent extends ExploreEvent {
  final String category;
  const FetchExploreGridEvent({this.category = 'All'});
  @override
  List<Object> get props => [category];
}

class RefreshExploreGridEvent extends ExploreEvent {}

// STATES
abstract class ExploreState extends Equatable {
  const ExploreState();
  @override
  List<Object> get props => [];
}

class ExploreInitial extends ExploreState {}

class ExploreLoading extends ExploreState {}

class ExploreLoaded extends ExploreState {
  final List<PostModel> posts;
  final String category;

  const ExploreLoaded({required this.posts, required this.category});

  @override
  List<Object> get props => [posts, category];
}

class ExploreError extends ExploreState {
  final String message;
  const ExploreError(this.message);
  @override
  List<Object> get props => [message];
}

// BLOC
class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final ApiClient apiClient;

  ExploreBloc({required this.apiClient}) : super(ExploreInitial()) {
    on<FetchExploreGridEvent>(_onFetchExploreGrid);
    on<RefreshExploreGridEvent>(_onRefreshExploreGrid);
  }

  Future<void> _onFetchExploreGrid(FetchExploreGridEvent event, Emitter<ExploreState> emit) async {
    emit(ExploreLoading());
    try {
      // Mock API call
      await Future.delayed(const Duration(milliseconds: 1000));
      
      final List<PostModel> mockPosts = List.generate(30, (index) {
        return PostModel(
          id: 'explore_$index',
          user: UserModel(
            id: 'user_$index',
            username: 'explore_user_$index',
            email: 'user$index@vibesnap.com',
            profilePicture: 'https://i.pravatar.cc/150?img=${(index % 70) + 1}',
            bio: '',
          ),
          caption: 'Amazing explore content #vibesnap',
          likeCount: index * 100,
          commentCount: index * 10,
          saveCount: index * 5,
          media: [
            PostMediaModel(
              id: 'media_$index',
              position: 0,
              mediaFile: MediaFileModel(
                id: 'file_$index',
                type: index % 5 == 0 ? 'video' : 'image',
                url: 'https://picsum.photos/seed/explore_$index/1080/1080',
              ),
            ),
          ],
          createdAt: DateTime.now().subtract(Duration(hours: index)),
        );
      });

      emit(ExploreLoaded(posts: mockPosts, category: event.category));
    } catch (e) {
      emit(const ExploreError('Failed to load explore content'));
    }
  }

  Future<void> _onRefreshExploreGrid(RefreshExploreGridEvent event, Emitter<ExploreState> emit) async {
    String currentCategory = 'All';
    if (state is ExploreLoaded) {
      currentCategory = (state as ExploreLoaded).category;
    }
    add(FetchExploreGridEvent(category: currentCategory));
  }
}
