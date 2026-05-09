import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/category.dart';
import 'database_provider.dart';

final categoryListProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchAll();
});

final categoryMapProvider = FutureProvider<Map<String, Category>>((ref) async {
  final categories = await ref.watch(categoryListProvider.future);
  return {for (final c in categories) c.id: c};
});
