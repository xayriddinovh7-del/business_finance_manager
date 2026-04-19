import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/transaction.dart';
import '../models/transaction_model.dart';
import '../../../categories/domain/entities/category.dart';

class TransactionsFilter {
  const TransactionsFilter({
    this.type,
    this.categoryId,
    this.startDate,
    this.endDate,
    this.search,
  });

  final TransactionType? type;
  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? search;

  bool get isEmpty =>
      type == null &&
      categoryId == null &&
      startDate == null &&
      endDate == null &&
      (search == null || search!.isEmpty);
}

class TransactionsRepository {
  TransactionsRepository(this._client);

  final SupabaseClient _client;

  static const _selectWithCategory =
      '*, categories(id, name, type, color, icon, is_system, created_at)';

  Future<List<Transaction>> getAll({
    TransactionsFilter? filter,
    int? limit,
    int? offset,
  }) async {
    var query = _client
        .from('transactions')
        .select(_selectWithCategory);

    if (filter != null) {
      if (filter.type != null) {
        query = query.eq('type', filter.type!.value);
      }
      if (filter.categoryId != null) {
        query = query.eq('category_id', filter.categoryId!);
      }
      if (filter.startDate != null) {
        query = query.gte('date', _dateStr(filter.startDate!));
      }
      if (filter.endDate != null) {
        query = query.lte('date', _dateStr(filter.endDate!));
      }
    }

    final ordered = query.order('date', ascending: false)
        .order('created_at', ascending: false);

    final paginated = limit != null
        ? ordered.range(offset ?? 0, (offset ?? 0) + limit - 1)
        : ordered;

    final response = await paginated;
    return (response as List)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Transaction?> getById(String id) async {
    final response = await _client
        .from('transactions')
        .select(_selectWithCategory)
        .eq('id', id)
        .maybeSingle();
    if (response == null) return null;
    return TransactionModel.fromJson(response);
  }

  Future<Transaction> create({
    required double amount,
    required TransactionType type,
    String? categoryId,
    String? note,
    DateTime? date,
    TransactionSource source = TransactionSource.dashboard,
    String? telegramUserId,
  }) async {
    final response = await _client
        .from('transactions')
        .insert({
          'amount': amount,
          'type': type.value,
          'category_id': categoryId,
          'note': note,
          'date': _dateStr(date ?? DateTime.now()),
          'source': source.value,
          'telegram_user_id': telegramUserId,
        })
        .select(_selectWithCategory)
        .single();
    return TransactionModel.fromJson(response);
  }

  Future<Transaction> update({
    required String id,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? note,
    DateTime? date,
  }) async {
    final updates = <String, dynamic>{};
    if (amount != null) updates['amount'] = amount;
    if (type != null) updates['type'] = type.value;
    if (categoryId != null) updates['category_id'] = categoryId;
    if (note != null) updates['note'] = note;
    if (date != null) updates['date'] = _dateStr(date);

    final response = await _client
        .from('transactions')
        .update(updates)
        .eq('id', id)
        .select(_selectWithCategory)
        .single();
    return TransactionModel.fromJson(response);
  }

  Future<void> delete(String id) async {
    await _client.from('transactions').delete().eq('id', id);
  }

  Future<Map<String, double>> getMonthlyTotals({
    required DateTime start,
    required DateTime end,
  }) async {
    final response = await _client
        .from('transactions')
        .select('type, amount')
        .gte('date', _dateStr(start))
        .lte('date', _dateStr(end));

    double income = 0, expense = 0;
    for (final row in response as List) {
      final amount = (row['amount'] as num).toDouble();
      if (row['type'] == 'income') {
        income += amount;
      } else {
        expense += amount;
      }
    }
    return {'income': income, 'expense': expense};
  }

  Future<List<Map<String, dynamic>>> getByCategory({
    required DateTime start,
    required DateTime end,
    required TransactionType type,
  }) async {
    final response = await _client
        .from('transactions')
        .select('amount, category_id, categories(name, color)')
        .eq('type', type.value)
        .gte('date', _dateStr(start))
        .lte('date', _dateStr(end));

    final Map<String, Map<String, dynamic>> byCategory = {};
    for (final row in response as List) {
      final catId = row['category_id'] as String? ?? '__uncategorized__';
      final catData = row['categories'] as Map<String, dynamic>?;
      final catName = catData?['name'] as String? ?? 'Kategoriyasiz';
      final catColor = catData?['color'] as String? ?? '#6B7280';
      final amount = (row['amount'] as num).toDouble();

      if (byCategory.containsKey(catId)) {
        byCategory[catId]!['amount'] =
            (byCategory[catId]!['amount'] as double) + amount;
      } else {
        byCategory[catId] = {
          'categoryId': catId,
          'name': catName,
          'color': catColor,
          'amount': amount,
        };
      }
    }
    final result = byCategory.values.toList()
      ..sort((a, b) =>
          (b['amount'] as double).compareTo(a['amount'] as double));
    return result;
  }

  Future<List<Map<String, dynamic>>> getDailyTotals({
    required DateTime start,
    required DateTime end,
  }) async {
    final response = await _client
        .from('transactions')
        .select('date, type, amount')
        .gte('date', _dateStr(start))
        .lte('date', _dateStr(end))
        .order('date');

    final Map<String, Map<String, double>> byDate = {};
    for (final row in response as List) {
      final date = row['date'] as String;
      byDate.putIfAbsent(date, () => {'income': 0, 'expense': 0});
      final amount = (row['amount'] as num).toDouble();
      if (row['type'] == 'income') {
        byDate[date]!['income'] = byDate[date]!['income']! + amount;
      } else {
        byDate[date]!['expense'] = byDate[date]!['expense']! + amount;
      }
    }

    return byDate.entries
        .map((e) => {'date': e.key, ...e.value})
        .toList();
  }

  Stream<List<Transaction>> watchRecent({int limit = 10}) {
    return _client
        .from('transactions')
        .stream(primaryKey: ['id'])
        .order('date', ascending: false)
        .limit(limit)
        .map((data) => data
            .map((e) => TransactionModel.fromJson(e))
            .toList());
  }

  String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
