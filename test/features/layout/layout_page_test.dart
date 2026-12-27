import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mousa_store/core/theme/app_theme.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/layout/presentation/widgets/layout_bottom_nav.dart';
import 'package:mousa_store/features/layout/presentation/widgets/layout_tab.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

class _MockCartBloc extends MockBloc<CartEvent, CartState>
    implements CartBloc {}

void main() {
  late _MockCartBloc mockCartBloc;

  setUp(() {
    mockCartBloc = _MockCartBloc();
    when(() => mockCartBloc.state).thenReturn(const CartState());
  });

  Widget buildApp({
    required Widget child,
    Locale locale = const Locale('ar'),
    ThemeMode themeMode = ThemeMode.light,
  }) => BlocProvider<CartBloc>.value(
    value: mockCartBloc,
    child: MaterialApp(
      locale: locale,
      themeMode: themeMode,
      theme: AppThemeFactory().lightTheme,
      darkTheme: AppThemeFactory().darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    ),
  );

  group('Layout navigation widgets', () {
    testWidgets(
      'FloatingBottomNav renders home, favorites, orders, profile tabs in Arabic RTL',
      (tester) async {
        LayoutTab? tappedTab;
        await tester.pumpWidget(
          buildApp(
            child: FloatingBottomNav(
              currentTab: LayoutTab.home,
              onTabSelected: (tab) => tappedTab = tab,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.home_rounded), findsOneWidget);
        expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
        expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
        expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
        expect(find.byIcon(Icons.shopping_bag_outlined), findsNothing);
        expect(find.byIcon(Icons.shopping_bag_rounded), findsNothing);

        await tester.tap(find.byIcon(Icons.favorite_border_rounded));
        expect(tappedTab, LayoutTab.favorites);

        await tester.tap(find.byIcon(Icons.receipt_long_outlined));
        expect(tappedTab, LayoutTab.orders);
      },
    );

    testWidgets(
      'FloatingBottomNav highlights active orders tab in English dark mode',
      (tester) async {
        await tester.pumpWidget(
          buildApp(
            locale: const Locale('en'),
            themeMode: ThemeMode.dark,
            child: FloatingBottomNav(
              currentTab: LayoutTab.orders,
              onTabSelected: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.receipt_long_rounded), findsOneWidget);
        expect(find.byIcon(Icons.home_outlined), findsOneWidget);
        expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
        expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
      },
    );
  });
}
