import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../feed/data/models/post_model.dart';

// EVENTS
abstract class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object> get props => [];
}

class SearchQueryChanged extends SearchEvent {
  final String query;
  const SearchQueryChanged(this.query);
  @override
  List<Object> get props => [query];
}

class SearchTabChanged extends SearchEvent {
  final int tabIndex;
  const SearchTabChanged(this.tabIndex);
  @override
  List<Object> get props => [tabIndex];
}

// STATES
abstract class SearchState extends Equatable {
  const SearchState();
  @override
  List<Object> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final List<UserModel> users;
  final List<String> tags;
  final List<String> places;
  final List<PostModel> posts;
  
  const SearchLoaded({
    this.users = const [],
    this.tags = const [],
    this.places = const [],
    this.posts = const [],
  });

  @override
  List<Object> get props => [users, tags, places, posts];
}

class SearchError extends SearchState {
  final String message;
  const SearchError(this.message);
  @override
  List<Object> get props => [message];
}

// BLOC
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final ApiClient apiClient;

  SearchBloc({required this.apiClient}) : super(SearchInitial()) {
    on<SearchQueryChanged>(_onSearchQueryChanged);
  }

  Future<void> _onSearchQueryChanged(SearchQueryChanged event, Emitter<SearchState> emit) async {
    if (event.query.isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());
    try {
      // Mocking search delay
      await Future.delayed(const Duration(milliseconds: 600));

      // Mock results
      final mockUsers = List.generate(5, (index) => UserModel(
        id: 'search_user_$index',
        username: '${event.query}_user$index',
        email: 'user$index@vibesnap.com',
        bio: 'Hello I am a user',
        profilePicture: 'https://i.pravatar.cc/150?u=search_${event.query}_$index',
      ));

      final mockTags = List.generate(5, (index) => '#${event.query}_tag$index');
      final mockPlaces = List.generate(5, (index) => '${event.query} City $index');

      emit(SearchLoaded(users: mockUsers, tags: mockTags, places: mockPlaces));
    } catch (e) {
      emit(const SearchError('Search failed'));
    }
  }
}
