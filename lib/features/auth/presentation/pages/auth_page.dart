import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/locator.dart';
import 'package:mousa_store/core/utils/screen_utils.dart';
import 'package:mousa_store/features/auth/presentation/bloc/login_bloc.dart';
import 'package:mousa_store/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:mousa_store/features/auth/presentation/widgets/auth_header.dart';
import 'package:mousa_store/features/auth/presentation/widgets/login_form.dart';
import 'package:mousa_store/features/auth/presentation/widgets/signup_form.dart';

typedef AuthView = AuthPage;

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    this.startWithLogin = true,
    this.returnOnSuccess = false,
  });
  final bool startWithLogin;
  final bool returnOnSuccess;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late final ValueNotifier<bool> _isLoginNotifier;

  @override
  void initState() {
    super.initState();
    _isLoginNotifier = ValueNotifier<bool>(widget.startWithLogin);
  }

  @override
  void dispose() {
    _isLoginNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    child: Scaffold(
      body: ValueListenableBuilder<bool>(
        valueListenable: _isLoginNotifier,
        builder: (context, isLogin, _) => Column(
          children: [
            Stack(
              children: [
                AuthHeader(
                  isLogin: isLogin,
                  onTabChanged: ({required isLogin}) {
                    _isLoginNotifier.value = isLogin;
                  },
                ),
                if (widget.returnOnSuccess || context.canPop())
                  PositionedDirectional(
                    top: MediaQuery.paddingOf(context).top + 6,
                    start: 8,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        if (context.canPop()) context.pop();
                      },
                    ),
                  ),
              ],
            ),
            MultiBlocProvider(
              providers: [
                BlocProvider(create: (context) => getIt<LoginBloc>()),
                BlocProvider(create: (context) => getIt<SignupBloc>()),
              ],
              child: Expanded(
                child: ResponsiveConstrainedBox(
                  maxWidth: AppBreakpoints.maxFormWidth,
                  child: isLogin
                      ? LoginForm(returnOnSuccess: widget.returnOnSuccess)
                      : SignupForm(returnOnSuccess: widget.returnOnSuccess),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
