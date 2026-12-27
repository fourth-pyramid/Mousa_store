// ignore_for_file: deprecated_member_use // Compatibility with custom form styling APIs

import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/governorates_data.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/features/cart/presentation/widgets/checkout/checkout_form_state.dart';
import 'package:mousa_store/features/setting_profile/data/models/address_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CheckoutAddressSection extends StatelessWidget {
  const CheckoutAddressSection({
    required this.isLoggedIn,
    required this.addressesFuture,
    required this.formStateNotifier,
    required this.addressNameController,
    required this.tempCityController,
    required this.tempStreetController,
    required this.tempLandmarkController,
    required this.onSelectAddress,
    required this.onSelectTemporaryAddress,
    required this.onGovernorateChanged,
    required this.validateAddress,
    super.key,
  });

  final bool isLoggedIn;
  final Future<List<Address>> addressesFuture;
  final ValueNotifier<CheckoutFormState> formStateNotifier;
  final TextEditingController addressNameController;
  final TextEditingController tempCityController;
  final TextEditingController tempStreetController;
  final TextEditingController tempLandmarkController;
  final ValueChanged<Address> onSelectAddress;
  final ValueChanged<bool> onSelectTemporaryAddress;
  final ValueChanged<String?> onGovernorateChanged;
  final String? Function(String?) validateAddress;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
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
          ValueListenableBuilder<CheckoutFormState>(
            valueListenable: formStateNotifier,
            builder: (context, formState, _) => _TemporaryAddressForm(
              selectedGovernorate: formState.selectedGovernorate,
              onGovernorateChanged: onGovernorateChanged,
              cityController: tempCityController,
              streetController: tempStreetController,
              landmarkController: tempLandmarkController,
              validator: validateAddress,
            ),
          )
        else
          FutureBuilder<List<Address>>(
            future: addressesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return AppSkeletonizer(
                  child: Column(
                    children: List<Widget>.generate(
                      2,
                      (_) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: context.radius.mdBorder,
                            border: Border.all(color: context.colors.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                const Bone.circle(size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Address Label',
                                        style: context.typography.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Governorate, City, Street Name',
                                        style: context.typography.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              final addresses = snapshot.data ?? [];

              return ValueListenableBuilder<CheckoutFormState>(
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
                          child: Column(
                            children: [
                              _TemporaryAddressForm(
                                selectedGovernorate:
                                    formState.selectedGovernorate,
                                onGovernorateChanged: onGovernorateChanged,
                                cityController: tempCityController,
                                streetController: tempStreetController,
                                landmarkController: tempLandmarkController,
                                validator: validateAddress,
                              ),
                              const SizedBox(height: 8),
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: formState.saveAddress,
                                onChanged: (val) {
                                  formStateNotifier.value = formState.copyWith(
                                    saveAddress: val ?? false,
                                  );
                                },
                                title: Text(
                                  isAr
                                      ? 'احفظ هذا العنوان لحسابي'
                                      : 'Save this address to my account',
                                  style: context.typography.bodySmall,
                                ),
                              ),
                              if (formState.saveAddress) ...[
                                const SizedBox(height: 6),
                                CustomFormField(
                                  controller: addressNameController,
                                  label: isAr
                                      ? 'اسم العنوان (مثال: المنزل)'
                                      : 'Address Name (e.g. Home)',
                                  hint: isAr ? 'اسم العنوان' : 'Address Name',
                                  prefixIcon: Icon(
                                    Icons.bookmark_border_rounded,
                                    size: 18,
                                    color: context.colors.textSecondary,
                                  ),
                                  validator: (val) {
                                    if (!formState.saveAddress) return null;
                                    if (val == null || val.trim().isEmpty) {
                                      return context.l10n.required_field_text;
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ],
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
    required this.landmarkController,
    required this.validator,
  });

  static final List<DropdownMenuItem<String>> _governorateItems =
      egyptGovernoratesList
          .map(
            (gov) => DropdownMenuItem<String>(
              value: gov.name,
              child: Text(gov.name),
            ),
          )
          .toList(growable: false);

  final String? selectedGovernorate;
  final ValueChanged<String?> onGovernorateChanged;
  final TextEditingController cityController;
  final TextEditingController streetController;
  final TextEditingController landmarkController;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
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
                borderSide: BorderSide(
                  color: context.colors.primary,
                  width: 1.5,
                ),
              ),
            ),
            dropdownColor: context.colors.surface,
            style: context.typography.body,
            items: _governorateItems,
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
          const SizedBox(height: 12),
          CustomFormField(
            controller: landmarkController,
            label: isAr ? 'علامة مميزة (اختياري)' : 'Landmark (optional)',
            hint: isAr
                ? 'مثال: بجوار مسجد أو صيدلية'
                : 'e.g. Next to a mosque or pharmacy',
            prefixIcon: Icon(
              Icons.place_outlined,
              size: 18,
              color: context.colors.textSecondary,
            ),
            validator: (_) => null,
          ),
        ],
      ),
    );
  }
}
