import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/register_token/bloc.dart' as register_token;
import 'package:token_app/widgets/button_widget.dart';

class RegisteringErrorWidget extends StatelessWidget {
  final String error;
  final String token;
  const RegisteringErrorWidget({super.key, required this.token, required this.error});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 90),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.info_rounded, size: 160, color: Colors.red),
                  const SizedBox(height: 40),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: ButtonWidget(
                  text: "VOLVER",
                  isBackButton: true,
                  onPressed: () {
                    BlocProvider.of<register_token.RegisterTokenBloc>(
                      context,
                    ).add(const register_token.ScanToken("admin"));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
