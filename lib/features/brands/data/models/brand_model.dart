import 'package:mousa_store/core/utils/json_parsers.dart';
import 'package:mousa_store/features/brands/domain/entities/brand.dart';

final class BrandModel {
  const BrandModel({
    required this.id,
    required this.name,
    required this.imagePath,
    this.createdAt,
    this.updatedAt,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) => BrandModel(
    id: JsonParsers.toInt(json['id']),
    name: json['name'] as String? ?? '',
    imagePath: json['image_path'] as String? ?? '',
    createdAt: json['created_at'] as String?,
    updatedAt: json['updated_at'] as String?,
  );

  factory BrandModel.fromEntity(Brand entity) => BrandModel(
    id: entity.id,
    name: entity.name,
    imagePath: entity.imagePath,
    createdAt: entity.createdAt,
    updatedAt: entity.updatedAt,
  );

  final int id;
  final String name;
  final String imagePath;
  final String? createdAt;
  final String? updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'name': name,
    'image_path': imagePath,
  };

  Brand toEntity() => Brand(
    id: id,
    name: name,
    imagePath: imagePath,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}
