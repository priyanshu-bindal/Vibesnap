import 'package:equatable/equatable.dart';

abstract class FollowEvent extends Equatable {
  const FollowEvent();

  @override
  List<Object> get props => [];
}

class ToggleFollowEvent extends FollowEvent {
  final String userId;
  final bool currentlyFollowing;

  const ToggleFollowEvent({
    required this.userId,
    required this.currentlyFollowing,
  });

  @override
  List<Object> get props => [userId, currentlyFollowing];
}
