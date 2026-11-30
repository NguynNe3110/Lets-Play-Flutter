import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

import '../../app.dart';
import 'bloc/login.dart';
import 'login_content.dart';

@RoutePage()
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends BasePageState<LoginPage, LoginBloc> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget buildPageListeners({required Widget child}) => BlocListener<LoginBloc, LoginState>(
    listenWhen: (previous, current) =>
        (!previous.didAuthenticate && current.didAuthenticate) ||
        previous.isRegistering != current.isRegistering,
    listener: (context, state) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (state.didAuthenticate) {
        TextInput.finishAutofillContext(shouldSave: !state.isGoogleSigningIn);
      } else if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    },
    child: child,
  );

  @override
  Widget buildPage(BuildContext context) => MediaQuery.fromView(
    view: View.of(context),
    child: CommonScaffold(
    hideKeyboardWhenTouchOutside: true,
    body: BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) => LoginContent(
        state: state,
        scrollController: _scrollController,
        emailController: _emailController,
        passwordController: _passwordController,
        nameController: _nameController,
        onEmailChanged: (value) => bloc.add(EmailTextFieldChanged(email: value)),
        onPasswordChanged: (value) => bloc.add(PasswordTextFieldChanged(password: value)),
        onNameChanged: (value) => bloc.add(DisplayNameTextFieldChanged(displayName: value)),
        onTogglePassword: () => bloc.add(const EyeIconPressed()),
        onSubmit: () => bloc.add(const LoginButtonPressed()),
        onGoogle: () => bloc.add(const GoogleLoginButtonPressed()),
        onToggleMode: () => bloc.add(const RegistrationModeChanged()),
        onGuest: () => bloc.add(const ContinueAsGuestPressed()),
        onClose: navigator.canPopSelfOrChildren ? () => navigator.pop() : null,
      ),
    ),
    ),
  );
}
