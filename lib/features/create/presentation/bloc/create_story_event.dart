import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

abstract class CreateStoryEvent extends Equatable {
  const CreateStoryEvent();

  @override
  List<Object?> get props => [];
}

class MediaCapturedEvent extends CreateStoryEvent {
  final XFile file;
  final String mediaType; // 'image' or 'video'

  const MediaCapturedEvent({required this.file, required this.mediaType});

  @override
  List<Object?> get props => [file, mediaType];
}

class TextOverlayAddedEvent extends CreateStoryEvent {
  final String text;
  final Offset position;
  final TextStyle style;

  const TextOverlayAddedEvent({
    required this.text,
    required this.position,
    required this.style,
  });

  @override
  List<Object?> get props => [text, position, style];
}

class StickerAddedEvent extends CreateStoryEvent {
  final String emoji;
  final Offset position;

  const StickerAddedEvent({
    required this.emoji,
    required this.position,
  });

  @override
  List<Object?> get props => [emoji, position];
}

class DrawingCompletedEvent extends CreateStoryEvent {
  final List<Offset?> points;

  const DrawingCompletedEvent(this.points);

  @override
  List<Object?> get props => [points];
}

class PrivacySelectedEvent extends CreateStoryEvent {
  final String privacy;

  const PrivacySelectedEvent(this.privacy);

  @override
  List<Object?> get props => [privacy];
}

class SubmitStoryEvent extends CreateStoryEvent {}
