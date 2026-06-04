import 'package:equatable/equatable.dart';
import '../../data/models/story_model.dart';

abstract class StoriesFeedState extends Equatable {
  const StoriesFeedState();

  @override
  List<Object?> get props => [];
}

class StoriesFeedInitial extends StoriesFeedState {}

class StoriesFeedLoading extends StoriesFeedState {}

class StoriesFeedLoaded extends StoriesFeedState {
  final List<StoryUser> stories;
  final Set<String> viewedUserIds;

  const StoriesFeedLoaded({
    required this.stories,
    required this.viewedUserIds,
  });

  StoriesFeedLoaded copyWith({
    List<StoryUser>? stories,
    Set<String>? viewedUserIds,
  }) {
    return StoriesFeedLoaded(
      stories: stories ?? this.stories,
      viewedUserIds: viewedUserIds ?? this.viewedUserIds,
    );
  }

  @override
  List<Object?> get props => [stories, viewedUserIds];
}

class StoriesFeedError extends StoriesFeedState {
  final String message;

  const StoriesFeedError(this.message);

  @override
  List<Object?> get props => [message];
}
