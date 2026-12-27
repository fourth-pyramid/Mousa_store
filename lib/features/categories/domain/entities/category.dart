import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

@Freezed(toJson: false, fromJson: false)
abstract class Category with _$Category {
  const Category._();

  const factory Category({
    required int id,
    required String name,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imagePath,
    int? parentId,
    int? sortOrder,
  }) = _Category;
}
