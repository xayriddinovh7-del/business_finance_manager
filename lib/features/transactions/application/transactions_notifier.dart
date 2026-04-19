import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/transactions_repository.dart';
import '../domain/entities/transaction.dart';
import '../../../core/providers/providers.dart';
import '../../../features/categories/domain/entities/category.dart';

final transactionsFilterProvider =
    StateProvider<TransactionsFilter>((ref) => const TransactionsFilter());

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<Transaction>>(
  TransactionsNotifier.new,
);

class TransactionsNotifier extends AsyncNotifier<List<Transaction>> {
  TransactionsRepository get _repo => ref.read(transactionsRepositoryProvider);

  @override
  Future<List<Transaction>> build() {
    final filter = ref.watch(transactionsFilterProvider);
    return _repo.getAll(filter: filter);
  }

  Future<void> add({
    required double amount,
    required TransactionType type,
    String? categoryId,
    String? note,
    DateTime? date,
  }) async {
    state = await AsyncValue.guard(() async {
      await _repo.create(
        amount: amount,
        type: type,
        categoryId: categoryId,
        note: note,
        date: date,
      );
      final filter = ref.read(transactionsFilterProvider);
      return _repo.getAll(filter: filter);
    });
  }

  Future<void> edit({
    required String id,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? note,
    DateTime? date,
  }) async {
    state = await AsyncValue.guard(() async {
      await _repo.update(
        id: id,
        amount: amount,
        type: type,
        categoryId: categoryId,
        note: note,
        date: date,
      );
      final filter = ref.read(transactionsFilterProvider);
      return _repo.getAll(filter: filter);
    });
  }

  Future<void> remove(String id) async {
    state = await AsyncValue.guard(() async {
      await _repo.delete(id);
      final filter = ref.read(transactionsFilterProvider);
      return _repo.getAll(filter: filter);
    });
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final filter = ref.read(transactionsFilterProvider);
    state = await AsyncValue.guard(() => _repo.getAll(filter: filter));
  }
}

final recentTransactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  return repo.getAll(limit: 10);
});
