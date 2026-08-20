class ActivityModel {
  final String id;
  final String name;
  final String category;
  final String difficulty;
  final String description;
  final String instructions;
  final List<String> requiredObjects;
  final String? imageUrl;
  final String? videoUrl;
  final bool isFavorite;

  const ActivityModel({
    required this.id,
    required this.name,
    required this.category,
    required this.difficulty,
    required this.description,
    required this.instructions,
    required this.requiredObjects,
    this.imageUrl,
    this.videoUrl,
    this.isFavorite = false,
  });

  ActivityModel copyWith({
    String? id,
    String? name,
    String? category,
    String? difficulty,
    String? description,
    String? instructions,
    List<String>? requiredObjects,
    String? imageUrl,
    String? videoUrl,
    bool? isFavorite,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      requiredObjects: requiredObjects ?? this.requiredObjects,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory ActivityModel.fromJson(Map<String, dynamic> json, {bool isFavorite = false}) {
    return ActivityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      description: json['description'] as String,
      instructions: json['instructions'] as String,
      requiredObjects: List<String>.from(json['required_objects'] ?? []),
      imageUrl: json['image_url'] as String?,
      videoUrl: json['video_url'] as String?,
      isFavorite: isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'difficulty': difficulty,
      'description': description,
      'instructions': instructions,
      'required_objects': requiredObjects,
      'image_url': imageUrl,
      'video_url': videoUrl,
    };
  }
}
