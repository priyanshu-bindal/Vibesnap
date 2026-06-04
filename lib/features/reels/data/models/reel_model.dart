import 'package:equatable/equatable.dart';
import '../../../../features/auth/data/models/user_model.dart';
import '../../../../features/feed/data/models/post_model.dart'; // For MediaFileModel

class ReelModel extends Equatable {
  final String id;
  final UserModel user;
  final String? caption;
  final MediaFileModel videoMedia;
  final MediaFileModel? coverMedia;
  final int durationSeconds;
  final int likeCount;
  final int commentCount;
  final int viewCount;
  final int shareCount;
  final bool isLikedByMe;

  const ReelModel({
    required this.id,
    required this.user,
    this.caption,
    required this.videoMedia,
    this.coverMedia,
    required this.durationSeconds,
    required this.likeCount,
    required this.commentCount,
    required this.viewCount,
    required this.shareCount,
    required this.isLikedByMe,
  });

  factory ReelModel.fromJson(Map<String, dynamic> json) {
    return ReelModel(
      id: json['id'] as String,
      user: UserModel.fromJson(json['user']),
      caption: json['caption'] as String?,
      videoMedia: MediaFileModel.fromJson(json['videoMedia']),
      coverMedia: json['coverMedia'] != null ? MediaFileModel.fromJson(json['coverMedia']) : null,
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      likeCount: json['likeCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      viewCount: json['viewCount'] as int? ?? 0,
      shareCount: json['shareCount'] as int? ?? 0,
      isLikedByMe: json['isLikedByMe'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        id,
        user,
        caption,
        videoMedia,
        coverMedia,
        durationSeconds,
        likeCount,
        commentCount,
        viewCount,
        shareCount,
        isLikedByMe,
      ];
}
