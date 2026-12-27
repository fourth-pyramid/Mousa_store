import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/features/auth/presentation/bloc/otp_bloc.dart';
import 'package:mousa_store/features/auth/presentation/pages/auth_page.dart';
import 'package:mousa_store/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:mousa_store/features/auth/presentation/pages/otp_page.dart';
import 'package:mousa_store/features/auth/presentation/pages/reset_password_page.dart';
import 'package:mousa_store/features/brands/presentation/bloc/brand_bloc.dart';
import 'package:mousa_store/features/brands/presentation/pages/brands_page.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/cart/presentation/pages/cart_page.dart';
import 'package:mousa_store/features/cart/presentation/pages/payment_page.dart';
import 'package:mousa_store/features/cart/presentation/widgets/cash_on_delivery.dart';
import 'package:mousa_store/features/categories/presentation/bloc/category_bloc.dart';
import 'package:mousa_store/features/categories/presentation/pages/categories_page.dart';
import 'package:mousa_store/features/category_items/domain/entities/item_fetch_type.dart';
import 'package:mousa_store/features/category_items/presentation/pages/category_items_page.dart';
import 'package:mousa_store/features/favorites/presentation/pages/favorites_page.dart';
import 'package:mousa_store/features/home/presentation/bloc/home_bloc.dart';
import 'package:mousa_store/features/home/presentation/pages/home_page.dart';
import 'package:mousa_store/features/layout/presentation/pages/layout_page.dart';
import 'package:mousa_store/features/notification/presentation/pages/notification_page.dart';
import 'package:mousa_store/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';
import 'package:mousa_store/features/orders/presentation/pages/order_details_page.dart';
import 'package:mousa_store/features/orders/presentation/pages/order_page.dart';
import 'package:mousa_store/features/policies/presentation/pages/policy_page.dart';
import 'package:mousa_store/features/product/presentation/pages/product_details_page.dart';
import 'package:mousa_store/features/profile/presentation/pages/contact_us_page.dart';
import 'package:mousa_store/features/profile/presentation/pages/privacy_policy_page.dart';
import 'package:mousa_store/features/profile/presentation/pages/profile_page.dart';
import 'package:mousa_store/features/search/presentation/bloc/search_bloc.dart';
import 'package:mousa_store/features/search/presentation/pages/search_page.dart';
import 'package:mousa_store/features/setting_profile/data/models/address_model.dart';
import 'package:mousa_store/features/setting_profile/presentation/pages/setting_profile_page.dart';
import 'package:mousa_store/features/setting_profile/presentation/widgets/add_new_address.dart';
import 'package:mousa_store/features/setting_profile/presentation/widgets/change_address.dart';
import 'package:mousa_store/features/setting_profile/presentation/widgets/change_name.dart';
import 'package:mousa_store/features/setting_profile/presentation/widgets/change_password.dart';
import 'package:mousa_store/features/setting_profile/presentation/widgets/change_phone_number.dart';

enum AppRouteTransition { fade, slideFromBottom, scale }

CustomTransitionPage<T> _buildPage<T>({
  required GoRouterState state,
  required Widget child,
  AppRouteTransition transition = AppRouteTransition.fade,
  Duration duration = const Duration(milliseconds: 280),
}) => CustomTransitionPage<T>(
  key: state.pageKey,
  child: child,
  transitionDuration: duration,
  reverseTransitionDuration: const Duration(milliseconds: 220),
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      switch (transition) {
        AppRouteTransition.fade => FadeTransition(
          opacity: animation,
          child: child,
        ),
        AppRouteTransition.scale => ScaleTransition(
          scale: animation,
          child: child,
        ),
        AppRouteTransition.slideFromBottom => SlideTransition(
          position: animation.drive(
            Tween(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeOutCubic)),
          ),
          child: child,
        ),
      },
);

