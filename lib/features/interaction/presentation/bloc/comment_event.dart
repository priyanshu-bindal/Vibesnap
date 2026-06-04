import 'package:equatable/equatable.dart';

abstract class CommentEvent extends Equatable {
  const CommentEvent();
  @override
  List<Object?> get props => [];
}

class FetchCommentsEvent extends CommentEvent {
  final String postId;
  const FetchCommentsEvent({required this.postId});
  @override
  List<Object> get props => [postId];
}

class LoadMoreCommentsEvent extends CommentEvent {
  final String postId;
  const LoadMoreCommentsEvent({required this.postId});
  @override
  List<Object> get props => [postId];
}

class AddCommentEvent extends CommentEvent {
  final String postId;
  final String body;
  final String? parentCommentId;

  const AddCommentEvent({
    required this.postId,
    required this.body,
    this.parentCommentId,
  });

  @override
  List<Object?> get props => [postId, body, parentCommentId];
}
