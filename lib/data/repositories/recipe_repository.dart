import '../datasources/recipe_local_datasource.dart';
import '../models/recipe_model.dart';

class RecipeRepository {
  final RecipeLocalDataSource localDataSource;

  RecipeRepository({required this.localDataSource});

  Future<List<RecipeModel>> getRecipes() async {
    return await localDataSource.loadRecipes();
  }
}
