import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:token_app/bloc/forgot_password/forgot_password_event.dart';
import 'package:token_app/bloc/forgot_password/forgot_password_state.dart';
import 'attender_login_screen.dart';

class ConfirmationCodeScreen extends StatefulWidget {
  final String email;
  const ConfirmationCodeScreen({super.key, required this.email});

  @override
  State<ConfirmationCodeScreen> createState() => _ConfirmationCodeScreenState();
}

class _ConfirmationCodeScreenState extends State<ConfirmationCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tokenController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  static const Color mainBlue = Color(0xFF0051D2);

  String? _validatePassword(String? value) {
    if (value == null || value.length < 6) {
      return "Debe tener al menos 6 caracteres";
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) {
      return "Las contraseñas no coinciden";
    }
    return null;
  }

  void _onConfirmPressed() {
    if (_formKey.currentState!.validate()) {
      context.read<ForgotPasswordBloc>().add(
            ResetPassword(
              email: widget.email,
              token: int.tryParse(_tokenController.text) ?? 0,
              newPassword: _passwordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: BlocProvider.of<ForgotPasswordBloc>(context),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Confirmar Código"),
          backgroundColor: mainBlue,
        ),
        body: BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
          listener: (context, state) {
            if (state is PasswordResetSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Contraseña actualizada con éxito"),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const AttenderLoginScreen()),
                (route) => false,
              );
            } else if (state is ForgotPasswordError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("Correo: ${widget.email}"),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _tokenController,
                            decoration: const InputDecoration(
                              labelText: "Código de verificación",
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) => value == null || value.isEmpty
                                ? "Código requerido"
                                : null,
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _passwordController,
                            decoration: const InputDecoration(
                              labelText: "Nueva contraseña",
                              border: OutlineInputBorder(),
                            ),
                            obscureText: true,
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _confirmPasswordController,
                            decoration: const InputDecoration(
                              labelText: "Confirmar contraseña",
                              border: OutlineInputBorder(),
                            ),
                            obscureText: true,
                            validator: _validateConfirmPassword,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _onConfirmPressed,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: mainBlue,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 12),
                            ),
                            child: const Text("Confirmar",
                                style: TextStyle(color: Colors.white)),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
