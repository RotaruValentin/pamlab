import 'package:equatable/equatable.dart';

class RecipeModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final double rating;
  final int prepTimeMinutes;
  final int calories;
  final String imageUrl;
  final String dateAdded;
  final bool isFavorite;
  final List<String> ingredients;
  final String instructions;

  const RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.rating,
    required this.prepTimeMinutes,
    required this.calories,
    required this.imageUrl,
    required this.dateAdded,
    this.isFavorite = false,
    required this.ingredients,
    required this.instructions,
  });

  RecipeModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    double? rating,
    int? prepTimeMinutes,
    int? calories,
    String? imageUrl,
    String? dateAdded,
    bool? isFavorite,
    List<String>? ingredients,
    String? instructions,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      calories: calories ?? this.calories,
      imageUrl: imageUrl ?? this.imageUrl,
      dateAdded: dateAdded ?? this.dateAdded,
      isFavorite: isFavorite ?? this.isFavorite,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
    );
  }

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      rating: (json['rating'] as num).toDouble(),
      prepTimeMinutes: json['prepTimeMinutes'] as int,
      calories: json['calories'] as int,
      imageUrl: json['imageUrl'] as String,
      dateAdded: json['dateAdded'] as String,
      isFavorite: json['isFavorite'] as bool? ?? false,
      ingredients: List<String>.from(json['ingredients'] as List),
      instructions: json['instructions'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'rating': rating,
      'prepTimeMinutes': prepTimeMinutes,
      'calories': calories,
      'imageUrl': imageUrl,
      'dateAdded': dateAdded,
      'isFavorite': isFavorite,
      'ingredients': ingredients,
      'instructions': instructions,
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        rating,
        prepTimeMinutes,
        calories,
        imageUrl,
        dateAdded,
        isFavorite,
        ingredients,
        instructions,
      ];
}
