import 'package:equatable/equatable.dart';

abstract class SaveState extends Equatable {
  const SaveState();
  @override
  List<Object> get props => [];
}

class SaveInitial extends SaveState {}

class SaveToggled extends SaveState {
  final String postId;
  final bool isSaved;

  const SaveToggled({required this.postId, required this.isSaved});

  @override
  List<Object> get props => [postId, isSaved];
}

class SaveError extends SaveState {
  final String postId;
  final String message;
  final bool fallbackState;

  const SaveError({required this.postId, required this.message, required this.fallbackState});

  @override
  List<Object> get props => [postId, message, fallbackState];
}
