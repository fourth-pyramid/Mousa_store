import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/governorates_data.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/setting_profile/data/models/address_model.dart';

final List<String> egyptGovernorates = egyptGovernoratesList
    .map((e) => e.name)
    .toList();

class ChangeAddress extends StatefulWidget {
  const ChangeAddress({super.key});

  @override
  State<ChangeAddress> createState() => _ChangeAddressState();
}

class _ChangeAddressState extends State<ChangeAddress>
    with AutoRefreshOnReconnect<ChangeAddress> {
  @override
  void onReconnect() {
    if (mounted) {
      _refreshAddresses();
    }
  }

  late final ValueNotifier<Future<List<Address>>> _addressesNotifier;

  List<String> governorates = egyptGovernorates;
  bool isGovernoratesLoading = false;

  @override
  void initState() {
    super.initState();
    _addressesNotifier = ValueNotifier(fetchAddresses());
  }

  @override
  void dispose() {
    _addressesNotifier.dispose();
    super.dispose();
  }

  Future<List<Address>> fetchAddresses() async {
    try {
      final response = await DioHelper.getData(url: 'address');
      final data = response.data as Map<String, dynamic>;
      final innerData = data['data'] as Map<String, dynamic>;
      final listData = innerData['data'] as List<dynamic>;
      return listData
          .map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList();
    } on Exception {
      return [];
    }
  }

  Future<bool> createAddress({
    required String nameAddress,
    required String address,
    required String governorate,
  }) async {
    try {
      await DioHelper.postData(
        url: 'address/create',
        data: {
          'name_address': nameAddress,
          'address': address,
          'governorate': governorate,
        },
      );
      return true;
    } on Exception {
      return false;
    }
  }

  Future<bool> updateAddress({
    required int id,
    required String nameAddress,
    required String address,
    required String governorate,
  }) async {
    try {
      await DioHelper.putData(
        url: 'address/update',
        data: {
          'address_id': id.toString(),
          'name_address': nameAddress,
          'address': address,
          'governorate': governorate,
        },
      );
      return true;
    } on Exception {
      return false;
    }
  }

  Future<bool> deleteAddress(int id) async {
    try {
      await DioHelper.deleteData(url: 'address/delete/$id');
      return true;
    } on Exception {
      return false;
    }
  }

  void _refreshAddresses() {
    _addressesNotifier.value = fetchAddresses();
  }

  void _confirmDeleteAddress(Address address) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.delete_address_title_text),
          content: Text(
            '${context.l10n.delete_confirmation_message_text} "${address.nameAddress}"?',
          ),
          actions: [
            AppButton(
              text: context.l10n.cancel_text,
              variant: AppButtonVariant.ghost,
              isFullWidth: false,
              onPressed: () => Navigator.pop(context),
            ),
            AppButton(
              text: context.l10n.delete_text,
              isFullWidth: false,
              backgroundColor: context.colors.error,
              textColor: context.colors.onError,
              onPressed: () async {
                Navigator.pop(context);
                final success = await deleteAddress(address.id);
                if (success) _refreshAddresses();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton(
      onPressed: () async {
        final result = await context.push<bool>(AppRoutes.addressForm);
        if (result ?? false) {
          _refreshAddresses();
        }
      },
      child: const Icon(Icons.add),
    ),
    appBar: AppBar(title: Text(context.l10n.your_addresses_text)),
    body: ValueListenableBuilder<Future<List<Address>>>(
      valueListenable: _addressesNotifier,
      builder: (context, future, _) => FutureBuilder<List<Address>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return AppSkeletonizer(
              child: CustomScrollView(
                physics: const NeverScrollableScrollPhysics(),
                slivers: [
                  SliverList.builder(
                    itemCount: 4,
                    itemBuilder: (context, index) => Card(
                      color: context.colors.surface,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: ListTile(
                          leading: Icon(
                            Icons.location_on,
                            size: 30,
                            color: context.colors.primary,
                          ),
                          title: Text(
                            'Home Address',
                            style: context.typography.titleMedium,
                          ),
                          subtitle: Text(
                            'Cairo, Nasr City, Street Name',
                            style: context.typography.body,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return AppEmptyState(
              title: context.l10n.no_addresses_yet_text,
              icon: Icons.location_off_outlined,
            );
          }

          final addresses = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverList.builder(
                itemCount: addresses.length,
                itemBuilder: (context, index) {
                  final address = addresses[index];
                  return Dismissible(
                    key: Key(address.id.toString()),
                    direction: DismissDirection.endToStart,
                    background: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: ColoredBox(
                        color: context.colors.error,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 20,
                            ),
                            child: Icon(
                              Icons.delete,
                              color: context.colors.onError,
                            ),
                          ),
                        ),
                      ),
                    ),
                    confirmDismiss: (_) async {
                      _confirmDeleteAddress(address);
                      return false;
                    },
                    child: Card(
                      color: context.colors.surface,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: ListTile(
                          leading: Icon(
                            Icons.location_on,
                            size: 30,
                            color: context.colors.primary,
                          ),
                          title: Text(
                            address.nameAddress,
                            style: context.typography.titleMedium,
                          ),
                          subtitle: Text(
                            address.address,
                            style: context.typography.body,
                          ),
                          onTap: () async {
                            final result = await context.push<bool>(
                              AppRoutes.addressForm,
                              extra: address,
                            );
                            if (result ?? false) {
                              _refreshAddresses();
                            }
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    ),
  );
}
