import 'package:mousa_store/core/utils/json_parsers.dart';
import 'package:mousa_store/features/categories/domain/entities/category.dart';

final class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    this.createdAt,
    this.updatedAt,
    this.imagePath,
    this.parentId,
    this.sortOrder,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: JsonParsers.toInt(json['id']),
    name: json['name'] as String? ?? '',
    parentId: JsonParsers.toIntOrNull(json['parent_id']),
    sortOrder: JsonParsers.toIntOrNull(json['sort_order']),
    createdAt: json['created_at'] != null
        ? DateTime.tryParse(json['created_at'].toString())
        : null,
    updatedAt: json['updated_at'] != null
        ? DateTime.tryParse(json['updated_at'].toString())
        : null,
    imagePath: json['image_path'] as String?,
  );

  factory CategoryModel.fromEntity(Category entity) => CategoryModel(
    id: entity.id,
    name: entity.name,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
    imagePath: entity.imagePath,
    parentId: entity.parentId,
    sortOrder: entity.sortOrder,
  );

  final int id;
  final String name;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? imagePath;
  final int? parentId;
  final int? sortOrder;

  Map<String, dynamic> toJson() => {
    'id': id,
    'parent_id': parentId,
    'sort_order': sortOrder,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'name': name,
    'image_path': imagePath,
  };

  Category toEntity() => Category(
    id: id,
    name: name,
    createdAt: createdAt,
    updatedAt: updatedAt,
    imagePath: imagePath,
    parentId: parentId,
    sortOrder: sortOrder,
  );
}
