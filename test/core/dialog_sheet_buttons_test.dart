import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/core/utils/show_login_dialog.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/category_items/presentation/widgets/filter/filter_bottom_actions.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

Widget _buildTestApp({
  required Widget child,
  ThemeMode themeMode = ThemeMode.light,
  Locale locale = const Locale('en'),
  double textScaleFactor = 1.0,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(body: child),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const Scaffold(body: Text('Auth')),
      ),
    ],
  );

  final themeFactory = AppThemeFactory();

  return MaterialApp.router(
    routerConfig: router,
    theme: themeFactory.lightTheme,
    darkTheme: themeFactory.darkTheme,
    themeMode: themeMode,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, routerChild) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScaleFactor),
      ),
      child: routerChild!,
    ),
  );
}

void main() {
  group('Dialog & Sheet button hierarchy', () {
    testWidgets(
      'showLoginDialog renders one ghost AppButton and one primary AppButton',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showLoginDialog(context),
                child: const Text('Open'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final dialogFinder = find.byType(AlertDialog);
        expect(dialogFinder, findsOneWidget);

        final buttons = tester
            .widgetList<AppButton>(
              find.descendant(
                of: dialogFinder,
                matching: find.byType(AppButton),
              ),
            )
            .toList();

        expect(buttons, hasLength(2));
        expect(
          buttons.where((b) => b.variant == AppButtonVariant.ghost),
          hasLength(1),
        );
        expect(
          buttons.where((b) => b.variant == AppButtonVariant.primary),
          hasLength(1),
        );
        expect(
          find.descendant(of: dialogFinder, matching: find.byType(TextButton)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: dialogFinder,
            matching: find.byType(ElevatedButton),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'FilterBottomActions renders disabled ghost reset and primary apply when count is 0',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            child: FilterBottomActions(
              activeFilterCount: 0,
              onApply: () {},
              onReset: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final buttons = tester
            .widgetList<AppButton>(find.byType(AppButton))
            .toList();
        expect(buttons, hasLength(2));

        final ghost = buttons.singleWhere(
          (b) => b.variant == AppButtonVariant.ghost,
        );
        final primary = buttons.singleWhere(
          (b) => b.variant == AppButtonVariant.primary,
        );
        expect(ghost.onPressed, isNull);
        expect(primary.onPressed, isNotNull);
        expect(find.byType(OutlinedButton), findsNothing);
        expect(find.byType(CustomButton), findsNothing);
      },
    );

    testWidgets(
      'FilterBottomActions renders enabled ghost reset and primary apply with count badge text',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(
            child: FilterBottomActions(
              activeFilterCount: 2,
              onApply: () {},
              onReset: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final buttons = tester
            .widgetList<AppButton>(find.byType(AppButton))
            .toList();
        expect(buttons, hasLength(2));

        final ghost = buttons.singleWhere(
          (b) => b.variant == AppButtonVariant.ghost,
        );
        final primary = buttons.singleWhere(
          (b) => b.variant == AppButtonVariant.primary,
        );
        expect(ghost.onPressed, isNotNull);
        expect(primary.text, contains('(2)'));
      },
    );

    testWidgets(
      'showLoginDialog renders cleanly in Arabic RTL dark mode on narrow viewport at 2.0x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _buildTestApp(
            themeMode: ThemeMode.dark,
            locale: const Locale('ar'),
            textScaleFactor: 2.0,
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showLoginDialog(context),
                child: const Text('Open'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AppButton), findsNWidgets(2));
      },
    );

    testWidgets(
      'FilterBottomActions renders cleanly in Arabic RTL dark mode on narrow viewport at 2.0x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _buildTestApp(
            themeMode: ThemeMode.dark,
            locale: const Locale('ar'),
            textScaleFactor: 2.0,
            child: FilterBottomActions(
              activeFilterCount: 3,
              onApply: () {},
              onReset: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AppButton), findsNWidgets(2));
      },
    );
  });
}
