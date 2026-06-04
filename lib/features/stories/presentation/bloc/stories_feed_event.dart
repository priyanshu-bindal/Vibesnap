import 'package:equatable/equatable.dart';

abstract class StoriesFeedEvent extends Equatable {
  const StoriesFeedEvent();

  @override
  List<Object?> get props => [];
}

class FetchStoriesFeedEvent extends StoriesFeedEvent {}

class RefreshStoriesFeedEvent extends StoriesFeedEvent {}

class StoryViewedEvent extends StoriesFeedEvent {
  final String userId;

  const StoryViewedEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}
