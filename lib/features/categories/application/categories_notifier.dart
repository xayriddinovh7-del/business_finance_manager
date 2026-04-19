
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/categories_repository.dart';
import '../domain/entities/category.dart';
import '../../../core/providers/providers.dart';

final categoriesProvider =
    AsyncNotifierProvider<CategoriesNotifier, List<Category>>(
  CategoriesNotifier.new,
);

class CategoriesNotifier extends AsyncNotifier<List<Category>> {
  CategoriesRepository get _repo => ref.read(categoriesRepositoryProvider);

  @override
  Future<List<Category>> build() => _repo.getAll();

  Future<void> create({
    required String name,
    required TransactionType type,
    required String color,
    required String icon,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _repo.create(name: name, type: type, color: color, icon: icon);
      return _repo.getAll();
    });
  }

  Future<void> delete(String id) async {
    state = await AsyncValue.guard(() async {
      await _repo.delete(id);
      return _repo.getAll();
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.getAll());
  }
}

final categoryByTypeProvider =
    FutureProvider.family<List<Category>, TransactionType>((ref, type) async {
  final repo = ref.watch(categoriesRepositoryProvider);
  return repo.getByType(type);
});
