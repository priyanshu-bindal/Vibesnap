import 'package:equatable/equatable.dart';

abstract class ReelEvent extends Equatable {
  const ReelEvent();

  @override
  List<Object?> get props => [];
}

class FetchReelsFeedEvent extends ReelEvent {}

class LikeReelEvent extends ReelEvent {
  final String reelId;
  const LikeReelEvent({required this.reelId});

  @override
  List<Object?> get props => [reelId];
}

class UnlikeReelEvent extends ReelEvent {
  final String reelId;
  const UnlikeReelEvent({required this.reelId});

  @override
  List<Object?> get props => [reelId];
}
