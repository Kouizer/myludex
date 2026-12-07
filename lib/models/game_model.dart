class GameModel {
  final String id;
  final String? collectionId;
  final String title;
  final String? posterFileName;
  final double userScore;
  final String platform;
  final String status;
  final double? playTimeHours;
  final String? notes;
  final int? releaseYear;
  final DateTime createdAt;

  GameModel({
    required this.id,
    this.collectionId,
    required this.title,
    this.posterFileName,
    required this.userScore,
    required this.platform,
    required this.status,
    this.playTimeHours,
    this.notes,
    this.releaseYear,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'collectionId': collectionId,
      'title': title,
      'posterFileName': posterFileName,
      'userScore': userScore,
      'platform': platform,
      'status': status,
      'playTimeHours': playTimeHours,
      'notes': notes,
      'releaseYear': releaseYear,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory GameModel.fromMap(Map<String, dynamic> map) {
    return GameModel(
      id: map['id'],
      collectionId: map['collectionId'],
      title: map['title'],
      posterFileName: map['posterFileName'],
      userScore: (map['userScore'] as num).toDouble(),
      platform: map['platform'],
      status: map['status'],
      playTimeHours: map['playTimeHours'] != null
          ? (map['playTimeHours'] as num).toDouble()
          : null,
      notes: map['notes'],
      releaseYear: map['releaseYear'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  GameModel copyWith({
    String? id,
    String? collectionId,
    String? title,
    String? posterFileName,
    double? userScore,
    String? platform,
    String? status,
    double? playTimeHours,
    String? notes,
    int? releaseYear,
    DateTime? createdAt,
  }) {
    return GameModel(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      title: title ?? this.title,
      posterFileName: posterFileName ?? this.posterFileName,
      userScore: userScore ?? this.userScore,
      platform: platform ?? this.platform,
      status: status ?? this.status,
      playTimeHours: playTimeHours ?? this.playTimeHours,
      notes: notes ?? this.notes,
      releaseYear: releaseYear ?? this.releaseYear,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
