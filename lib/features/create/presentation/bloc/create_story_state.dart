import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

abstract class CreateStoryState extends Equatable {
  const CreateStoryState();

  @override
  List<Object?> get props => [];
}

class CreateStoryInitial extends CreateStoryState {}

class CreateStoryEditing extends CreateStoryState {
  final XFile media;
  final String mediaType;
  final List<TextOverlayData> textOverlays;
  final List<StickerData> stickers;
  final List<Offset?> drawingPoints;
  final String privacy;

  const CreateStoryEditing({
    required this.media,
    required this.mediaType,
    this.textOverlays = const [],
    this.stickers = const [],
    this.drawingPoints = const [],
    this.privacy = 'all_followers',
  });

  CreateStoryEditing copyWith({
    XFile? media,
    String? mediaType,
    List<TextOverlayData>? textOverlays,
    List<StickerData>? stickers,
    List<Offset?>? drawingPoints,
    String? privacy,
  }) {
    return CreateStoryEditing(
      media: media ?? this.media,
      mediaType: mediaType ?? this.mediaType,
      textOverlays: textOverlays ?? this.textOverlays,
      stickers: stickers ?? this.stickers,
      drawingPoints: drawingPoints ?? this.drawingPoints,
      privacy: privacy ?? this.privacy,
    );
  }

  @override
  List<Object?> get props => [
        media,
        mediaType,
        textOverlays,
        stickers,
        drawingPoints,
        privacy,
      ];
}

class CreateStoryUploading extends CreateStoryState {
  final double progress;

  const CreateStoryUploading(this.progress);

  @override
  List<Object?> get props => [progress];
}

class CreateStorySuccess extends CreateStoryState {}

class CreateStoryError extends CreateStoryState {
  final String message;

  const CreateStoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class TextOverlayData extends Equatable {
  final String text;
  final Offset position;
  final TextStyle style;

  const TextOverlayData({
    required this.text,
    required this.position,
    required this.style,
  });

  TextOverlayData copyWith({
    String? text,
    Offset? position,
    TextStyle? style,
  }) {
    return TextOverlayData(
      text: text ?? this.text,
      position: position ?? this.position,
      style: style ?? this.style,
    );
  }

  @override
  List<Object?> get props => [text, position, style];
}

class StickerData extends Equatable {
  final String emoji;
  final Offset position;

  const StickerData({
    required this.emoji,
    required this.position,
  });

  StickerData copyWith({
    String? emoji,
    Offset? position,
  }) {
    return StickerData(
      emoji: emoji ?? this.emoji,
      position: position ?? this.position,
    );
  }

  @override
  List<Object?> get props => [emoji, position];
}
