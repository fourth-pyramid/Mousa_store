import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

Widget _wrap({
  required Widget child,
  required ThemeData theme,
  bool disableAnimations = false,
}) => MaterialApp(
  theme: theme,
  builder: (context, widget) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(disableAnimations: disableAnimations),
    child: widget!,
  ),
  home: Scaffold(body: child),
);

void main() {
  group('AppSkeletonizer', () {
    testWidgets('renders Skeletonizer in light theme with ShimmerEffect', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().lightTheme,
          child: const AppSkeletonizer(
            child: Column(
              children: [
                Text('Loading Title'),
                Bone.circle(size: 32),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final skeletonizer = tester.widget<Skeletonizer>(
        find.byWidgetPredicate((w) => w is Skeletonizer),
      );
      expect(skeletonizer.enabled, isTrue);
      expect(skeletonizer.effect, isA<ShimmerEffect>());
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Skeletonizer in dark theme with ShimmerEffect', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().darkTheme,
          child: const AppSkeletonizer(child: Text('Dark Loading')),
        ),
      );
      await tester.pump();

      final skeletonizer = tester.widget<Skeletonizer>(
        find.byWidgetPredicate((w) => w is Skeletonizer),
      );
      expect(skeletonizer.enabled, isTrue);
      expect(skeletonizer.effect, isA<ShimmerEffect>());
      expect(tester.takeException(), isNull);
    });

    testWidgets('uses SolidColorEffect when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().darkTheme,
          disableAnimations: true,
          child: const AppSkeletonizer(child: Text('Static Loading')),
        ),
      );
      await tester.pump();

      final skeletonizer = tester.widget<Skeletonizer>(
        find.byWidgetPredicate((w) => w is Skeletonizer),
      );
      expect(skeletonizer.effect, isA<SolidColorEffect>());
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppSkeletonizerSliver renders cleanly inside CustomScrollView', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          theme: AppThemeFactory().darkTheme,
          child: CustomScrollView(
            slivers: [
              AppSkeletonizerSliver(
                sliver: SliverList.builder(
                  itemCount: 3,
                  itemBuilder: (context, index) => const ListTile(
                    title: Text('Item title'),
                    subtitle: Text('Item subtitle'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AppSkeletonizerSliver), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
