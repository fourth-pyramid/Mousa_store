import 'package:mousa_store/features/setting_profile/data/models/address_model.dart';

class CheckoutFormState {
  const CheckoutFormState({
    this.selectedAddress,
    this.isTemporaryAddress = false,
    this.selectedGovernorate,
    this.marketingOptIn = false,
    this.saveAddress = false,
  });

  final Address? selectedAddress;
  final bool isTemporaryAddress;
  final String? selectedGovernorate;
  final bool marketingOptIn;
  final bool saveAddress;

  CheckoutFormState copyWith({
    Address? selectedAddress,
    bool? isTemporaryAddress,
    String? selectedGovernorate,
    bool? marketingOptIn,
    bool? saveAddress,
    bool clearSelectedAddress = false,
    bool clearGovernorate = false,
  }) => CheckoutFormState(
    selectedAddress: clearSelectedAddress
        ? null
        : (selectedAddress ?? this.selectedAddress),
    isTemporaryAddress: isTemporaryAddress ?? this.isTemporaryAddress,
    selectedGovernorate: clearGovernorate
        ? null
        : (selectedGovernorate ?? this.selectedGovernorate),
    marketingOptIn: marketingOptIn ?? this.marketingOptIn,
    saveAddress: saveAddress ?? this.saveAddress,
  );
}
