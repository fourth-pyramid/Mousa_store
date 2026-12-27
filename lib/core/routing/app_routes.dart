import 'package:mousa_store/features/auth/presentation/bloc/otp_bloc.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/category_items/domain/entities/item_fetch_type.dart';
import 'package:mousa_store/features/orders/data/models/order_details_model.dart';

/// Central declarative route paths for GoRouter.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';

  // Auth routes
  static const String auth = '/auth';
  static const String forgotPassword = '/auth/forgot-password';
  static const String otp = '/auth/otp';
  static const String resetPassword = '/auth/reset-password';

  // Shell tabs
  static const String home = '/home';
  static const String favorites = '/favorites';
  static const String orders = '/orders';
  static const String profile = '/profile';

  // Nested under /home (with parentNavigatorKey: rootNavigatorKey)
  // so `context.go(...)` always preserves `/home` at the bottom of the stack.
  static const String cartPage = '/home/cart-page';
  static const String checkout = '/home/checkout';
  static const String paymentWebView = '/home/payment-webview';
  static const String orderConfirmation = '/home/order-confirmation';
  static const String categories = '/home/categories';
  static const String brands = '/home/brands';
  static const String categoryItems = '/home/category-items';
  static const String search = '/home/search';
  static const String notifications = '/home/notifications';
  static const String settings = '/home/settings';
  static const String changeName = '/home/settings/change-name';
  static const String changePhone = '/home/settings/change-phone';
  static const String changePassword = '/home/settings/change-password';
  static const String addresses = '/home/settings/addresses';
  static const String addressForm = '/home/settings/address-form';
  static const String contactUs = '/home/contact-us';
  static const String privacyPolicy = '/home/privacy-policy';

  static String productPath(int productId) => '/home/product/$productId';
  static String orderDetailsPath(int orderId) => '/home/order-details/$orderId';
  static String policyPath(String slug) => '/home/policy/$slug';
}

/// Typed navigation payloads passed via GoRouter `extra`.
class AuthArgs {
  const AuthArgs({
    this.startWithLogin = true,
    this.returnOnSuccess = false,
  });

  final bool startWithLogin;
  final bool returnOnSuccess;
}

class OtpArgs {
  const OtpArgs({
    required this.email,
    this.flowType = OtpFlowType.signup,
    this.returnOnSuccess = false,
  });

  final String email;
  final OtpFlowType flowType;
  final bool returnOnSuccess;
}

class ResetPasswordArgs {
  const ResetPasswordArgs({
    required this.email,
    required this.resetToken,
  });

  final String email;
  final String resetToken;
}

class CheckoutArgs {
  const CheckoutArgs({
    required this.totalPrice,
    this.items = const [],
  });

  final String totalPrice;
  final List<CartItem> items;
}

class OrderConfirmationArgs {
  const OrderConfirmationArgs({
    this.referenceCode = '',
    this.orderId,
    this.orderNumber,
    this.provider,
    this.message,
  });

  final String referenceCode;
  final int? orderId;
  final String? orderNumber;
  final String? provider;
  final String? message;
}

class OrderDetailsArgs {
  const OrderDetailsArgs({
    this.orderId,
    this.initialOrderDetails,
  });

  final int? orderId;
  final OrderDetailsData? initialOrderDetails;
}

class CategoryItemsArgs {
  const CategoryItemsArgs({
    required this.fetchType,
    this.categoryName,
    this.categoryId,
    this.brandName,
    this.brandId,
  });

  final ItemFetchType fetchType;
  final String? categoryName;
  final int? categoryId;
  final String? brandName;
  final int? brandId;
}

class ChangeNameArgs {
  const ChangeNameArgs({this.firstName, this.lastName});

  final String? firstName;
  final String? lastName;
}

class PolicyArgs {
  const PolicyArgs({
    required this.slug,
    required this.fallbackTitle,
  });

  final String slug;
  final String fallbackTitle;
}
