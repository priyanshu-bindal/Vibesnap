import 'package:equatable/equatable.dart';
import '../../../auth/data/models/user_model.dart';

class MediaFileModel extends Equatable {
  final String id;
  final String type;
  final Map<String, dynamic>? variants;
  final String? url; // We can use variants['medium'] or fallback to this

  const MediaFileModel({
    required this.id,
    required this.type,
    this.variants,
    this.url,
  });

  factory MediaFileModel.fromJson(Map<String, dynamic> json) {
    return MediaFileModel(
      id: json['id'] ?? '',
      type: json['type'] ?? 'image',
      variants: json['variants'] as Map<String, dynamic>?,
      url: json['url'] ?? (json['variants'] != null ? json['variants']['medium'] : null),
    );
  }

  @override
  List<Object?> get props => [id, type, variants, url];
}

class PostMediaModel extends Equatable {
  final String id;
  final MediaFileModel mediaFile;
  final int position;

  const PostMediaModel({
    required this.id,
    required this.mediaFile,
    required this.position,
  });

  factory PostMediaModel.fromJson(Map<String, dynamic> json) {
    return PostMediaModel(
      id: json['id'] ?? '',
      mediaFile: MediaFileModel.fromJson(json['mediaFile'] ?? {}),
      position: json['position'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, mediaFile, position];
}

class PostModel extends Equatable {
  final String id;
  final UserModel user;
  final String? caption;
  final String? locationName;
  final int likeCount;
  final int commentCount;
  final int saveCount;
  final List<PostMediaModel> media;
  final bool isLikedByMe;
  final bool isSavedByMe;
  final DateTime createdAt;

  const PostModel({
    required this.id,
    required this.user,
    this.caption,
    this.locationName,
    required this.likeCount,
    required this.commentCount,
    required this.saveCount,
    required this.media,
    this.isLikedByMe = false,
    this.isSavedByMe = false,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      user: UserModel.fromJson(json['user'] ?? {}),
      caption: json['caption'],
      locationName: json['locationName'],
      likeCount: json['likeCount'] ?? 0,
      commentCount: json['commentCount'] ?? 0,
      saveCount: json['saveCount'] ?? 0,
      media: (json['media'] as List?)?.map((m) => PostMediaModel.fromJson(m)).toList() ?? [],
      isLikedByMe: (json['likes'] as List?)?.isNotEmpty ?? false,
      isSavedByMe: (json['saves'] as List?)?.isNotEmpty ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }

  PostModel copyWith({
    int? likeCount,
    int? commentCount,
    int? saveCount,
    bool? isLikedByMe,
    bool? isSavedByMe,
  }) {
    return PostModel(
      id: id,
      user: user,
      caption: caption,
      locationName: locationName,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      saveCount: saveCount ?? this.saveCount,
      media: media,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      isSavedByMe: isSavedByMe ?? this.isSavedByMe,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        user,
        caption,
        locationName,
        likeCount,
        commentCount,
        saveCount,
        media,
        isLikedByMe,
        isSavedByMe,
        createdAt,
      ];
}
