import 'package:equatable/equatable.dart';

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object> get props => [];
}

class FetchFeedEvent extends PostEvent {}

class RefreshFeedEvent extends PostEvent {}
