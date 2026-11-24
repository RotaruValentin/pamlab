import 'package:equatable/equatable.dart';
import '../../data/models/recipe_model.dart';

abstract class RecipeState extends Equatable {
  const RecipeState();

  @override
  List<Object?> get props => [];
}

/// Starea inițială înainte de încărcare
class RecipeInitial extends RecipeState {}

/// Starea în care datele sunt în curs de încărcare
class RecipeLoading extends RecipeState {}

/// Starea de succes cu date încărcate, filtrat și sortat
class RecipeSuccess extends RecipeState {
  final List<RecipeModel> allRecipes;
  final List<RecipeModel> filteredRecipes;
  final String searchQuery;
  final String selectedCategory;
  final String selectedSort;

  const RecipeSuccess({
    required this.allRecipes,
    required this.filteredRecipes,
    this.searchQuery = '',
    this.selectedCategory = 'Toate',
    this.selectedSort = 'rating_desc',
  });

  RecipeSuccess copyWith({
    List<RecipeModel>? allRecipes,
    List<RecipeModel>? filteredRecipes,
    String? searchQuery,
    String? selectedCategory,
    String? selectedSort,
  }) {
    return RecipeSuccess(
      allRecipes: allRecipes ?? this.allRecipes,
      filteredRecipes: filteredRecipes ?? this.filteredRecipes,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSort: selectedSort ?? this.selectedSort,
    );
  }

  @override
  List<Object?> get props => [
        allRecipes,
        filteredRecipes,
        searchQuery,
        selectedCategory,
        selectedSort,
      ];
}

/// Starea în care nu există niciun rezultat (de exemplu la filtrare/căutare fără meciuri)
class RecipeEmpty extends RecipeState {
  final String message;

  const RecipeEmpty({this.message = 'Nicio rețetă găsită'});

  @override
  List<Object?> get props => [message];
}

/// Starea în care a apărut o eroare la încărcare
class RecipeError extends RecipeState {
  final String errorMessage;

  const RecipeError(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
