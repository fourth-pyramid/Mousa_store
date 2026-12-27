import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/core/widgets/custom_form_field.dart';
import 'package:mousa_store/features/auth/presentation/bloc/forgot_password_bloc.dart';
import 'package:mousa_store/features/auth/presentation/bloc/otp_bloc.dart';

typedef ForgetPasswordView = ForgotPasswordPage;

final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ForgotPasswordBloc>().add(
      ForgotPasswordEvent.submitted(email: _emailController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ForgotPasswordBloc>(),
    child: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
      listener: (context, state) {
        state.whenOrNull(
          success: (response, email) {
            unawaited(
              context.push(
                AppRoutes.otp,
                extra: OtpArgs(
                  email: email,
                  flowType: OtpFlowType.forgotPassword,
                ),
              ),
            );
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
        appBar: AppBar(title: Text(context.l10n.reset_password_text)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxFormWidth,
              ),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.all(context.spacing.lg),
                    sliver: SliverToBoxAdapter(
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppTextField(
                                controller: _emailController,
                                label: context.l10n.email_text,
                                hint: 'name@example.com',
                                keyboardType: TextInputType.emailAddress,
                                textDirection: TextDirection.ltr,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.email],
                                prefixIcon: ExcludeSemantics(
                                  child: Icon(
                                    Icons.email_outlined,
                                    color: context.colors.textSecondary,
                                  ),
                                ),
                                validator: (value) {
                                  final trimmed = (value ?? '').trim();
                                  if (trimmed.isEmpty ||
                                      !_emailRegex.hasMatch(trimmed)) {
                                    return context.l10n.email_validation_error;
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (_) => _submit(context),
                              ),
                              SizedBox(height: context.spacing.xl),
                              BlocSelector<
                                ForgotPasswordBloc,
                                ForgotPasswordState,
                                bool
                              >(
                                selector: (state) =>
                                    state is ForgotPasswordLoading,
                                builder: (context, isLoading) => AppButton(
                                  text: context.l10n.send_button,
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
