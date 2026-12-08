import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_image.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    required this.isLogin,
    required this.onTabChanged,
    super.key,
  });
  final bool isLogin;
  final void Function({required bool isLogin}) onTabChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColorTokens.darkSurface,
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      border: Border(
        bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
    ),
    child: SizedBox(
      width: double.infinity,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            top: 16,
            bottom: 16,
            start: 20,
            end: 20,
          ),
          child: Column(
            children: [
              const Center(
                child: AppImage.asset(
                  'assets/images/mousa_store.png',
                  height: 80,
                  width: 80,
                  color: Colors.white,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: context.durations.fast,
                child: Text(
                  isLogin
                      ? context.l10n.auth_login
                      : context.l10n.auth_register,
                  key: ValueKey(isLogin),
                  style: context.typography.h1.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF222226),
                    borderRadius: context.radius.mdBorder,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final tabWidth = constraints.maxWidth / 2;
                        final isRtl =
                            Directionality.of(context) == TextDirection.rtl;

                        return Stack(
                          children: [
                            AnimatedPositioned(
                              duration: context.durations.normal,
                              curve: Curves.easeOutCubic,
                              left: isRtl
                                  ? (isLogin ? tabWidth : 0)
                                  : (isLogin ? 0 : tabWidth),
                              width: tabWidth,
                              top: 0,
                              bottom: 0,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: context.colors.accent,
                                  borderRadius: context.radius.smBorder,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => onTabChanged(isLogin: true),
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: context.durations.fast,
                                        style: context.typography.labelLarge
                                            .copyWith(
                                              color: isLogin
                                                  ? Colors.white
                                                  : const Color(0xFF9E9E9E),
                                              fontWeight: isLogin
                                                  ? FontWeight.bold
                                                  : FontWeight.w500,
                                              fontSize: 13,
                                            ),
                                        child: Text(context.l10n.auth_login),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => onTabChanged(isLogin: false),
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: context.durations.fast,
                                        style: context.typography.labelLarge
                                            .copyWith(
                                              color: !isLogin
                                                  ? Colors.white
                                                  : const Color(0xFF9E9E9E),
                                              fontWeight: !isLogin
                                                  ? FontWeight.bold
                                                  : FontWeight.w500,
                                              fontSize: 13,
                                            ),
                                        child: Text(context.l10n.auth_register),
                                      ),
                                    ),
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
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
