import 'package:flutter/material.dart';
import 'package:token_app/widgets/button_widget.dart';

class LoadingBalanceCheckWidget extends StatelessWidget {
  final String token;
  const LoadingBalanceCheckWidget({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      height: 25,
                    ),
                    const Text(
                      "Cargando el saldo disponible",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 25,
                      ),
                    ),
                    Text(
                      token,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(
                      height: 90,
                    ),
                    const SizedBox(
                      height: 80,
                      width: 80,
                      child: CircularProgressIndicator(
                        color: Colors.grey,
                        strokeWidth: 8,
                      ),
                    ),
                    const SizedBox(
                      height: 90,
                    ),
                    const Text(
                      "No salgas de esta pantalla",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: ButtonWidget(
                    text: "VOLVER",
                    isBackButton: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
