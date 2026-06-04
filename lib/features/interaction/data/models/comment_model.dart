import 'package:equatable/equatable.dart';
import '../../../auth/data/models/user_model.dart';

class CommentModel extends Equatable {
  final String id;
  final UserModel user;
  final String body;
  final int likeCount;
  final DateTime createdAt;
  final List<CommentModel> replies;

  const CommentModel({
    required this.id,
    required this.user,
    required this.body,
    required this.likeCount,
    required this.createdAt,
    this.replies = const [],
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] ?? '',
      user: UserModel.fromJson(json['user'] ?? {}),
      body: json['body'] ?? '',
      likeCount: json['likeCount'] ?? 0,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      replies: (json['replies'] as List?)?.map((c) => CommentModel.fromJson(c)).toList() ?? [],
    );
  }

  @override
  List<Object?> get props => [id, user, body, likeCount, createdAt, replies];
}
