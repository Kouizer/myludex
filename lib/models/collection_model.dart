class CollectionModel {
  final String id;
  final String title;
  final String? posterFileName;
  final double userScore;
  final String? description;
  final DateTime createdAt;

  CollectionModel({
    required this.id,
    required this.title,
    this.posterFileName,
    required this.userScore,
    this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'posterFileName': posterFileName,
      'userScore': userScore,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CollectionModel.fromMap(Map<String, dynamic> map) {
    return CollectionModel(
      id: map['id'],
      title: map['title'],
      posterFileName: map['posterFileName'],
      userScore: (map['userScore'] as num).toDouble(),
      description: map['description'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  CollectionModel copyWith({
    String? id,
    String? title,
    String? posterFileName,
    double? userScore,
    String? description,
    DateTime? createdAt,
  }) {
    return CollectionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      posterFileName: posterFileName ?? this.posterFileName,
      userScore: userScore ?? this.userScore,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
