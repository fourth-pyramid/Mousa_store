import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/routing/app_routes.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/app_page_indicator.dart';
import 'package:mousa_store/features/onboarding/presentation/widgets/onboarding_item.dart';
import 'package:mousa_store/l10n/app_localizations.dart';

typedef OnboardingView = OnboardingPage;

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.image,
    required this.title,
    required this.description,
  });

  final String image;
  final String title;
  final String description;
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  final ValueNotifier<int> _currentPageNotifier = ValueNotifier<int>(0);

  @override
  void dispose() {
    _controller.dispose();
    _currentPageNotifier.dispose();
    super.dispose();
  }

  void _completeOnboarding({bool startWithLogin = true}) {
    unawaited(CacheHelper.setFirstOpenDone());
    context.go(
      AppRoutes.auth,
      extra: AuthArgs(startWithLogin: startWithLogin),
    );
  }

  void _goToNextPage() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.jumpToPage((_controller.page?.round() ?? 0) + 1);
      return;
    }
    unawaited(
      _controller.nextPage(
        duration: context.durations.normal,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _goToPreviousPage() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.jumpToPage((_controller.page?.round() ?? 0) - 1);
      return;
    }
    unawaited(
      _controller.previousPage(
        duration: context.durations.normal,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  List<_OnboardingSlideData> _slides(AppLocalizations l10n) => [
    _OnboardingSlideData(
      image: 'assets/on_boarding/on_boarding1.jpg',
      title: l10n.onboarding_title_1,
      description: l10n.onboarding_desc_1,
    ),
    _OnboardingSlideData(
      image: 'assets/on_boarding/on_boarding2.jpg',
      title: l10n.onboarding_title_2,
      description: l10n.onboarding_desc_2,
    ),
    _OnboardingSlideData(
      image: 'assets/on_boarding/on_boarding3.jpg',
      title: l10n.onboarding_title_3,
      description: l10n.onboarding_desc_3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final localization = context.l10n;
    final slides = _slides(localization);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColorTokens.darkBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed swipeable visual slides
            PageView.builder(
              controller: _controller,
              itemCount: slides.length,
              onPageChanged: (index) {
                _currentPageNotifier.value = index;
              },
              itemBuilder: (context, index) =>
                  OnboardingItem(image: slides[index].image),
            ),

            // Stationary top header (Brand mark + Step counter + Skip pill)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 0),
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, currentPage, _) {
                      final isLastPage = currentPage == slides.length - 1;
                      return Row(
                        children: [
                          const AppImage.asset(
                            'assets/images/mousa_store.png',
                            height: 36,
                            width: 36,
                            color: Colors.white,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 10),
                          _StepBadge(
                            currentStep: currentPage + 1,
                            totalSteps: slides.length,
                          ),
                          const Spacer(),
                          AnimatedOpacity(
                            opacity: isLastPage ? 0 : 1,
                            duration: context.durations.fast,
                            child: IgnorePointer(
                              ignoring: isLastPage,
                              child: _FrostedSkipButton(
                                label: localization.skip_text,
                                onPressed: _completeOnboarding,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            // Stationary bottom editorial content & CTA controls
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: ResponsiveConstrainedBox(
                  maxWidth: AppBreakpoints.maxFormWidth,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      24,
                      0,
                      24,
                      24,
                    ),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _currentPageNotifier,
                      builder: (context, currentPage, _) {
                        final slide = slides[currentPage];
                        final isLastPage = currentPage == slides.length - 1;
                        final isFirstPage = currentPage == 0;

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RepaintBoundary(
                              child: AppExpandingDotsIndicator(
                                controller: _controller,
                                count: slides.length,
                                effect: ExpandingDotsConfig(
                                  dotHeight: 6,
                                  dotWidth: 6,
                                  expansionFactor: 4.5,
                                  spacing: 6,
                                  activeDotColor: context.colors.accent,
                                  dotColor:
                                      Colors.white.withValues(alpha: 0.35),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            RepaintBoundary(
                              child: AnimatedSwitcher(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : context.durations.normal,
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                layoutBuilder:
                                    (currentChild, previousChildren) => Stack(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      children: [
                                        ...previousChildren,
                                        ?currentChild,
                                      ],
                                    ),
                                transitionBuilder: (child, animation) =>
                                    reduceMotion
                                    ? child
                                    : FadeTransition(
                                        opacity: animation,
                                        child: SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(0, 0.08),
                                            end: Offset.zero,
                                          ).animate(animation),
                                          child: child,
                                        ),
                                      ),
                                child: Column(
                                  key: ValueKey(currentPage),
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      slide.title,
                                      style: context.typography.display
                                          .copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            height: 1.3,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      slide.description,
                                      style: context.typography.bodyLarge
                                          .copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.82,
                                            ),
                                            height: 1.55,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            AnimatedSwitcher(
                              duration: context.durations.normal,
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: isLastPage
                                  ? Column(
                                      key: const ValueKey('final-actions'),
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _OnboardingPrimaryButton(
                                          label: localization.login_button,
                                          onPressed: _completeOnboarding,
                                        ),
                                        const SizedBox(height: 12),
                                        _OnboardingSecondaryButton(
                                          label: localization.sign_up_button,
                                          onPressed: () => _completeOnboarding(
                                            startWithLogin: false,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      key: const ValueKey('step-actions'),
                                      children: [
                                        if (!isFirstPage) ...[
                                          _OnboardingBackButton(
                                            onPressed: _goToPreviousPage,
                                          ),
                                          const SizedBox(width: 12),
                                        ],
                                        Expanded(
                                          child: _OnboardingPrimaryButton(
                                            label: localization.next_button,
                                            trailingIcon:
                                                Icons.arrow_forward_rounded,
                                            onPressed: _goToNextPage,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        '0$currentStep / 0$totalSteps',
        style: context.typography.caption.copyWith(
          color: Colors.white.withValues(alpha: 0.9),
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );
}

class _FrostedSkipButton extends StatelessWidget {
  const _FrostedSkipButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                label,
                style: context.typography.label.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _OnboardingBackButton extends StatelessWidget {
  const _OnboardingBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.sizes.buttonHeight,
    height: context.sizes.buttonHeight,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: context.radius.mdBorder,
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: context.radius.mdBorder,
          child: const Center(
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    ),
  );
}

class _OnboardingPrimaryButton extends StatelessWidget {
  const _OnboardingPrimaryButton({
    required this.label,
    required this.onPressed,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: context.sizes.buttonHeight,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.accent,
        borderRadius: context.radius.mdBorder,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: context.radius.mdBorder,
          splashColor: Colors.white.withValues(alpha: 0.16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: context.typography.button.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, color: Colors.white, size: 18),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _OnboardingSecondaryButton extends StatelessWidget {
  const _OnboardingSecondaryButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: context.sizes.buttonHeight,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.38),
        borderRadius: context.radius.mdBorder,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: context.radius.mdBorder,
          splashColor: Colors.white.withValues(alpha: 0.12),
          child: Center(
            child: Text(
              label,
              style: context.typography.button.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
