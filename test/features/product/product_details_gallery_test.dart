import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/features/product/data/datasources/product_remote_data_source.dart';
import 'package:mousa_store/features/product/data/models/product_details_response.dart';
import 'package:mousa_store/features/product/data/repositories/product_repository_impl.dart';

class MockProductRemoteDataSource extends Mock
    implements ProductRemoteDataSource {}

void main() {
  group('ProductDetail Gallery & Repository Cache', () {
    test('allGalleryImages aggregates product and all variant images without duplicates', () {
      final product = ProductDetail.fromJson({
        'id': 1,
        'stock': 10,
        'name': 'Case',
        'desc': 'Phone case',
        'image_path': 'https://cdn.example.com/main.jpg',
        'images_path': [
          'https://cdn.example.com/main.jpg',
          'https://cdn.example.com/side.jpg',
        ],
        'images': [
          {'url': 'https://cdn.example.com/back.jpg'},
          'https://cdn.example.com/side.jpg',
        ],
        'variants': [
          {
            'id': 10,
            'price': '100',
            'stock': 5,
            'image_path': 'https://cdn.example.com/red.jpg',
            'images_path': [
              'https://cdn.example.com/red.jpg',
              'https://cdn.example.com/red-2.jpg',
            ],
            'images': ['https://cdn.example.com/red-3.jpg'],
          },
          {
            'id': 11,
            'price': '100',
            'stock': 3,
            'image_path': 'https://cdn.example.com/blue.jpg',
            'images_path': ['https://cdn.example.com/main.jpg'],
          },
        ],
      });

      expect(
        product.allGalleryImages,
        equals([
          'https://cdn.example.com/main.jpg',
          'https://cdn.example.com/side.jpg',
          'https://cdn.example.com/back.jpg',
          'https://cdn.example.com/red.jpg',
          'https://cdn.example.com/red-2.jpg',
          'https://cdn.example.com/red-3.jpg',
          'https://cdn.example.com/blue.jpg',
        ]),
      );
    });

    test('ProductRepositoryImpl caches product details within TTL', () async {
      final mockRemote = MockProductRemoteDataSource();
      final response = ProductDetailsResponse(
        success: true,
        message: 'ok',
        data: ProductDetail(id: 7, stock: 2, name: 'Cable', desc: 'USB-C'),
      );
      when(
        () => mockRemote.getProduct(productId: 7),
      ).thenAnswer((_) async => response);

      final repo = ProductRepositoryImpl(mockRemote);
      final first = await repo.getProduct(productId: 7);
      final second = await repo.getProduct(productId: 7);

      expect(first.fold((_) => -1, (r) => r.data.id), equals(7));
      expect(second.fold((_) => -1, (r) => r.data.id), equals(7));
      verify(() => mockRemote.getProduct(productId: 7)).called(1);

      await repo.getProduct(productId: 7, forceRefresh: true);
      verify(() => mockRemote.getProduct(productId: 7)).called(1);
    });
  });
}
