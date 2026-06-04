import 'package:equatable/equatable.dart';

abstract class LikeEvent extends Equatable {
  const LikeEvent();
  @override
  List<Object> get props => [];
}

class ToggleLikeEvent extends LikeEvent {
  final String postId;
  final bool currentlyLiked;

  const ToggleLikeEvent({required this.postId, required this.currentlyLiked});

  @override
  List<Object> get props => [postId, currentlyLiked];
}
