import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_router.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/features/auth/presentation/pages/auth_page.dart';
import 'package:mousa_store/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await CacheHelper.init();
    setupDi();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildSubject({Locale locale = const Locale('ar')}) {
    final router = createAppRouter(
      navigatorKey: GlobalKey<NavigatorState>(),
      isFirstOpen: true,
    );
    return MaterialApp.router(
      routerConfig: router,
      locale: locale,
      theme: AppThemeFactory().lightTheme,
      darkTheme: AppThemeFactory().darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }

  group('OnboardingPage Widget Tests', () {
    testWidgets('respects Arabic RTL directionality and advances slides', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      // Verify Arabic RTL is preserved (not forced to LTR)
      final titleFinder = find.text('كل ما يخص هاتفك في مكان واحد');
      expect(titleFinder, findsOneWidget);
      expect(
        Directionality.of(tester.element(titleFinder)),
        equals(TextDirection.rtl),
      );
      expect(find.text('01 / 03'), findsOneWidget);
      expect(find.text('تخطى'), findsOneWidget);

      // Tap Next -> Slide 2
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('02 / 03'), findsOneWidget);
      expect(find.text('خيارات واسعة من علاماتك المفضلة'), findsOneWidget);

      // Tap Next -> Slide 3 (Final slide shows Login & Sign Up)
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      expect(find.text('03 / 03'), findsOneWidget);
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('إنشاء حساب'), findsOneWidget);
    });

    testWidgets('Skip button marks first open done and navigates to AuthView', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(locale: const Locale('en')));
      await tester.pumpAndSettle();

      expect(CacheHelper.isFirstOpen(), isTrue);

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(CacheHelper.isFirstOpen(), isFalse);
      expect(find.byType(AuthView), findsOneWidget);
    });

    testWidgets(
      'Final slide Sign Up button marks first open done and opens signup tab',
      (tester) async {
        await tester.pumpWidget(buildSubject(locale: const Locale('en')));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sign Up'));
        await tester.pumpAndSettle();

        expect(CacheHelper.isFirstOpen(), isFalse);
        final authView = tester.widget<AuthView>(find.byType(AuthView));
        expect(authView.startWithLogin, isFalse);
      },
    );
  });
}
