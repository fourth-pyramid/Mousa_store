// ignore_for_file: deprecated_member_use // Compatibility with custom form styling APIs

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/utils/governorates_data.dart';
import 'package:mousa_store/core/utils/navigation_helper.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/core/widgets/custom_loading_indicator.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/cart/presentation/bloc/checkout_bloc.dart';
import 'package:mousa_store/features/cart/presentation/pages/payment_view.dart';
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
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        getIt<CheckoutBloc>()..add(const CheckoutEvent.initialized()),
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
  final ValueNotifier<_CheckoutFormState> _formStateNotifier = ValueNotifier(
    _CheckoutFormState(isTemporaryAddress: CacheHelper.getToken() == null),
  );

  final TextEditingController _tempCityController = TextEditingController();
  final TextEditingController _tempStreetController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isDisposed = false;
  late Future<List<Address>> _addressesFuture;

  bool get _isLoggedIn => CacheHelper.getToken() != null;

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
    final user = getIt<AuthService>().user;
    if (user == null) return;

    _fullNameController.text = '${user.firstName} ${user.lastName}'.trim();
    _phoneController.text = user.phone;
    _emailController.text = user.email;
  }

  Future<List<Address>> _fetchAddresses() async {
    if (!_isLoggedIn) {
      return [];
    }
    try {
      final response = await DioHelper.getData(url: 'address');
      final data = response.data as Map<String, dynamic>;
      final innerData = data['data'] as Map<String, dynamic>;
      final listData = innerData['data'] as List;
      final addresses = listData
          .map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList();

      if (_isDisposed) return [];

      if (addresses.isNotEmpty && mounted) {
        _selectAddress(addresses.first);
      }
      return addresses;
    } on Object catch (_) {
      if (_isDisposed) return [];
      if (mounted) {
        CustomSnackBar.show(context, 'Failed to load addresses');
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
    final govId = currentGov != null ? getGovernorateIdByName(currentGov) : null;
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

  List<Map<String, dynamic>> get _guestItemsPayload => widget.items
      .map(
        (item) => {
          'property_id': item.propertyId ?? item.id,
          'quantity': item.quantity,
        },
      )
      .toList();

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
    final subtotal = double.tryParse(widget.totalPrice);
    context.read<CheckoutBloc>().add(
      CheckoutEvent.couponApplied(
        code: code,
        guestItems: _isLoggedIn ? null : _guestItemsPayload,
        subtotal: _isLoggedIn ? null : subtotal,
      ),
    );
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

    if (formState.isTemporaryAddress) {
      final governorate = formState.selectedGovernorate;
      final city = _tempCityController.text.trim();
      final street = _tempStreetController.text.trim();

      if (governorate == null) {
        CustomSnackBar.show(context, context.l10n.select_governorate_text);
        return;
      }

      address = '$governorate - $city - $street';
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
        items: _isLoggedIn ? null : _guestItemsPayload,
        email: email.isNotEmpty ? email : null,
        marketingOptIn: !_isLoggedIn ? formState.marketingOptIn : null,
      ),
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _tempCityController.dispose();
    _tempStreetController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _couponController.dispose();
    _formStateNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.checkout_text),
      backgroundColor: context.colors.background,
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AddressSection(
                isLoggedIn: _isLoggedIn,
                addressesFuture: _addressesFuture,
                formStateNotifier: _formStateNotifier,
                tempCityController: _tempCityController,
                tempStreetController: _tempStreetController,
                onSelectAddress: _selectAddress,
                onSelectTemporaryAddress: _selectTemporaryAddress,
                onGovernorateChanged: _onGovernorateChanged,
                validateAddress: _validateAddress,
              ),
              const SizedBox(height: 20),
              _ContactSection(
                isLoggedIn: _isLoggedIn,
                fullNameController: _fullNameController,
                phoneController: _phoneController,
                emailController: _emailController,
                formStateNotifier: _formStateNotifier,
                validateName: _validateName,
                validatePhone: _validatePhone,
              ),
              const SizedBox(height: 20),
              _CouponSection(
                controller: _couponController,
                onApply: _applyCoupon,
              ),
              const SizedBox(height: 20),
              const _PaymentMethodSection(),
              const SizedBox(height: 20),
              _PriceSection(totalPrice: widget.totalPrice),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: _SubmitButton(
      isLoggedIn: _isLoggedIn,
      onSubmit: _submitOrder,
    ),
  );
}

