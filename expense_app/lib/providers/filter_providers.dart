import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilterState {
  final String? categoryId;
  final String searchQuery;

  const FilterState({this.categoryId, this.searchQuery = ''});

  FilterState copyWith({String? categoryId, String? searchQuery, bool clearCategory = false}) {
    return FilterState(
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class FilterNotifier extends StateNotifier<FilterState> {
  FilterNotifier() : super(const FilterState());

  void setCategoryFilter(String? categoryId) {
    state = FilterState(categoryId: categoryId, searchQuery: state.searchQuery);
  }

  void setSearchQuery(String query) {
    state = FilterState(categoryId: state.categoryId, searchQuery: query);
  }

  void clearAll() {
    state = const FilterState();
  }
}

final filterStateProvider =
    StateNotifierProvider.autoDispose<FilterNotifier, FilterState>(
  (ref) => FilterNotifier(),
);
