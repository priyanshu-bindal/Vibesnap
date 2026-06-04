import 'package:equatable/equatable.dart';
import '../../data/models/post_model.dart';

abstract class PostState extends Equatable {
  const PostState();
  
  @override
  List<Object?> get props => [];
}

class PostInitial extends PostState {}

class PostLoading extends PostState {}

class PostLoaded extends PostState {
  final List<PostModel> posts;
  final String? nextCursor;

  const PostLoaded({required this.posts, this.nextCursor});

  @override
  List<Object?> get props => [posts, nextCursor];
}

class PostError extends PostState {
  final String message;

  const PostError({required this.message});

  @override
  List<Object> get props => [message];
}
