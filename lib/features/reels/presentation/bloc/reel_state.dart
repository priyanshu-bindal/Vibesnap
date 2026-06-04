import 'package:equatable/equatable.dart';
import '../../data/models/reel_model.dart';

abstract class ReelState extends Equatable {
  const ReelState();

  @override
  List<Object?> get props => [];
}

class ReelInitial extends ReelState {}

class ReelLoading extends ReelState {}

class ReelLoaded extends ReelState {
  final List<ReelModel> reels;
  final String? nextCursor;
  final bool hasMore;

  const ReelLoaded({
    required this.reels,
    this.nextCursor,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [reels, nextCursor, hasMore];

  ReelLoaded copyWith({
    List<ReelModel>? reels,
    String? nextCursor,
    bool? hasMore,
  }) {
    return ReelLoaded(
      reels: reels ?? this.reels,
      nextCursor: nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class ReelError extends ReelState {
  final String message;
  const ReelError({required this.message});

  @override
  List<Object?> get props => [message];
}
