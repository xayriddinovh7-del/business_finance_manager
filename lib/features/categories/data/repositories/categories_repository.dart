import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/category.dart';
import '../models/category_model.dart';

class CategoriesRepository {
  CategoriesRepository(this._client);

  final SupabaseClient _client;

  Future<List<Category>> getAll() async {
    final response = await _client
        .from('categories')
        .select()
        .order('is_system', ascending: false)
        .order('name');
    return (response as List)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> getByType(TransactionType type) async {
    final response = await _client
        .from('categories')
        .select()
        .eq('type', type.value)
        .order('is_system', ascending: false)
        .order('name');
    return (response as List)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Category> create({
    required String name,
    required TransactionType type,
    required String color,
    required String icon,
  }) async {
    final response = await _client
        .from('categories')
        .insert({
          'name': name,
          'type': type.value,
          'color': color,
          'icon': icon,
          'is_system': false,
        })
        .select()
        .single();
    return CategoryModel.fromJson(response);
  }

  Future<Category> update({
    required String id,
    String? name,
    String? color,
    String? icon,
  }) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (color != null) updates['color'] = color;
    if (icon != null) updates['icon'] = icon;

    final response = await _client
        .from('categories')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return CategoryModel.fromJson(response);
  }

  Future<void> delete(String id) async {
    await _client.from('categories').delete().eq('id', id).eq('is_system', false);
  }

  Stream<List<Category>> watchAll() {
    return _client
        .from('categories')
        .stream(primaryKey: ['id'])
        .order('name')
        .map((data) => data
            .map((e) => CategoryModel.fromJson(e))
            .toList());
  }
}