class _AddressSection extends StatelessWidget {
  const _AddressSection({
    required this.isLoggedIn,
    required this.addressesFuture,
    required this.formStateNotifier,
    required this.tempCityController,
    required this.tempStreetController,
    required this.onSelectAddress,
    required this.onSelectTemporaryAddress,
    required this.onGovernorateChanged,
    required this.validateAddress,
  });

  final bool isLoggedIn;
  final Future<List<Address>> addressesFuture;
  final ValueNotifier<_CheckoutFormState> formStateNotifier;
  final TextEditingController tempCityController;
  final TextEditingController tempStreetController;
  final ValueChanged<Address> onSelectAddress;
  final ValueChanged<bool> onSelectTemporaryAddress;
  final ValueChanged<String?> onGovernorateChanged;
  final String? Function(String?) validateAddress;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 20,
            color: context.colors.textPrimary,
          ),
          const SizedBox(width: 8),
          Text(
            context.l10n.address_text,
            style: context.typography.titleMedium,
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (!isLoggedIn)
        ValueListenableBuilder<_CheckoutFormState>(
          valueListenable: formStateNotifier,
          builder: (context, formState, _) => _TemporaryAddressForm(
            selectedGovernorate: formState.selectedGovernorate,
            onGovernorateChanged: onGovernorateChanged,
            cityController: tempCityController,
            streetController: tempStreetController,
            validator: validateAddress,
          ),
        )
      else
        FutureBuilder<List<Address>>(
          future: addressesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CustomLoadingIndicator());
            }

            final addresses = snapshot.data ?? [];

            return ValueListenableBuilder<_CheckoutFormState>(
              valueListenable: formStateNotifier,
              builder: (context, formState, _) => RadioGroup<Object?>(
                groupValue: formState.isTemporaryAddress
                    ? true
                    : formState.selectedAddress,
                onChanged: (value) {
                  if (value is Address) {
                    onSelectAddress(value);
                  } else if (value == true) {
                    onSelectTemporaryAddress(true);
                  }
                },
                child: Column(
                  children: [
                    ...addresses.map(
                      (address) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AddressRadioTile(
                          address: address,
                          isSelected:
                              !formState.isTemporaryAddress &&
                              formState.selectedAddress == address,
                          onTap: () => onSelectAddress(address),
                        ),
                      ),
                    ),
                    _TemporaryAddressRadioTile(
                      isSelected: formState.isTemporaryAddress,
                      onTap: () => onSelectTemporaryAddress(true),
                    ),
                    if (formState.isTemporaryAddress)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _TemporaryAddressForm(
                          selectedGovernorate: formState.selectedGovernorate,
                          onGovernorateChanged: onGovernorateChanged,
                          cityController: tempCityController,
                          streetController: tempStreetController,
                          validator: validateAddress,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
    ],
  );
}

class _ContactSection extends StatelessWidget {
  const _ContactSection({
    required this.isLoggedIn,
    required this.fullNameController,
    required this.phoneController,
    required this.emailController,
    required this.formStateNotifier,
    required this.validateName,
    required this.validatePhone,
  });

  final bool isLoggedIn;
  final TextEditingController fullNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final ValueNotifier<_CheckoutFormState> formStateNotifier;
  final String? Function(String?) validateName;
  final String? Function(String?) validatePhone;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.person_outline,
              size: 20,
              color: context.colors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              context.l10n.enter_full_name_text,
              style: context.typography.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomFormField(
          controller: fullNameController,
          hint: context.l10n.enter_full_name_text,
          prefixIcon: Icon(
            Icons.person_outline,
            size: 20,
            color: context.colors.textSecondary,
          ),
          validator: validateName,
        ),
        const SizedBox(height: 12),
        CustomFormField(
          controller: phoneController,
          hint: context.l10n.phone_number_text,
          prefixIcon: Icon(
            Icons.phone_outlined,
            size: 20,
            color: context.colors.textSecondary,
          ),
          validator: validatePhone,
          keyboardType: TextInputType.phone,
        ),
        if (!isLoggedIn) ...[
          const SizedBox(height: 12),
          CustomFormField(
            controller: emailController,
            hint: isAr ? 'البريد الإلكتروني (اختياري)' : 'Email (optional)',
            prefixIcon: Icon(
              Icons.email_outlined,
              size: 20,
              color: context.colors.textSecondary,
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 6),
          ValueListenableBuilder<_CheckoutFormState>(
            valueListenable: formStateNotifier,
            builder: (context, formState, _) => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: formState.marketingOptIn,
              onChanged: (val) {
                formStateNotifier.value = formState.copyWith(
                  marketingOptIn: val ?? false,
                );
              },
              title: Text(
                isAr
                    ? 'اشترك في العروض والتحديثات عبر البريد'
                    : 'Receive offers and updates via email',
                style: context.typography.bodySmall,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CouponSection extends StatelessWidget {
  const _CouponSection({required this.controller, required this.onApply});

  final TextEditingController controller;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (prev, curr) =>
          prev.couponStatus != curr.couponStatus ||
          prev.appliedCoupon != curr.appliedCoupon ||
          prev.couponErrorMessage != curr.couponErrorMessage,
      builder: (context, state) {
        final isLoading = state.couponStatus == RequestStatus.loading;
        final applied = state.appliedCoupon;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  size: 20,
                  color: context.colors.textPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  isAr ? 'كود الخصم' : 'Promo Code',
                  style: context.typography.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomFormField(
                    controller: controller,
                    hint: isAr ? 'أدخل كود الخصم' : 'Enter coupon code',
                    prefixIcon: Icon(
                      Icons.confirmation_number_outlined,
                      size: 20,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : (applied != null
                              ? () {
                                  controller.clear();
                                  context.read<CheckoutBloc>().add(
                                    const CheckoutEvent.couponRemoved(),
                                  );
                                }
                              : onApply),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: applied != null
                          ? context.colors.error
                          : context.colors.primary,
                      foregroundColor: context.colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: context.radius.smBorder,
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            applied != null
                                ? (isAr ? 'إزالة' : 'Remove')
                                : (isAr ? 'تطبيق' : 'Apply'),
                          ),
                  ),
                ),
              ],
            ),
            if (state.couponErrorMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                state.couponErrorMessage!,
                style: context.typography.bodySmall.copyWith(
                  color: context.colors.error,
                ),
              ),
            ],
            if (applied != null) ...[
              const SizedBox(height: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.success.withValues(alpha: 0.1),
                  borderRadius: context.radius.smBorder,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: context.colors.success,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isAr
                              ? 'تم تطبيق الكود ${applied.code} (خصم ${applied.discountAmount.toStringAsFixed(2)} ${context.l10n.egp_text})'
                              : 'Applied ${applied.code} (-${applied.discountAmount.toStringAsFixed(2)} ${context.l10n.egp_text})',
                          style: context.typography.bodySmall.copyWith(
                            color: context.colors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PaymentMethodSection extends StatelessWidget {
  const _PaymentMethodSection();

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final isAr = lang == 'ar';
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (prev, curr) =>
          prev.paymentMethodsStatus != curr.paymentMethodsStatus ||
          prev.paymentMethods != curr.paymentMethods ||
          prev.selectedPaymentMethod != curr.selectedPaymentMethod,
      builder: (context, state) {
        final methods = state.paymentMethods;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.payment_outlined,
                  size: 20,
                  color: context.colors.textPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  isAr ? 'طريقة الدفع' : 'Payment Method',
                  style: context.typography.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (state.paymentMethodsStatus == RequestStatus.loading &&
                methods.isEmpty)
              const Center(child: CustomLoadingIndicator())
            else if (methods.isEmpty)
              Text(
                context.l10n.cash_on_delivery_text,
                style: context.typography.body,
              )
            else
              ...methods.map((method) {
                final isSelected = state.selectedPaymentMethod == method.code;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => context.read<CheckoutBloc>().add(
                      CheckoutEvent.paymentMethodSelected(method.code),
                    ),
                    borderRadius: context.radius.mdBorder,
                    child: AnimatedContainer(
                      duration: context.durations.fast,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.colors.surfaceStrong
                            : context.colors.surface,
                        borderRadius: context.radius.mdBorder,
                        border: Border.all(
                          color: isSelected
                              ? context.colors.primary
                              : context.colors.border,
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Radio<String>(
                            value: method.code,
                            groupValue: state.selectedPaymentMethod,
                            onChanged: (val) {
                              if (val != null) {
                                context.read<CheckoutBloc>().add(
                                  CheckoutEvent.paymentMethodSelected(val),
                                );
                              }
                            },
                            activeColor: context.colors.primary,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              method.localizedName(lang),
                              style: context.typography.body.copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _PriceSection extends StatelessWidget {
  const _PriceSection({required this.totalPrice});

  final String totalPrice;

  String _formatAmount(double value) =>
      value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 20,
              color: context.colors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              context.l10n.prices_text,
              style: context.typography.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: context.radius.mdBorder,
            border: Border.all(color: context.colors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<CheckoutBloc, CheckoutState>(
              builder: (context, state) {
                final subtotal = double.tryParse(totalPrice) ?? 0.0;
                final shipping = state.selectedShipping?.shipping ?? 0.0;
                final tax = state.taxAmount;
                final discount = state.appliedCoupon?.discountAmount ?? 0.0;
                final baseAfterDiscount =
                    state.appliedCoupon?.finalTotal ??
                    (subtotal - discount).clamp(0.0, double.infinity);
                final finalTotal = baseAfterDiscount + shipping + tax;
                final estimatedDays = state.selectedShipping?.estimatedDays;

                return Column(
                  children: [
                    _PriceRow(
                      label: context.l10n.price_before_shipping_text,
                      value: '${_formatAmount(subtotal)} ${context.l10n.egp_text}',
                    ),
                    const SizedBox(height: 10),
                    _PriceRow(
                      label: context.l10n.shipping_fee_text,
                      isLoading:
                          state.shippingFeeStatus == RequestStatus.loading,
                      value: '${_formatAmount(shipping)} ${context.l10n.egp_text}',
                    ),
                    if (estimatedDays != null && estimatedDays.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _PriceRow(
                        label: isAr ? 'مدة التوصيل المتوقعة' : 'Estimated Delivery',
                        value: isAr ? '$estimatedDays أيام' : '$estimatedDays days',
                      ),
                    ],
                    if (tax > 0) ...[
                      const SizedBox(height: 8),
                      _PriceRow(
                        label: state.taxRate > 0
                            ? (isAr
                                  ? 'الضريبة (${_formatAmount(state.taxRate)}%)'
                                  : 'Tax (${_formatAmount(state.taxRate)}%)')
                            : (isAr ? 'الضريبة' : 'Tax'),
                        value: '${_formatAmount(tax)} ${context.l10n.egp_text}',
                      ),
                    ],
                    if (discount > 0) ...[
                      const SizedBox(height: 8),
                      _PriceRow(
                        label: isAr ? 'الخصم' : 'Discount',
                        value:
                            '-${_formatAmount(discount)} ${context.l10n.egp_text}',
                        valueColor: context.colors.success,
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: context.colors.border),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.total_price_text,
                          style: context.typography.titleMedium,
                        ),
                        Text(
                          '${_formatAmount(finalTotal)} ${context.l10n.egp_text}',
                          style: context.typography.titleMedium.copyWith(
                            color: context.colors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.isLoading = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isLoading;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: context.typography.body),
      if (isLoading)
        const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      else
        Text(
          value,
          style: context.typography.body.copyWith(color: valueColor),
        ),
    ],
  );
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.isLoggedIn, required this.onSubmit});

  final bool isLoggedIn;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CheckoutBloc, CheckoutState>(
        listenWhen: (prev, curr) => prev.checkoutStatus != curr.checkoutStatus,
        listener: (context, state) {
          if (state.checkoutStatus == RequestStatus.success) {
            if (isLoggedIn) {
              unawaited(getIt<CartBloc>().getCart());
            } else {
              unawaited(getIt<CartBloc>().clearGuestCart());
            }
            final payRes = state.payOrderResult;
            final paymentUrl = payRes?.paymentUrl;
            if (paymentUrl != null && paymentUrl.isNotEmpty) {
              unawaited(
                navigateWithTransition<void>(
                  context,
                  PaymentWebViewPage(paymentUrl: paymentUrl),
                  replace: true,
                ),
              );
            } else if (payRes?.referenceCode != null &&
                payRes!.referenceCode!.isNotEmpty) {
              unawaited(
                navigateWithTransition<void>(
                  context,
                  PaymentReferenceView(
                    referenceCode: payRes.referenceCode!,
                    orderNumber: state.checkoutResult?.orderNumber,
                    provider: payRes.provider,
                    message: state.message,
                  ),
                  replace: true,
                ),
              );
            } else {
              CustomSnackBar.show(context, state.message ?? '');
              Navigator.pop(context);
            }
          } else if (state.checkoutStatus == RequestStatus.failure) {
            CustomSnackBar.show(
              context,
              state.errorMessage ?? context.l10n.error_occurred_text,
            );
          }
        },
        builder: (context, state) {
          final isLoading = state.checkoutStatus == RequestStatus.loading;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                bottom: 12,
                top: 6,
              ),
              child: CustomButton(
                text: isLoading
                    ? const CustomLoadingIndicator()
                    : Text(context.l10n.confirm_order_button_text),
                onPressed: isLoading ? null : onSubmit,
              ),
            ),
          );
        },
      );
}

class _CheckoutFormState {
  const _CheckoutFormState({
    this.selectedAddress,
    this.isTemporaryAddress = false,
    this.selectedGovernorate,
    this.marketingOptIn = false,
  });

  final Address? selectedAddress;
  final bool isTemporaryAddress;
  final String? selectedGovernorate;
  final bool marketingOptIn;

  _CheckoutFormState copyWith({
    Address? selectedAddress,
    bool? isTemporaryAddress,
    String? selectedGovernorate,
    bool? marketingOptIn,
    bool clearSelectedAddress = false,
    bool clearGovernorate = false,
  }) => _CheckoutFormState(
    selectedAddress: clearSelectedAddress
        ? null
        : (selectedAddress ?? this.selectedAddress),
    isTemporaryAddress: isTemporaryAddress ?? this.isTemporaryAddress,
    selectedGovernorate: clearGovernorate
        ? null
        : (selectedGovernorate ?? this.selectedGovernorate),
    marketingOptIn: marketingOptIn ?? this.marketingOptIn,
  );
}

class _AddressRadioTile extends StatelessWidget {
  const _AddressRadioTile({
    required this.address,
    required this.isSelected,
    required this.onTap,
  });
  final Address address;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: context.radius.mdBorder,
    child: AnimatedContainer(
      duration: context.durations.fast,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected
            ? context.colors.surfaceStrong
            : context.colors.surface,
        borderRadius: context.radius.mdBorder,
        border: Border.all(
          color: isSelected ? context.colors.primary : context.colors.border,
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Radio<Address>(
            value: address,
            groupValue: isSelected ? address : null,
            onChanged: (_) => onTap(),
            activeColor: context.colors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.home_outlined,
                      size: 16,
                      color: context.colors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      address.nameAddress,
                      style: context.typography.body.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(address.address, style: context.typography.bodySmall),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TemporaryAddressRadioTile extends StatelessWidget {
  const _TemporaryAddressRadioTile({
    required this.isSelected,
    required this.onTap,
  });
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: context.radius.mdBorder,
    child: AnimatedContainer(
      duration: context.durations.fast,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected
            ? context.colors.surfaceStrong
            : context.colors.surface,
        borderRadius: context.radius.mdBorder,
        border: Border.all(
          color: isSelected ? context.colors.primary : context.colors.border,
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Radio<bool>(
            value: true,
            groupValue: isSelected ? true : null,
            onChanged: (_) => onTap(),
            activeColor: context.colors.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.edit_location_alt_outlined,
                  size: 16,
                  color: context.colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  context.l10n.temporary_address_text,
                  style: context.typography.body.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TemporaryAddressForm extends StatelessWidget {
  const _TemporaryAddressForm({
    required this.selectedGovernorate,
    required this.onGovernorateChanged,
    required this.cityController,
    required this.streetController,
    required this.validator,
  });
  final String? selectedGovernorate;
  final ValueChanged<String?> onGovernorateChanged;
  final TextEditingController cityController;
  final TextEditingController streetController;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: context.radius.mdBorder,
      border: Border.all(color: context.colors.border),
    ),
    child: Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: selectedGovernorate,
          hint: Text(
            context.l10n.select_governorate_text,
            style: context.typography.bodySmall,
          ),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: context.colors.surface,
            border: OutlineInputBorder(
              borderRadius: context.radius.smBorder,
              borderSide: BorderSide(color: context.colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: context.radius.smBorder,
              borderSide: BorderSide(color: context.colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: context.radius.smBorder,
              borderSide: BorderSide(color: context.colors.primary, width: 1.5),
            ),
          ),
          dropdownColor: context.colors.surface,
          style: context.typography.body,
          items: egyptGovernoratesList
              .map(
                (gov) => DropdownMenuItem<String>(
                  value: gov.name,
                  child: Text(gov.name),
                ),
              )
              .toList(),
          onChanged: onGovernorateChanged,
          validator: (value) => value == null || value.isEmpty
              ? context.l10n.required_text
              : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomFormField(
                controller: cityController,
                label: context.l10n.city_text,
                hint: context.l10n.city_text,
                prefixIcon: Icon(
                  Icons.location_city_outlined,
                  size: 18,
                  color: context.colors.textSecondary,
                ),
                validator: validator,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CustomFormField(
                controller: streetController,
                hint: context.l10n.enter_address_text,
                label: context.l10n.address_text,
                prefixIcon: Icon(
                  Icons.home_outlined,
                  size: 18,
                  color: context.colors.textSecondary,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.required_field_text;
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
