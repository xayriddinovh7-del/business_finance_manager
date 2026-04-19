import 'package:flutter/material.dart';
import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.type,
    required super.color,
    required super.icon,
    required super.isSystem,
    required super.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final colorHex = json['color'] as String? ?? '#6B7280';
    final colorValue = int.tryParse(
          colorHex.replaceFirst('#', '0xFF'),
        ) ??
        0xFF6B7280;

    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: TransactionTypeX.fromString(json['type'] as String),
      color: Color(colorValue),
      icon: json['icon'] as String? ?? 'category',
      isSystem: json['is_system'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type.value,
        'color': '#${color.value.toRadixString(16).substring(2).toUpperCase()}',
        'icon': icon,
        'is_system': isSystem,
      };
}
