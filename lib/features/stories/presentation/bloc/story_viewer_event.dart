import 'package:equatable/equatable.dart';

abstract class StoryViewerEvent extends Equatable {
  const StoryViewerEvent();

  @override
  List<Object?> get props => [];
}

class NextSegmentEvent extends StoryViewerEvent {}
class PreviousSegmentEvent extends StoryViewerEvent {}
class NextUserEvent extends StoryViewerEvent {}
class PreviousUserEvent extends StoryViewerEvent {}
class PauseStoryEvent extends StoryViewerEvent {}
class ResumeStoryEvent extends StoryViewerEvent {}

class StoryViewedEvent extends StoryViewerEvent {
  final String storyId;
  const StoryViewedEvent(this.storyId);

  @override
  List<Object?> get props => [storyId];
}
