import 'package:equatable/equatable.dart';

abstract class LikeState extends Equatable {
  const LikeState();
  @override
  List<Object> get props => [];
}

class LikeInitial extends LikeState {}

// Represents a change in like state for a specific post
class LikeToggled extends LikeState {
  final String postId;
  final bool isLiked;

  const LikeToggled({required this.postId, required this.isLiked});

  @override
  List<Object> get props => [postId, isLiked];
}

class LikeError extends LikeState {
  final String postId;
  final String message;
  final bool fallbackState;

  const LikeError({required this.postId, required this.message, required this.fallbackState});

  @override
  List<Object> get props => [postId, message, fallbackState];
}
