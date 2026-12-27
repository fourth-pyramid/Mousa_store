import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/auth_service.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_bottom_sheet.dart';
import 'package:mousa_store/core/widgets/cart_icon_button.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:mousa_store/features/profile/presentation/widgets/language_selection_sheet.dart';
import 'package:mousa_store/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:mousa_store/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:mousa_store/features/profile/presentation/widgets/profile_quick_actions.dart';
import 'package:mousa_store/features/profile/presentation/widgets/theme_selection_sheet.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/language_bloc.dart';
import 'package:mousa_store/features/setting_profile/presentation/bloc/theme_bloc.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = getIt<AuthService>();
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profile_tab),
        actions: const [CartIconButton()],
      ),
      body: ListenableBuilder(
        listenable: authService,
        builder: (context, _) {
          final isLoggedIn = authService.isLoggedIn;
          final user = authService.user;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  context.spacing.md,
                  context.spacing.md,
                  context.spacing.md,
                  100,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileHeaderCard(
                            isLoggedIn: isLoggedIn,
                            user: user,
                            onEditTap: () => unawaited(
                              context.push(AppRoutes.settings),
                            ),
                            onLoginTap: () => context.go(AppRoutes.auth),
                            onSignUpTap: () => context.go(
                              AppRoutes.auth,
                              extra: const AuthArgs(startWithLogin: false),
                            ),
                          ),
                          if (isLoggedIn) ...[
                            SizedBox(height: context.spacing.md),
                            ProfileQuickActions(
                              onOrdersTap: () => context.go(AppRoutes.orders),
                              onFavoritesTap: () =>
                                  context.go(AppRoutes.favorites),
                              onAddressesTap: () => unawaited(
                                context.push(AppRoutes.addresses),
                              ),
                            ),
                            SizedBox(height: context.spacing.lg),
                            ProfileMenuSection(
                              title: l10n.account_text,
                              items: [
                                ProfileMenuItem(
                                  itemKey: const Key('profile_item_personal'),
                                  title: l10n.personal_information_text,
                                  subtitle:
                                      l10n.change_personal_information_text,
                                  icon: Icons.person_outline_rounded,
                                  onTap: () => unawaited(
                                    context.push(AppRoutes.settings),
                                  ),
                                ),
                                ProfileMenuItem(
                                  itemKey: const Key('profile_item_addresses'),
                                  title: l10n.addresses_text,
                                  icon: Icons.location_on_outlined,
                                  onTap: () => unawaited(
                                    context.push(AppRoutes.addresses),
                                  ),
                                ),
                                ProfileMenuItem(
                                  itemKey: const Key(
                                    'profile_item_notifications',
                                  ),
                                  title: l10n.notifications_text,
                                  icon: Icons.notifications_none_rounded,
                                  onTap: () => unawaited(
                                    context.push(AppRoutes.notifications),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          SizedBox(height: context.spacing.lg),
                          const _SettingsSection(),
                          SizedBox(height: context.spacing.lg),
                          ProfileMenuSection(
                            title: l10n.help_and_legal_text,
                            items: [
                              ProfileMenuItem(
                                title: l10n.contact_us_text,
                                icon: Icons.headset_mic_outlined,
                                onTap: () => unawaited(
                                  context.push(AppRoutes.contactUs),
                                ),
                              ),
                              ProfileMenuItem(
                                title: l10n.privacy_policy_text,
                                icon: Icons.privacy_tip_outlined,
                                onTap: () => unawaited(
                                  context.push(AppRoutes.privacyPolicy),
                                ),
                              ),
                              ProfileMenuItem(
                                title: l10n.return_policy_text,
                                icon: Icons.assignment_return_outlined,
                                onTap: () => unawaited(
                                  context.push(
                                    AppRoutes.policyPath('return-policy'),
                                    extra: PolicyArgs(
                                      slug: 'return-policy',
                                      fallbackTitle: l10n.return_policy_text,
                                    ),
                                  ),
                                ),
                              ),
                              ProfileMenuItem(
                                title: l10n.shipping_policy_text,
                                icon: Icons.local_shipping_outlined,
                                onTap: () => unawaited(
                                  context.push(
                                    AppRoutes.policyPath('shipping-policy'),
                                    extra: PolicyArgs(
                                      slug: 'shipping-policy',
                                      fallbackTitle: l10n.shipping_policy_text,
                                    ),
                                  ),
                                ),
                              ),
                              ProfileMenuItem(
                                title: l10n.terms_and_conditions_text,
                                icon: Icons.gavel_outlined,
                                onTap: () => unawaited(
                                  context.push(
                                    AppRoutes.policyPath(
                                      'terms-and-conditions',
                                    ),
                                    extra: PolicyArgs(
                                      slug: 'terms-and-conditions',
                                      fallbackTitle:
                                          l10n.terms_and_conditions_text,
                                    ),
                                  ),
                                ),
                              ),
                              ProfileMenuItem(
                                title: l10n.consumer_protection_text,
                                icon: Icons.verified_user_outlined,
                                onTap: () => unawaited(
                                  context.push(
                                    AppRoutes.policyPath('consumer-protection'),
                                    extra: PolicyArgs(
                                      slug: 'consumer-protection',
                                      fallbackTitle:
                                          l10n.consumer_protection_text,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (isLoggedIn) ...[
                            SizedBox(height: context.spacing.lg),
                            ProfileLogoutCard(
                              onTap: () => _showLogoutDialog(
                                context,
                                authService,
                                l10n,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLogoutDialog(
    BuildContext context,
    AuthService authService,
    AppLocalizations localizations,
  ) {
    final router = GoRouter.of(context);
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(localizations.logout_confirmation_text),
          content: Text(localizations.logout_confirmation_message_shure_text),
          actions: [
            AppButton(
              text: localizations.cancel_text,
              variant: AppButtonVariant.ghost,
              isFullWidth: false,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            AppButton(
              text: localizations.logout_text,
              isFullWidth: false,
              backgroundColor: dialogContext.colors.error,
              textColor: dialogContext.colors.onError,
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await authService.logout();
                getIt<FavoriteBloc>().add(const FavoriteResetRequested());
                router.go(AppRoutes.auth);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocSelector<LanguageBloc, LanguageState, String>(
      selector: (state) => state.locale.languageCode,
      builder: (context, languageCode) =>
          BlocSelector<ThemeBloc, ThemeState, ThemeMode>(
            selector: (state) => state.themeMode,
            builder: (context, themeMode) {
              final languageText = languageCode == 'ar'
                  ? l10n.arabic_text
                  : l10n.english_text;
              final themeText = switch (themeMode) {
                ThemeMode.light => l10n.light_mode_text,
                ThemeMode.dark => l10n.dark_mode_text,
                ThemeMode.system => l10n.system_mode_text,
              };

              return ProfileMenuSection(
                title: l10n.settings_text,
                items: [
                  ProfileMenuItem(
                    itemKey: const Key('profile_item_language'),
                    title: l10n.change_language_text,
                    trailingText: languageText,
                    icon: Icons.language_rounded,
                    onTap: () => unawaited(
                      AppBottomSheet.show<void>(
                        context: context,
                        child: const LanguageSelectionSheet(),
                      ),
                    ),
                  ),
                  ProfileMenuItem(
                    itemKey: const Key('profile_item_theme'),
                    title: l10n.enable_dark_mode_text,
                    trailingText: themeText,
                    icon: Icons.brightness_6_outlined,
                    onTap: () => unawaited(
                      AppBottomSheet.show<void>(
                        context: context,
                        child: const ThemeSelectionSheet(),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }
}