/// Creates the application's [GoRouter] instance.
///
/// Optional [shellBuilder], [branchBuilders], and [pageBuilders] allow widget
/// tests to exercise the full route tree and redirect rules without wiring
/// every feature Bloc or service dependency.
GoRouter createAppRouter({
  required GlobalKey<NavigatorState> navigatorKey,
  required bool isFirstOpen,
  Widget Function(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  )?
  shellBuilder,
  Map<String, GoRouterWidgetBuilder>? branchBuilders,
  Map<String, GoRouterWidgetBuilder>? pageBuilders,
}) {
  Widget resolvePage(
    String key,
    BuildContext context,
    GoRouterState state,
    Widget Function() fallback,
  ) => pageBuilders?[key]?.call(context, state) ?? fallback();

  Widget resolveBranch(
    String key,
    BuildContext context,
    GoRouterState state,
    Widget Function() fallback,
  ) => branchBuilders?[key]?.call(context, state) ?? fallback();

  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: isFirstOpen ? AppRoutes.onboarding : AppRoutes.home,
    redirect: (context, state) {
      final uri = state.uri;
      final path = uri.path;

      // Normalize legacy / incoming deep link paths so `/home` stays underneath.
      if (uri.scheme == 'mousastore' && uri.host == 'product') {
        final id = int.tryParse(uri.pathSegments.firstOrNull ?? '');
        return id != null && id > 0 ? AppRoutes.productPath(id) : AppRoutes.home;
      }
      if (path == '/' || path.isEmpty) {
        return isFirstOpen ? AppRoutes.onboarding : AppRoutes.home;
      }
      if (path.startsWith('/product/')) {
        final id = int.tryParse(path.substring('/product/'.length));
        return id != null && id > 0 ? AppRoutes.productPath(id) : AppRoutes.home;
      }
      if (path.startsWith('/home/product/')) {
        final id = int.tryParse(path.substring('/home/product/'.length));
        if (id == null || id <= 0) return AppRoutes.home;
      }
      if (path.startsWith('/home/order-details/')) {
        final id = int.tryParse(path.substring('/home/order-details/'.length));
        if (id == null || id < 0) return AppRoutes.home;
      }
      return null;
    },
    onException: (context, state, router) {
      router.go(AppRoutes.home);
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _buildPage(
          state: state,
          child: resolvePage(
            AppRoutes.onboarding,
            context,
            state,
            () => const OnboardingView(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.auth,
        pageBuilder: (context, state) {
          final args = state.extra as AuthArgs? ?? const AuthArgs();
          return _buildPage(
            state: state,
            child: resolvePage(
              AppRoutes.auth,
              context,
              state,
              () => AuthPage(
                startWithLogin: args.startWithLogin,
                returnOnSuccess: args.returnOnSuccess,
              ),
            ),
          );
        },
        routes: [
          GoRoute(
            path: 'forgot-password',
            parentNavigatorKey: navigatorKey,
            pageBuilder: (context, state) => _buildPage(
              state: state,
              child: resolvePage(
                AppRoutes.forgotPassword,
                context,
                state,
                () => const ForgotPasswordPage(),
              ),
            ),
          ),
          GoRoute(
            path: 'otp',
            parentNavigatorKey: navigatorKey,
            pageBuilder: (context, state) {
              final args = state.extra as OtpArgs?;
              return _buildPage(
                state: state,
                child: resolvePage(
                  AppRoutes.otp,
                  context,
                  state,
                  () => OtpPage(
                    email: args?.email ?? '',
                    flowType: args?.flowType ?? OtpFlowType.signup,
                    returnOnSuccess: args?.returnOnSuccess ?? false,
                  ),
                ),
              );
            },
          ),
          GoRoute(
            path: 'reset-password',
            parentNavigatorKey: navigatorKey,
            pageBuilder: (context, state) {
              final args = state.extra as ResetPasswordArgs?;
              return _buildPage(
                state: state,
                child: resolvePage(
                  AppRoutes.resetPassword,
                  context,
                  state,
                  () => ResetPasswordPage(
                    email: args?.email ?? '',
                    resetToken: args?.resetToken ?? '',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          if (shellBuilder != null) {
            return shellBuilder(context, state, navigationShell);
          }
          return LayoutPage(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home + full-screen child routes that keep `/home` beneath them
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => resolveBranch(
                  AppRoutes.home,
                  context,
                  state,
                  () => BlocProvider.value(
                    value: getIt<HomeBloc>(),
                    child: const HomeView(key: PageStorageKey('home')),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'product/:id',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) {
                      final productId =
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
                      return _buildPage(
                        state: state,
                        child: resolvePage(
                          'product',
                          context,
                          state,
                          () => ProductDetailsPage(productId: productId),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'cart-page',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.cartPage,
                        context,
                        state,
                        () => BlocProvider.value(
                          value: getIt<CartBloc>(),
                          child: CartPage(
                            gnToHome: () => context.go(AppRoutes.home),
                          ),
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'checkout',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) {
                      final args = state.extra as CheckoutArgs?;
                      return _buildPage(
                        state: state,
                        child: resolvePage(
                          AppRoutes.checkout,
                          context,
                          state,
                          () => CashOnDelivery(
                            totalPrice: args?.totalPrice ?? '0.00',
                            items: args?.items ?? const [],
                          ),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'payment-webview',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) {
                      final url = state.extra as String? ?? '';
                      return _buildPage(
                        state: state,
                        child: resolvePage(
                          AppRoutes.paymentWebView,
                          context,
                          state,
                          () => PaymentWebViewPage(paymentUrl: url),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'order-confirmation',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) {
                      final args =
                          state.extra as OrderConfirmationArgs? ??
                          const OrderConfirmationArgs();
                      return _buildPage(
                        state: state,
                        child: resolvePage(
                          AppRoutes.orderConfirmation,
                          context,
                          state,
                          () => OrderConfirmationView(
                            referenceCode: args.referenceCode,
                            orderId: args.orderId,
                            orderNumber: args.orderNumber,
                            provider: args.provider,
                            message: args.message,
                          ),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'order-details/:id',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) {
                      final orderId = int.tryParse(
                        state.pathParameters['id'] ?? '',
                      );
                      final extra = state.extra;
                      final initialDetails = extra is OrderDetailsData
                          ? extra
                          : extra is OrderDetailsArgs
                          ? extra.initialOrderDetails
                          : null;
                      final resolvedId = extra is OrderDetailsArgs
                          ? (extra.orderId ?? orderId)
                          : orderId;
                      return _buildPage(
                        state: state,
                        child: resolvePage(
                          'orderDetails',
                          context,
                          state,
                          () => OrderDetailsView(
                            orderId: resolvedId,
                            initialOrderDetails: initialDetails,
                          ),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'categories',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.categories,
                        context,
                        state,
                        () => BlocProvider(
                          create: (_) => getIt<CategoryBloc>(),
                          child: const CategoriesView(),
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'brands',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.brands,
                        context,
                        state,
                        () => BlocProvider(
                          create: (_) => getIt<BrandBloc>(),
                          child: const BrandsView(),
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'category-items',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) {
                      final args =
                          state.extra as CategoryItemsArgs? ??
                          const CategoryItemsArgs(
                            fetchType: ItemFetchType.offers,
                          );
                      return _buildPage(
                        state: state,
                        child: resolvePage(
                          AppRoutes.categoryItems,
                          context,
                          state,
                          () => CategoryItemsView(
                            fetchType: args.fetchType,
                            categoryName: args.categoryName,
                            categoryId: args.categoryId,
                            brandName: args.brandName,
                            brandId: args.brandId,
                          ),
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'search',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.search,
                        context,
                        state,
                        () => BlocProvider(
                          create: (_) => getIt<SearchBloc>(),
                          child: const SearchView(),
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'notifications',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.notifications,
                        context,
                        state,
                        () => const NotificationView(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'settings',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.settings,
                        context,
                        state,
                        () => const SettingProfilePage(),
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'change-name',
                        parentNavigatorKey: navigatorKey,
                        pageBuilder: (context, state) {
                          final args = state.extra as ChangeNameArgs?;
                          return _buildPage(
                            state: state,
                            child: resolvePage(
                              AppRoutes.changeName,
                              context,
                              state,
                              () => ChangeName(
                                firstName: args?.firstName,
                                lastName: args?.lastName,
                              ),
                            ),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'change-phone',
                        parentNavigatorKey: navigatorKey,
                        pageBuilder: (context, state) => _buildPage(
                          state: state,
                          child: resolvePage(
                            AppRoutes.changePhone,
                            context,
                            state,
                            () => const ChangePhoneNumber(),
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'change-password',
                        parentNavigatorKey: navigatorKey,
                        pageBuilder: (context, state) => _buildPage(
                          state: state,
                          child: resolvePage(
                            AppRoutes.changePassword,
                            context,
                            state,
                            () => const ChangePasswordSetting(),
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'addresses',
                        parentNavigatorKey: navigatorKey,
                        pageBuilder: (context, state) => _buildPage(
                          state: state,
                          child: resolvePage(
                            AppRoutes.addresses,
                            context,
                            state,
                            () => const ChangeAddress(),
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'address-form',
                        parentNavigatorKey: navigatorKey,
                        pageBuilder: (context, state) {
                          final address = state.extra as Address?;
                          return _buildPage(
                            state: state,
                            child: resolvePage(
                              AppRoutes.addressForm,
                              context,
                              state,
                              () => AddNewAddress(address: address),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'contact-us',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.contactUs,
                        context,
                        state,
                        () => const ContactUsView(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'privacy-policy',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) => _buildPage(
                      state: state,
                      child: resolvePage(
                        AppRoutes.privacyPolicy,
                        context,
                        state,
                        () => const PrivacyPolicyView(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'policy/:slug',
                    parentNavigatorKey: navigatorKey,
                    pageBuilder: (context, state) {
                      final slug = state.pathParameters['slug'] ?? '';
                      final args = state.extra as PolicyArgs?;
                      return _buildPage(
                        state: state,
                        child: resolvePage(
                          'policy',
                          context,
                          state,
                          () => PolicyPageView(
                            slug: args?.slug ?? slug,
                            fallbackTitle: args?.fallbackTitle ?? '',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          // Branch 1: Favorites tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                builder: (context, state) => resolveBranch(
                  AppRoutes.favorites,
                  context,
                  state,
                  () => const FavoritesView(key: PageStorageKey('favorites')),
                ),
              ),
            ],
          ),
          // Branch 2: Orders tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) => resolveBranch(
                  AppRoutes.orders,
                  context,
                  state,
                  () => const OrderView(key: PageStorageKey('orders')),
                ),
              ),
            ],
          ),
          // Branch 3: Profile tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => resolveBranch(
                  AppRoutes.profile,
                  context,
                  state,
                  () => const ProfileView(
                    key: PageStorageKey('profile'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
