import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/features/product/presentation/widgets/product_image_carousel.dart';

Widget _buildTestWidget({
  required List<String> images,
  String? activeImageUrl,
}) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: ProductImageCarousel(
        images: images,
        activeImageUrl: activeImageUrl,
      ),
    ),
  ),
);

List<double?> _getDotWidths(WidgetTester tester, int count) {
  final dots = tester.widgetList<AnimatedContainer>(
    find.descendant(
      of: find.byType(Stack),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return dots.take(count).map((d) => d.constraints?.maxWidth).toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sampleImages = [
    'assets/images/mousa_store.png',
    'assets/images/services_banner_ar.jpg',
    'assets/images/services_banner_en.jpg',
    'assets/images/services_banner_light_ar.jpg',
  ];

  group('ProductImageCarousel flicker prevention', () {
    testWidgets(
      'tapping thumbnail 3 jumps indicator directly without flickering through 1 or 2',
      (tester) async {
        await tester.pumpWidget(_buildTestWidget(images: sampleImages));
        await tester.pumpAndSettle();

        expect(_getDotWidths(tester, sampleImages.length), [18, 6, 6, 6]);

        // Tap thumbnail #3 (index 3)
        final thumb3 = find.byKey(
          ValueKey('thumb_3_${sampleImages[3]}'),
        );
        await tester.tap(thumb3);

        // Check several intermediate frames of the 300ms carousel animation
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(
            _getDotWidths(tester, sampleImages.length),
            [6, 6, 6, 18],
            reason: 'Dot indicator should stay on index 3 during animation frame $i',
          );
        }

        await tester.pumpAndSettle();
        expect(_getDotWidths(tester, sampleImages.length), [6, 6, 6, 18]);
      },
    );

    testWidgets(
      'thumbnail AppImage uses fixed dimensions and cache size regardless of selection',
      (tester) async {
        await tester.pumpWidget(_buildTestWidget(images: sampleImages));
        await tester.pumpAndSettle();

        final thumb0ImageBefore = tester.widget<AppImage>(
          find.descendant(
            of: find.byKey(ValueKey('thumb_0_${sampleImages[0]}')),
            matching: find.byType(AppImage),
          ),
        );
        final thumb3ImageBefore = tester.widget<AppImage>(
          find.descendant(
            of: find.byKey(ValueKey('thumb_3_${sampleImages[3]}')),
            matching: find.byType(AppImage),
          ),
        );

        expect(thumb0ImageBefore.width, 58);
        expect(thumb0ImageBefore.height, 58);
        expect(thumb0ImageBefore.cacheWidth, isNotNull);
        expect(thumb0ImageBefore.cacheHeight, isNotNull);
        expect(thumb0ImageBefore.cacheWidth, thumb3ImageBefore.cacheWidth);
        expect(thumb0ImageBefore.cacheHeight, thumb3ImageBefore.cacheHeight);
        expect(thumb0ImageBefore.fadeInDuration, Duration.zero);
        expect(thumb0ImageBefore.fadeOutDuration, Duration.zero);
      },
    );

    testWidgets(
      'updating activeImageUrl moves indicator directly to target image',
      (tester) async {
        await tester.pumpWidget(
          _buildTestWidget(
            images: sampleImages,
            activeImageUrl: sampleImages[0],
          ),
        );
        await tester.pumpAndSettle();
        expect(_getDotWidths(tester, sampleImages.length), [18, 6, 6, 6]);

        await tester.pumpWidget(
          _buildTestWidget(
            images: sampleImages,
            activeImageUrl: sampleImages[2],
          ),
        );

        await tester.pump(const Duration(milliseconds: 100));
        expect(_getDotWidths(tester, sampleImages.length), [6, 6, 18, 6]);

        await tester.pumpAndSettle();
        expect(_getDotWidths(tester, sampleImages.length), [6, 6, 18, 6]);
      },
    );
  });
}
