import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/recipe_model.dart';
import '../../data/repositories/recipe_repository.dart';
import 'recipe_state.dart';

class RecipeCubit extends Cubit<RecipeState> {
  final RecipeRepository repository;

  List<RecipeModel> _allRecipes = [];
  String _currentSearchQuery = '';
  String _currentCategory = 'Toate';
  String _currentSort = 'rating_desc';

  RecipeCubit({required this.repository}) : super(RecipeInitial());

  /// Încărcarea rețetelor din repository
  Future<void> fetchRecipes() async {
    emit(RecipeLoading());
    try {
      _allRecipes = await repository.getRecipes();
      _applyFilterAndSort();
    } catch (e) {
      emit(RecipeError('A apărut o eroare la încărcarea datelor: $e'));
    }
  }

  /// Reîncărcare la Pull-to-Refresh
  Future<void> refreshRecipes() async {
    await fetchRecipes();
  }

  /// Căutare în timp real
  void searchRecipes(String query) {
    _currentSearchQuery = query;
    _applyFilterAndSort();
  }

  /// Filtrare după categorie
  void filterByCategory(String category) {
    _currentCategory = category;
    _applyFilterAndSort();
  }

  /// Sortare după criteriu
  void sortRecipes(String sortOption) {
    _currentSort = sortOption;
    _applyFilterAndSort();
  }

  /// Comutare stare Favorite
  void toggleFavorite(String recipeId) {
    _allRecipes = _allRecipes.map((recipe) {
      if (recipe.id == recipeId) {
        return recipe.copyWith(isFavorite: !recipe.isFavorite);
      }
      return recipe;
    }).toList();

    _applyFilterAndSort();
  }

  /// Aplică căutarea, filtrarea și sortarea asupra listei
  void _applyFilterAndSort() {
    List<RecipeModel> list = List.from(_allRecipes);

    // 1. Filtrare după căutare
    if (_currentSearchQuery.isNotEmpty) {
      final q = _currentSearchQuery.toLowerCase();
      list = list.where((r) {
        return r.title.toLowerCase().contains(q) ||
            r.description.toLowerCase().contains(q) ||
            r.category.toLowerCase().contains(q);
      }).toList();
    }

    // 2. Filtrare după categorie
    if (_currentCategory != 'Toate') {
      list = list.where((r) => r.category == _currentCategory).toList();
    }

    // 3. Sortare
    switch (_currentSort) {
      case 'name_asc':
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'name_desc':
        list.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'rating_asc':
        list.sort((a, b) => a.rating.compareTo(b.rating));
        break;
      case 'rating_desc':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'date_asc':
        list.sort((a, b) => a.dateAdded.compareTo(b.dateAdded));
        break;
      case 'date_desc':
        list.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
        break;
    }

    if (list.isEmpty) {
      emit(const RecipeEmpty(message: 'Niciun rezultat pentru căutarea ta.'));
    } else {
      emit(RecipeSuccess(
        allRecipes: _allRecipes,
        filteredRecipes: list,
        searchQuery: _currentSearchQuery,
        selectedCategory: _currentCategory,
        selectedSort: _currentSort,
      ));
    }
  }
}
