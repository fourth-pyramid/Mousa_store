import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/profile_bloc.dart';

class SettingProfilePage extends StatelessWidget {
  const SettingProfilePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        getIt<ProfileBloc>()..add(const ProfileEvent.fetchRequested()),
    child: const _SettingProfilePageBody(),
  );
}

class _SettingProfilePageBody extends StatefulWidget {
  const _SettingProfilePageBody();

  @override
  State<_SettingProfilePageBody> createState() =>
      _SettingProfilePageBodyState();
}

class _SettingProfilePageBodyState extends State<_SettingProfilePageBody>
    with AutoRefreshOnReconnect<_SettingProfilePageBody> {
  @override
  void onReconnect() {
    if (mounted) {
      context.read<ProfileBloc>().add(const ProfileEvent.fetchRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.edit_profile_text)),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdated) {
            CustomSnackBar.show(
              context,
              state.message,
              type: CustomSnackBarType.success,
            );
          } else if (state is ProfileError) {
            CustomSnackBar.show(
              context,
              state.message,
              type: CustomSnackBarType.error,
            );
          }
        },
        builder: (context, state) => AppSkeletonizer(
          enabled: state is ProfileLoading,
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.all(context.spacing.md),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: ProfileMenuSection(
                          title: l10n.account_text,
                          items: [
                            ProfileMenuItem(
                              itemKey: const Key('setting_change_name'),
                              title: l10n.chang_text,
                              subtitle: l10n.change_name_text,
                              icon: Icons.person_outline_rounded,
                              onTap: () {
                                if (state is ProfileLoaded) {
                                  unawaited(
                                    context.push(
                                      AppRoutes.changeName,
                                      extra: ChangeNameArgs(
                                        firstName: state.user.firstName,
                                        lastName: state.user.lastName,
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                            ProfileMenuItem(
                              itemKey: const Key('setting_change_phone'),
                              title: l10n.change_phone_number_text,
                              subtitle: l10n.change_phone_persnol_text,
                              icon: Icons.phone_outlined,
                              onTap: () {
                                unawaited(context.push(AppRoutes.changePhone));
                              },
                            ),
                            ProfileMenuItem(
                              itemKey: const Key('setting_change_password'),
                              title: l10n.change_password_text,
                              subtitle: l10n.change_your_password_text,
                              icon: Icons.lock_outline_rounded,
                              onTap: () {
                                unawaited(
                                  context.push(AppRoutes.changePassword),
                                );
                              },
                            ),
                            ProfileMenuItem(
                              itemKey: const Key('setting_addresses'),
                              title: l10n.addresses_text,
                              subtitle: l10n.edit_address_text,
                              icon: Icons.location_on_outlined,
                              onTap: () {
                                unawaited(context.push(AppRoutes.addresses));
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
