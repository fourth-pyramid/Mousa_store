import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';

Widget _buildHost(void Function(BuildContext context) onPressed) => MaterialApp(
  home: Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: ElevatedButton(
          onPressed: () => onPressed(context),
          child: const Text('Show'),
        ),
      ),
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CustomSnackBar', () {
    testWidgets('renders message in top overlay with inferred success icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildHost(
          (context) => CustomSnackBar.show(context, 'تم إضافة المنتج إلى السلة'),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('تم إضافة المنتج إلى السلة'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('تم إضافة المنتج إلى السلة'), findsNothing);
    });

    testWidgets('infers error icon for failure messages', (tester) async {
      await tester.pumpWidget(
        _buildHost(
          (context) => CustomSnackBar.show(context, 'حدث خطأ أثناء العملية'),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('حدث خطأ أثناء العملية'), findsOneWidget);
      expect(find.byIcon(Icons.error_rounded), findsOneWidget);

      CustomSnackBar.dismiss();
      await tester.pumpAndSettle();
      expect(find.text('حدث خطأ أثناء العملية'), findsNothing);
    });

    testWidgets('replaces previous toast immediately without stacking', (
      tester,
    ) async {
      var counter = 0;
      await tester.pumpWidget(
        _buildHost(
          (context) => CustomSnackBar.show(context, 'رسالة ${++counter}'),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(find.text('رسالة 1'), findsOneWidget);

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(find.text('رسالة 1'), findsNothing);
      expect(find.text('رسالة 2'), findsOneWidget);

      await tester.tap(find.text('رسالة 2'));
      await tester.pumpAndSettle();
      expect(find.text('رسالة 2'), findsNothing);
    });
  });
}
