import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/constants/policy_texts.dart';
import 'package:token_app/screens/attender_login_screen.dart';
import 'package:token_app/screens/terms_screen.dart';
import '../bloc/register_user/register_bloc.dart';
import '../bloc/register_user/register_event.dart';
import '../bloc/register_user/register_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool disableButton = false;
  bool _acceptedTerms = false;

  static const Color mainBlue = Color(0xFF0051D2);

  String? _validateName(String? value) {
    final RegExp nameRegex = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ ]+$');
    if (value == null || value.isEmpty) {
      return "El nombre es obligatorio";
    } else if (!nameRegex.hasMatch(value)) {
      return "Solo se permiten letras y espacios";
    }
    return null;
  }

  String? _validateLastName(String? value) {
    final RegExp nameRegex = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ ]+$');
    if (value == null || value.isEmpty) {
      return "El apellido es obligatorio";
    } else if (!nameRegex.hasMatch(value)) {
      return "Solo se permiten letras y espacios";
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value != null && value.isNotEmpty && !RegExp(r'^\d{10}$').hasMatch(value)) {
      return "El teléfono debe tener 10 dígitos.";
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final RegExp emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (value == null || value.isEmpty) {
      return "El correo es obligatorio";
    } else if (!emailRegex.hasMatch(value)) {
      return "Formato de correo no válido";
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "La contraseña es obligatoria";
    } else if (value.length < 6) {
      return "Debe tener al menos 6 caracteres";
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Confirma la contraseña";
    } else if (value != _passwordController.text) {
      return "Las contraseñas no coinciden";
    }
    return null;
  }

  void _onRegisterPressed(BuildContext context) {
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Debes aceptar los términos y condiciones para continuar."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      context.read<RegisterBloc>().add(
        RegisterUser(
          fullName: "${_nameController.text} ${_lastNameController.text}",
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text,
          email: _emailController.text,
          password: _passwordController.text,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Registro de Usuario"),
          centerTitle: true,
          backgroundColor: mainBlue,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: BlocConsumer<RegisterBloc, RegisterState>(
                  listener: (context, state) {
                    if (state is RegisterSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Registro realizado. Revise su correo."),
                        ),
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AttenderLoginScreen(),
                        ),
                      );
                    } else if (state is RegisterFailure) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(state.message)));
                      setState(() {
                        disableButton = false;
                      });
                    } else if (state is RegisterLoading) {
                      setState(() {
                        disableButton = true;
                      });
                    }
                  },
                  builder: (context, state) {
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextField(
                              _nameController,
                              "Nombre",
                              Icons.person,
                              _validateName,
                            ),
                            const SizedBox(height: 15),
                            _buildTextField(
                              _lastNameController,
                              "Apellido",
                              Icons.person,
                              _validateLastName,
                            ),
                            const SizedBox(height: 15),
                            _buildTextField(
                              _phoneController,
                              "Teléfono (Opcional)",
                              Icons.phone,
                              _validatePhone,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 15),
                            _buildTextField(
                              _emailController,
                              "Correo",
                              Icons.email,
                              _validateEmail,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 15),
                            _buildPasswordField(
                              controller: _passwordController,
                              hintText: "Contraseña",
                              validator: _validatePassword,
                              obscureText: _obscurePassword,
                              toggleObscure: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            const SizedBox(height: 15),
                            _buildPasswordField(
                              controller: _confirmPasswordController,
                              hintText: "Confirmar Contraseña",
                              validator: _validateConfirmPassword,
                              obscureText: _obscureConfirmPassword,
                              toggleObscure: () {
                                setState(() {
                                  _obscureConfirmPassword = !_obscureConfirmPassword;
                                });
                              },
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _acceptedTerms = !_acceptedTerms;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 4,
                                    ),
                                    child: Icon(
                                      _acceptedTerms
                                          ? Icons.check_box
                                          : Icons.check_box_outline_blank,
                                      color: _acceptedTerms ? mainBlue : Colors.grey,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) => const TermsScreen(
                                                title: 'Términos y Condiciones',
                                                content: PolicyTexts.termsAndConditions,
                                              ),
                                        ),
                                      );
                                    },
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black,
                                        ),
                                        children: [
                                          const TextSpan(text: "Acepto los "),
                                          TextSpan(
                                            text: "términos y condiciones",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: mainBlue,
                                              decoration: TextDecoration.underline,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Center(
                                  child: ElevatedButton(
                                    onPressed:
                                        (!disableButton)
                                            ? () => _onRegisterPressed(context)
                                            : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: mainBlue,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                        horizontal: 50,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: const Text(
                                      "Registrar",
                                      style: TextStyle(color: Colors.white, fontSize: 16),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Center(
                                  child: TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text(
                                      "Cancelar",
                                      style: TextStyle(color: Colors.red, fontSize: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hintText,
    IconData icon,
    String? Function(String?)? validator, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: mainBlue),
        labelText: hintText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: mainBlue),
        ),
        filled: true,
        fillColor: Colors.grey[200],
      ),
      keyboardType: keyboardType,
      validator: validator,
      onChanged: (value) {
        if (hintText == "Nombre" || hintText == "Apellido") {
          if (value.isNotEmpty) {
            final capitalizedValue = value[0].toUpperCase() + value.substring(1);
            controller.value = controller.value.copyWith(
              text: capitalizedValue,
              selection: TextSelection.collapsed(offset: capitalizedValue.length),
            );
          }
        }
      },
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required String? Function(String?) validator,
    required bool obscureText,
    required VoidCallback toggleObscure,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock, color: mainBlue),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey,
          ),
          onPressed: toggleObscure,
        ),
        labelText: hintText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: mainBlue),
        ),
        filled: true,
        fillColor: Colors.grey[200],
      ),
      validator: validator,
    );
  }
}
