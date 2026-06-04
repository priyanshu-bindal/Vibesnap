class StoryMedia {
  final String id;
  final String url;
  final String type; // 'image' or 'video'
  final int durationSeconds;

  StoryMedia({
    required this.id,
    required this.url,
    required this.type,
    required this.durationSeconds,
  });

  factory StoryMedia.fromJson(Map<String, dynamic> json) {
    return StoryMedia(
      id: json['id'] ?? '',
      url: json['url'] ?? '',
      type: json['type'] ?? 'image',
      durationSeconds: json['durationSeconds'] ?? 5,
    );
  }
}

class StoryModel {
  final String id;
  final String userId;
  final StoryMedia media;
  final DateTime createdAt;

  StoryModel({
    required this.id,
    required this.userId,
    required this.media,
    required this.createdAt,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      media: StoryMedia.fromJson(json['media'] ?? {}),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class StoryUser {
  final String id;
  final String username;
  final String? profilePicture;
  final List<StoryModel> stories;
  final bool hasUnseen;

  StoryUser({
    required this.id,
    required this.username,
    this.profilePicture,
    required this.stories,
    this.hasUnseen = true,
  });

  factory StoryUser.fromJson(Map<String, dynamic> json) {
    var list = json['stories'] as List? ?? [];
    List<StoryModel> storiesList = list.map((i) => StoryModel.fromJson(i)).toList();
    
    return StoryUser(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      profilePicture: json['profilePicture'],
      stories: storiesList,
      hasUnseen: json['hasUnseen'] ?? true,
    );
  }

  static List<StoryUser> dummy() {
    return List.generate(5, (index) {
      return StoryUser(
        id: 'user_$index',
        username: 'user_$index',
        profilePicture: 'https://i.pravatar.cc/150?img=${index + 1}',
        hasUnseen: true,
        stories: List.generate(3, (storyIndex) {
          return StoryModel(
            id: 'story_${index}_$storyIndex',
            userId: 'user_$index',
            media: StoryMedia(
              id: 'media_${index}_$storyIndex',
              url: 'https://picsum.photos/seed/${index}_$storyIndex/1080/1920',
              type: 'image',
              durationSeconds: 5,
            ),
            createdAt: DateTime.now().subtract(Duration(hours: storyIndex)),
          );
        }),
      );
    });
  }
}
