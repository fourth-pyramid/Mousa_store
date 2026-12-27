import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/utils/governorates_data.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_address_section.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_contact_section.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_coupon_section.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_form_state.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_payment_method_section.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_policies_footer.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_price_section.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_submit_button.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/guest_login_banner.dart';
import 'package:mousa_store/features/setting_profile/data/models/address_model.dart';

class CashOnDelivery extends StatelessWidget {
  const CashOnDelivery({
    required this.totalPrice,
    this.items = const [],
    super.key,
  });

  final String totalPrice;
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (context) =>
            getIt<CheckoutBloc>()..add(const CheckoutEvent.initialized()),
      ),
      if (getIt.isRegistered<CartBloc>())
        BlocProvider.value(value: getIt<CartBloc>()),
    ],
    child: _CashOnDeliveryContent(totalPrice: totalPrice, items: items),
  );
}

class _CashOnDeliveryContent extends StatefulWidget {
  const _CashOnDeliveryContent({required this.totalPrice, required this.items});

  final String totalPrice;
  final List<CartItem> items;

  @override
  State<_CashOnDeliveryContent> createState() => _CashOnDeliveryContentState();
}

class _CashOnDeliveryContentState extends State<_CashOnDeliveryContent>
    with AutoRefreshOnReconnect<_CashOnDeliveryContent> {
  final ValueNotifier<CheckoutFormState> _formStateNotifier = ValueNotifier(
    CheckoutFormState(isTemporaryAddress: CacheHelper.getToken() == null),
  );

  final TextEditingController _addressNameController = TextEditingController();
  final TextEditingController _tempCityController = TextEditingController();
  final TextEditingController _tempStreetController = TextEditingController();
  final TextEditingController _tempLandmarkController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isDisposed = false;
  late Future<List<Address>> _addressesFuture;

  bool get _isLoggedIn =>
      getIt.isRegistered<AuthService>() && getIt<AuthService>().isLoggedIn;

  @override
  void initState() {
    super.initState();
    _initializeUserData();
    _addressesFuture = _fetchAddresses();
  }

  @override
  void onReconnect() {
    if (!mounted) return;
    setState(() {
      _addressesFuture = _fetchAddresses();
    });
    context.read<CheckoutBloc>().add(const CheckoutEvent.initialized());
  }

  void _initializeUserData() {
    final user = getIt.isRegistered<AuthService>()
        ? getIt<AuthService>().user
        : null;
    if (user == null) return;

    _fullNameController.text = '${user.firstName} ${user.lastName}'.trim();
    _phoneController.text = user.phone;
    _emailController.text = user.email;
  }

  Future<void> _openLoginForCheckout() async {
    final loggedIn = await context.push<bool>(
      AppRoutes.auth,
      extra: const AuthArgs(returnOnSuccess: true),
    );
    if ((loggedIn ?? false) && mounted) {
      await context.read<CartBloc>().getCart();
      _initializeUserData();
      _formStateNotifier.value = _formStateNotifier.value.copyWith(
        isTemporaryAddress: false,
      );
      setState(() {
        _addressesFuture = _fetchAddresses();
      });
      if (mounted) {
        context.read<CheckoutBloc>().add(const CheckoutEvent.initialized());
      }
    }
  }

  Future<List<Address>> _fetchAddresses() async {
    if (!_isLoggedIn) {
      return [];
    }
    try {
      final response = await DioHelper.getData(url: 'address');
      final data = response.data as Map<String, dynamic>;
      final innerData = data['data'] as Map<String, dynamic>?;
      final listData = (innerData?['data'] as List?) ?? const [];
      final addresses = listData
          .whereType<Map<String, dynamic>>()
          .map(Address.fromJson)
          .toList();

      if (_isDisposed) return [];

      if (addresses.isNotEmpty && mounted) {
        _selectAddress(addresses.first);
      } else if (mounted) {
        _formStateNotifier.value = _formStateNotifier.value.copyWith(
          isTemporaryAddress: true,
        );
      }
      return addresses;
    } on Object catch (_) {
      if (_isDisposed) return [];
      if (mounted) {
        CustomSnackBar.show(
          context,
          context.l10n.failed_to_load_addresses_text,
        );
      }
      return [];
    }
  }

  int? _extractGovernorateId(Address address) {
    var govName = address.governorate;
    if (govName == null && address.address.contains(' - ')) {
      final parts = address.address.split(' - ');
      if (getGovernorateIdByName(parts[0]) != null) {
        govName = parts[0];
      }
    }
    return govName != null ? getGovernorateIdByName(govName) : null;
  }

  void _selectAddress(Address address) {
    final govId = _extractGovernorateId(address);
    _formStateNotifier.value = _formStateNotifier.value.copyWith(
      selectedAddress: address,
      isTemporaryAddress: false,
      clearGovernorate: true,
    );
    context.read<CheckoutBloc>().add(
      CheckoutEvent.governorateSelected(governorateId: govId),
    );
  }

  void _selectTemporaryAddress(bool isTemporary) {
    if (!isTemporary) return;
    _formStateNotifier.value = _formStateNotifier.value.copyWith(
      isTemporaryAddress: true,
      clearSelectedAddress: true,
    );
    final currentGov = _formStateNotifier.value.selectedGovernorate;
    final govId = currentGov != null
        ? getGovernorateIdByName(currentGov)
        : null;
    context.read<CheckoutBloc>().add(
      CheckoutEvent.governorateSelected(governorateId: govId),
    );
  }

  void _onGovernorateChanged(String? governorate) {
    if (governorate == null) return;
    _formStateNotifier.value = _formStateNotifier.value.copyWith(
      selectedGovernorate: governorate,
    );
    final govId = getGovernorateIdByName(governorate);
    context.read<CheckoutBloc>().add(
      CheckoutEvent.governorateSelected(governorateId: govId),
    );
  }

  String _composeTemporaryAddress(String governorate) {
    final city = _tempCityController.text.trim();
    final street = _tempStreetController.text.trim();
    final landmark = _tempLandmarkController.text.trim();
    final parts = <String>[
      governorate,
      city,
      street,
      if (landmark.isNotEmpty) landmark,
    ];
    return parts.join(' - ');
  }

  Future<void> _saveAddressSilently() async {
    if (!_isLoggedIn) return;
    final formState = _formStateNotifier.value;
    if (!formState.isTemporaryAddress || !formState.saveAddress) return;
    final governorate = formState.selectedGovernorate;
    if (governorate == null || governorate.isEmpty) return;
    final name = _addressNameController.text.trim();
    if (name.isEmpty) return;
    final city = _tempCityController.text.trim();
    final fullAddress = _composeTemporaryAddress(governorate);

    try {
      await DioHelper.postData(
        url: 'address/create',
        data: {
          'name_address': name,
          'city': city,
          'address': fullAddress,
          'governorate': governorate,
        },
      );
    } on Object catch (_) {
      // Never block order confirmation if silent address save fails
    }
  }

  String? _validateName(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return context.l10n.enter_full_name_validation_text;
    }
    if (trimmed.length < 3) {
      return context.l10n.name_too_short_text;
    }
    return null;
  }

  String? _validatePhone(String? phone) {
    final cleaned = phone?.trim().replaceAll(' ', '') ?? '';
    if (cleaned.isEmpty) {
      return context.l10n.enter_phone_validation_text;
    }
    final localRegex = RegExp(r'^01[0125]\d{8}$');
    final intlRegex = RegExp(r'^\+201[0125]\d{8}$');
    if (!localRegex.hasMatch(cleaned) && !intlRegex.hasMatch(cleaned)) {
      return context.l10n.invalid_phone_text;
    }
    return null;
  }

  String? _validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return context.l10n.select_or_enter_address_text;
    }
    return null;
  }

  void _applyCoupon() {
    final code = _couponController.text.trim();
    if (code.isEmpty) return;
    context.read<CheckoutBloc>().add(CheckoutEvent.couponApplied(code: code));
  }

  void _submitOrder() {
    if (!_formKey.currentState!.validate()) return;

    final formState = _formStateNotifier.value;
    final phoneError = _validatePhone(_phoneController.text);
    if (phoneError != null) {
      CustomSnackBar.show(context, phoneError);
      return;
    }

    var address = '';
    int? govId;

    if (!_isLoggedIn || formState.isTemporaryAddress) {
      final governorate = formState.selectedGovernorate;
      if (governorate == null) {
        CustomSnackBar.show(context, context.l10n.select_governorate_text);
        return;
      }
      address = _composeTemporaryAddress(governorate);
      govId = getGovernorateIdByName(governorate);
    } else if (formState.selectedAddress != null) {
      final selectedAddress = formState.selectedAddress!;
      address = selectedAddress.address;
      govId = _extractGovernorateId(selectedAddress);
    } else {
      CustomSnackBar.show(context, context.l10n.select_or_enter_address_text);
      return;
    }

    var rawPhone = _phoneController.text.trim().replaceAll(' ', '');
    if (rawPhone.startsWith('0')) {
      rawPhone = '+2$rawPhone';
    }

    final checkoutState = context.read<CheckoutBloc>().state;
    final paymentMethod = checkoutState.selectedPaymentMethod ?? 'cash';
    final email = _emailController.text.trim();

    context.read<CheckoutBloc>().add(
      CheckoutEvent.submitted(
        userAddress: address,
        userName: _fullNameController.text.trim(),
        userPhone: rawPhone,
        paymentMethod: paymentMethod,
        governorateId: govId,
        couponCode: checkoutState.appliedCoupon?.code,
        email: email.isNotEmpty ? email : null,
        marketingOptIn: formState.marketingOptIn,
      ),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _addressNameController.dispose();
    _tempCityController.dispose();
    _tempStreetController.dispose();
    _tempLandmarkController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _couponController.dispose();
    _formStateNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = _isLoggedIn;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.checkout_text),
        backgroundColor: context.colors.background,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isLoggedIn) ...[
                        GuestLoginBanner(onLoginTap: _openLoginForCheckout),
                        const SizedBox(height: 16),
                      ],
                      CheckoutAddressSection(
                        isLoggedIn: isLoggedIn,
                        addressesFuture: _addressesFuture,
                        formStateNotifier: _formStateNotifier,
                        addressNameController: _addressNameController,
                        tempCityController: _tempCityController,
                        tempStreetController: _tempStreetController,
                        tempLandmarkController: _tempLandmarkController,
                        onSelectAddress: _selectAddress,
                        onSelectTemporaryAddress: _selectTemporaryAddress,
                        onGovernorateChanged: _onGovernorateChanged,
                        validateAddress: _validateAddress,
                      ),
                      const SizedBox(height: 20),
                      CheckoutContactSection(
                        fullNameController: _fullNameController,
                        phoneController: _phoneController,
                        emailController: _emailController,
                        formStateNotifier: _formStateNotifier,
                        validateName: _validateName,
                        validatePhone: _validatePhone,
                      ),
                      const SizedBox(height: 20),
                      CheckoutCouponSection(
                        controller: _couponController,
                        onApply: _applyCoupon,
                      ),
                      const SizedBox(height: 20),
                      const CheckoutPaymentMethodSection(),
                      const SizedBox(height: 20),
                      CheckoutPriceSection(
                        fallbackTotalPrice: widget.totalPrice,
                        fallbackItems: widget.items,
                      ),
                      const SizedBox(height: 20),
                      const CheckoutPoliciesFooter(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CheckoutSubmitButton(
        onOrderSucceeded: _saveAddressSilently,
        onSubmit: _submitOrder,
      ),
    );
  }
}
