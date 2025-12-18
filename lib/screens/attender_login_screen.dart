import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/auth/auth_bloc.dart';
import 'package:token_app/bloc/auth/auth_event.dart';
import 'package:token_app/bloc/login/bloc.dart';
import 'package:token_app/screens/register_screen.dart';
import 'package:token_app/screens/forgot_password_screen.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/button_widget.dart';

class AttenderLoginScreen extends StatefulWidget {
  const AttenderLoginScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const AttenderLoginScreen());
  }

  @override
  State<AttenderLoginScreen> createState() => _AttenderLoginScreenState();
}

class _AttenderLoginScreenState extends State<AttenderLoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LogingSuccessAttender) {
          BlocProvider.of<AuthBloc>(
            context,
          ).add(LoggedInAttender(loginResponse: state.loginResponse));
        } else if (state is LoginFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.error, style: StyleConstants.smallRegularTS),
                duration: const Duration(seconds: 1),
              ),
            );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Iniciar Sesión')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(StyleConstants.screenPadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Image.asset("assets/logo.png"),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: Colors.grey[200],
                    ),
                    child: TextField(
                      controller: usernameController,
                      key: const Key('username_textField'),
                      cursorColor: AppColor.adminColor(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: "correo",
                        alignLabelWithHint: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: Colors.grey[200],
                    ),
                    child: Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        TextField(
                          obscureText: _obscureText,
                          controller: passwordController,
                          key: const Key('password_textField'),
                          cursorColor: AppColor.adminColor(),
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            hintText: "contraseña",
                            border: InputBorder.none,
                            alignLabelWithHint: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (value) => setState(() {}),
                        ),
                        IconButton(
                          icon: Icon(
                            _obscureText ? Icons.visibility : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  ButtonWidget(
                    text: (state is LogingIn) ? "Iniciando sesión" : "Iniciar sesión",
                    onPressed:
                        (state is LogingIn)
                            ? null
                            : () {
                              BlocProvider.of<LoginBloc>(context).add(
                                LoginAttender(
                                  usernameController.text,
                                  passwordController.text,
                                ),
                              );
                            },
                  ),
                  const SizedBox(height: 40),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      );
                    },
                    child: const Text("Crear Cuenta", style: TextStyle(fontSize: 16)),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                      );
                    },
                    child: const Text(
                      "Olvidé mi Contraseña",
                      style: TextStyle(color: Colors.red, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
