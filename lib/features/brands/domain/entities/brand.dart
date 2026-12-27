import 'package:freezed_annotation/freezed_annotation.dart';

part 'brand.freezed.dart';

@Freezed(toJson: false, fromJson: false)
abstract class Brand with _$Brand {
  const Brand._();

  const factory Brand({
    required int id,
    required String name,
    required String imagePath,
    String? createdAt,
    String? updatedAt,
  }) = _Brand;
}
