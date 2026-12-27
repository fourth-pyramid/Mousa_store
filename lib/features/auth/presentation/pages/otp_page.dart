import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/core/widgets/app_otp_field.dart';
import 'package:mousa_store/core/widgets/custom_button.dart';
import 'package:mousa_store/features/auth/presentation/bloc/otp_bloc.dart';

typedef OtpView = OtpPage;

class OtpPage extends StatelessWidget {
  const OtpPage({
    required this.email,
    this.flowType = OtpFlowType.signup,
    this.returnOnSuccess = false,
    super.key,
  });

  final String email;
  final OtpFlowType flowType;
  final bool returnOnSuccess;

  static String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        getIt<OtpBloc>(param1: flowType)..add(const OtpEvent.started()),
    child: BlocListener<OtpBloc, OtpState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == OtpStatus.success) {
          if (state.flowType == OtpFlowType.forgotPassword) {
            unawaited(
              context.push(
                AppRoutes.resetPassword,
                extra: ResetPasswordArgs(
                  email: email,
                  resetToken: state.resetToken ?? '',
                ),
              ),
            );
          } else if (state.flowType == OtpFlowType.signup) {
            CustomSnackBar.show(
              context,
              state.message,
              type: CustomSnackBarType.success,
            );
            if (returnOnSuccess && context.canPop()) {
              context.pop();
            } else {
              context.go(
                AppRoutes.auth,
                extra: AuthArgs(returnOnSuccess: returnOnSuccess),
              );
            }
          }
        } else if (state.status == OtpStatus.error) {
          CustomSnackBar.show(
            context,
            state.message,
            type: CustomSnackBarType.error,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.otp_verification)),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: context.spacing.lg),
                          Text(
                            context.l10n.otp_verification,
                            textAlign: TextAlign.center,
                            style: context.typography.h1.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: context.spacing.xs),
                          Text(
                            context.l10n.enter_otp,
                            textAlign: TextAlign.center,
                            style: context.typography.body.copyWith(
                              color: context.colors.textSecondary,
                            ),
                          ),
                          if (email.isNotEmpty) ...[
                            SizedBox(height: context.spacing.xxs),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                email,
                                textAlign: TextAlign.center,
                                style: context.typography.labelLarge.copyWith(
                                  color: context.colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: context.spacing.xxl),
                          BlocSelector<OtpBloc, OtpState, bool>(
                            selector: (state) => state.status == OtpStatus.error,
                            builder: (context, isError) {
                              final bloc = context.read<OtpBloc>();
                              return AppOtpField(
                                isError: isError,
                                style: context.typography.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                onChanged: (code) =>
                                    bloc.add(OtpEvent.codeChanged(code)),
                                onCompleted: (code) =>
                                    bloc.add(OtpEvent.codeChanged(code)),
                              );
                            },
                          ),
                          SizedBox(height: context.spacing.xxl),
                          BlocSelector<
                            OtpBloc,
                            OtpState,
                            ({bool isLoading, bool isComplete})
                          >(
                            selector: (state) => (
                              isLoading: state.status == OtpStatus.loading,
                              isComplete: state.otpCode.length >= 6,
                            ),
                            builder: (context, data) => AppButton(
                              text: context.l10n.verify,
                              variant: AppButtonVariant.accent,
                              isLoading: data.isLoading,
                              onPressed: data.isLoading || !data.isComplete
                                  ? null
                                  : () => context.read<OtpBloc>().add(
                                      OtpEvent.verifySubmitted(email: email),
                                    ),
                            ),
                          ),
                          SizedBox(height: context.spacing.md),
                          BlocSelector<OtpBloc, OtpState, int>(
                            selector: (state) => state.remainingSeconds,
                            builder: (context, remainingSeconds) => Center(
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                ),
                                onPressed: remainingSeconds == 0
                                    ? () => context.read<OtpBloc>().add(
                                        OtpEvent.resendSubmitted(email: email),
                                      )
                                    : null,
                                child: Text(
                                  remainingSeconds == 0
                                      ? context.l10n.resend_code
                                      : '${context.l10n.resend_after} ${_formatTime(remainingSeconds)}',
                                  style: context.typography.labelLarge.copyWith(
                                    color: remainingSeconds == 0
                                        ? context.colors.primary
                                        : context.colors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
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
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
