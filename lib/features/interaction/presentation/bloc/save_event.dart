import 'package:equatable/equatable.dart';

abstract class SaveEvent extends Equatable {
  const SaveEvent();
  @override
  List<Object> get props => [];
}

class ToggleSaveEvent extends SaveEvent {
  final String postId;
  final bool currentlySaved;

  const ToggleSaveEvent({required this.postId, required this.currentlySaved});

  @override
  List<Object> get props => [postId, currentlySaved];
}
