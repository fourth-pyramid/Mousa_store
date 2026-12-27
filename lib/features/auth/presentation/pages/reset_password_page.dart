import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/features/auth/presentation/bloc/reset_password_bloc.dart';

typedef ResetPasswordView = ResetPasswordPage;

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({
    required this.resetToken,
    required this.email,
    super.key,
  });

  final String email;
  final String resetToken;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final ValueNotifier<bool> _obscureNewNotifier = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _obscureConfirmNotifier = ValueNotifier<bool>(true);
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _obscureNewNotifier.dispose();
    _obscureConfirmNotifier.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ResetPasswordBloc>().add(
      ResetPasswordEvent.submitted(
        email: widget.email,
        newPassword: _newPasswordController.text,
        passwordConfirm: _confirmPasswordController.text,
        resetToken: widget.resetToken,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ResetPasswordBloc>(),
    child: BlocListener<ResetPasswordBloc, ResetPasswordState>(
      listener: (context, state) {
        state.whenOrNull(
          success: (response) {
            CustomSnackBar.show(
              context,
              response.message,
              type: CustomSnackBarType.success,
            );
            context.go(AppRoutes.auth);
          },
          failure: (message) {
            CustomSnackBar.show(
              context,
              message,
              type: CustomSnackBarType.error,
            );
          },
        );
      },
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.edit_password_text)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxFormWidth,
              ),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.all(context.spacing.md),
                    sliver: SliverToBoxAdapter(
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ValueListenableBuilder<bool>(
                                valueListenable: _obscureNewNotifier,
                                builder: (context, obscureNew, _) =>
                                    AppTextField(
                                      controller: _newPasswordController,
                                      label: context.l10n.password_new_text,
                                      hint: context.l10n.password_new_text,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.newPassword,
                                      ],
                                      obscureText: obscureNew,
                                      suffixIcon: IconButton(
                                        tooltip:
                                            context.l10n.password_new_text,
                                        icon: Icon(
                                          obscureNew
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: context.colors.textSecondary,
                                        ),
                                        onPressed: () {
                                          _obscureNewNotifier.value =
                                              !obscureNew;
                                        },
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return context
                                              .l10n
                                              .required_field_text;
                                        }
                                        if (value.length < 8) {
                                          return context
                                              .l10n
                                              .password_min_8_chars_text;
                                        }
                                        return null;
                                      },
                                    ),
                              ),
                              SizedBox(height: context.spacing.md),
                              ValueListenableBuilder<bool>(
                                valueListenable: _obscureConfirmNotifier,
                                builder: (context, obscureConfirm, _) =>
                                    AppTextField(
                                      controller: _confirmPasswordController,
                                      label: context.l10n.password_confirm_text,
                                      hint: context.l10n.password_confirm_text,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.newPassword,
                                      ],
                                      obscureText: obscureConfirm,
                                      suffixIcon: IconButton(
                                        tooltip:
                                            context.l10n.password_confirm_text,
                                        icon: Icon(
                                          obscureConfirm
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color: context.colors.textSecondary,
                                        ),
                                        onPressed: () {
                                          _obscureConfirmNotifier.value =
                                              !obscureConfirm;
                                        },
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return context
                                              .l10n
                                              .required_field_text;
                                        }
                                        if (value !=
                                            _newPasswordController.text) {
                                          return context
                                              .l10n
                                              .passwords_do_not_match_text;
                                        }
                                        return null;
                                      },
                                      onFieldSubmitted: (_) => _submit(context),
                                    ),
                              ),
                              SizedBox(height: context.spacing.xl),
                              BlocSelector<
                                ResetPasswordBloc,
                                ResetPasswordState,
                                bool
                              >(
                                selector: (state) =>
                                    state is ResetPasswordLoading,
                                builder: (context, isLoading) => AppButton(
                                  text: context.l10n.save_text,
                                  variant: AppButtonVariant.accent,
                                  isLoading: isLoading,
                                  onPressed: isLoading
                                      ? null
                                      : () => _submit(context),
                                ),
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
      ),
    ),
  );
}
