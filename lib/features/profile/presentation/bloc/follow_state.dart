import 'package:equatable/equatable.dart';

abstract class FollowState extends Equatable {
  const FollowState();
  
  @override
  List<Object?> get props => [];
}

class FollowInitial extends FollowState {}

class FollowOptimisticUpdate extends FollowState {
  final String userId;
  final bool isFollowing;

  const FollowOptimisticUpdate({
    required this.userId,
    required this.isFollowing,
  });

  @override
  List<Object?> get props => [userId, isFollowing];
}

class FollowError extends FollowState {
  final String userId;
  final bool originalState;
  final String message;

  const FollowError({
    required this.userId,
    required this.originalState,
    required this.message,
  });

  @override
  List<Object?> get props => [userId, originalState, message];
}
