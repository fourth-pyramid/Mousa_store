import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/features/auth/data/models/user.dart';
import 'package:mousa_store/features/profile/presentation/widgets/language_selection_sheet.dart';
import 'package:mousa_store/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:mousa_store/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:mousa_store/features/profile/presentation/widgets/profile_quick_actions.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/language_bloc.dart';
import 'package:mousa_store/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap({
  required Widget child,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
}) {
  final factory = AppThemeFactory();
  return MaterialApp(
    locale: locale,
    theme: factory.lightTheme,
    darkTheme: factory.darkTheme,
    themeMode: themeMode,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final sampleUser = User(
    id: 1,
    firstName: 'Ahmed',
    lastName: 'Mousa',
    userType: 'customer',
    email: 'ahmed@example.com',
    phone: '01000000000',
    isVerified: true,
  );

  group('ProfileHeaderCard widget tests', () {
    testWidgets('renders logged-in user initials, name, email, and edit tap', (
      tester,
    ) async {
      var editTapped = false;
      await tester.pumpWidget(
        _wrap(
          child: ProfileHeaderCard(
            isLoggedIn: true,
            user: sampleUser,
            onEditTap: () => editTapped = true,
            onLoginTap: () {},
            onSignUpTap: () {},
          ),
        ),
      );

      expect(find.text('AM'), findsOneWidget);
      expect(find.text('Ahmed Mousa'), findsOneWidget);
      expect(find.text('ahmed@example.com'), findsOneWidget);
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      expect(editTapped, isTrue);
    });

    testWidgets('renders guest welcome card in Arabic RTL dark mode', (
      tester,
    ) async {
      var loginTapped = false;
      var signUpTapped = false;
      await tester.pumpWidget(
        _wrap(
          locale: const Locale('ar'),
          themeMode: ThemeMode.dark,
          child: ProfileHeaderCard(
            isLoggedIn: false,
            onEditTap: () {},
            onLoginTap: () => loginTapped = true,
            onSignUpTap: () => signUpTapped = true,
          ),
        ),
      );

      expect(find.text('أهلاً بك في موسى ستور'), findsOneWidget);
      await tester.tap(find.text('تسجيل الدخول'));
      expect(loginTapped, isTrue);
      await tester.tap(find.text('إنشاء حساب'));
      expect(signUpTapped, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('ProfileQuickActions widget tests', () {
    testWidgets('invokes callbacks for orders, favorites, and addresses', (
      tester,
    ) async {
      var orders = false;
      var favorites = false;
      var addresses = false;
      await tester.pumpWidget(
        _wrap(
          child: ProfileQuickActions(
            onOrdersTap: () => orders = true,
            onFavoritesTap: () => favorites = true,
            onAddressesTap: () => addresses = true,
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('profile_quick_orders')));
      await tester.tap(find.byKey(const Key('profile_quick_favorites')));
      await tester.tap(find.byKey(const Key('profile_quick_addresses')));

      expect(orders, isTrue);
      expect(favorites, isTrue);
      expect(addresses, isTrue);
    });
  });

  group('ProfileMenuSection and ProfileLogoutCard tests', () {
    testWidgets('renders grouped items, trailing text, and logout card', (
      tester,
    ) async {
      var rowTapped = false;
      var logoutTapped = false;
      await tester.pumpWidget(
        _wrap(
          child: Column(
            children: [
              ProfileMenuSection(
                title: 'Settings',
                items: [
                  ProfileMenuItem(
                    itemKey: const Key('test_item'),
                    title: 'Language',
                    trailingText: 'English',
                    icon: Icons.language_rounded,
                    onTap: () => rowTapped = true,
                  ),
                ],
              ),
              ProfileLogoutCard(onTap: () => logoutTapped = true),
            ],
          ),
        ),
      );

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      await tester.tap(find.byKey(const Key('test_item')));
      await tester.tap(find.byType(ProfileLogoutCard));

      expect(rowTapped, isTrue);
      expect(logoutTapped, isTrue);
    });
  });

  group('LanguageSelectionSheet widget tests', () {
    testWidgets('renders typographic code badges EN and ع without emojis', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final bloc = LanguageBloc(initialLocale: const Locale('en'));
      addTearDown(bloc.close);

      await tester.pumpWidget(
        BlocProvider<LanguageBloc>.value(
          value: bloc,
          child: _wrap(child: const LanguageSelectionSheet()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EN'), findsOneWidget);
      expect(find.text('ع'), findsOneWidget);
      expect(find.text('🇺🇸'), findsNothing);
      expect(find.text('🇪🇬'), findsNothing);
    });
  });
}
