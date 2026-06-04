import 'package:equatable/equatable.dart';
import '../../data/models/comment_model.dart';

abstract class CommentState extends Equatable {
  const CommentState();
  @override
  List<Object?> get props => [];
}

class CommentInitial extends CommentState {}

class CommentLoading extends CommentState {}

class CommentLoaded extends CommentState {
  final List<CommentModel> comments;
  final String? nextCursor;

  const CommentLoaded({required this.comments, this.nextCursor});

  @override
  List<Object?> get props => [comments, nextCursor];
}

class CommentError extends CommentState {
  final String message;
  const CommentError({required this.message});
  @override
  List<Object> get props => [message];
}
