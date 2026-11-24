import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../models/recipe_model.dart';

abstract class RecipeLocalDataSource {
  Future<List<RecipeModel>> loadRecipes();
}

class RecipeLocalDataSourceImpl implements RecipeLocalDataSource {
  @override
  Future<List<RecipeModel>> loadRecipes() async {
    // Simulăm o întârziere asincronă de 1.5 secunde pentru afișarea stării Loading
    await Future.delayed(const Duration(milliseconds: 1500));

    try {
      final String response = await rootBundle.loadString(AppConstants.jsonAssetPath);
      final List<dynamic> data = json.decode(response) as List<dynamic>;

      return data
          .map((item) => RecipeModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Eroare la citirea fișierului JSON de date: $e');
    }
  }
}
