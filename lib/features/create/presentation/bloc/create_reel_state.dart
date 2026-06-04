import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class CreateReelState extends Equatable {
  const CreateReelState();

  @override
  List<Object?> get props => [];
}

class CreateReelInitial extends CreateReelState {}

class CreateReelVideoSelected extends CreateReelState {
  final String path;
  final File? editedFile;
  final String? audioId;
  final String? audioName;
  final String? caption;
  final File? coverFile;

  const CreateReelVideoSelected({
    required this.path,
    this.editedFile,
    this.audioId,
    this.audioName,
    this.caption,
    this.coverFile,
  });

  CreateReelVideoSelected copyWith({
    String? path,
    File? editedFile,
    String? audioId,
    String? audioName,
    String? caption,
    File? coverFile,
  }) {
    return CreateReelVideoSelected(
      path: path ?? this.path,
      editedFile: editedFile ?? this.editedFile,
      audioId: audioId ?? this.audioId,
      audioName: audioName ?? this.audioName,
      caption: caption ?? this.caption,
      coverFile: coverFile ?? this.coverFile,
    );
  }

  @override
  List<Object?> get props => [path, editedFile, audioId, audioName, caption, coverFile];
}

class CreateReelUploading extends CreateReelState {
  final double progress;
  const CreateReelUploading(this.progress);

  @override
  List<Object?> get props => [progress];
}

class CreateReelSuccess extends CreateReelState {}

class CreateReelError extends CreateReelState {
  final String message;
  const CreateReelError(this.message);

  @override
  List<Object?> get props => [message];
}
