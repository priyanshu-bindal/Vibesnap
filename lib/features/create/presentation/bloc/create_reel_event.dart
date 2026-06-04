import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class CreateReelEvent extends Equatable {
  const CreateReelEvent();

  @override
  List<Object?> get props => [];
}

class VideoSelectedEvent extends CreateReelEvent {
  final String path;
  const VideoSelectedEvent(this.path);

  @override
  List<Object?> get props => [path];
}

class VideoEditedEvent extends CreateReelEvent {
  final File editedFile;
  const VideoEditedEvent(this.editedFile);

  @override
  List<Object?> get props => [editedFile];
}

class AudioSelectedEvent extends CreateReelEvent {
  final String audioId;
  final String audioName;
  const AudioSelectedEvent(this.audioId, this.audioName);

  @override
  List<Object?> get props => [audioId, audioName];
}

class CaptionUpdatedEvent extends CreateReelEvent {
  final String caption;
  const CaptionUpdatedEvent(this.caption);

  @override
  List<Object?> get props => [caption];
}

class CoverUpdatedEvent extends CreateReelEvent {
  final File coverFile;
  const CoverUpdatedEvent(this.coverFile);

  @override
  List<Object?> get props => [coverFile];
}

class SubmitReelEvent extends CreateReelEvent {}
