import 'package:flutter/material.dart';
import 'package:token_app/widgets/button_widget.dart';

class LoadingChargeInfoWidget extends StatelessWidget {
  final String title;
  final String token;
  const LoadingChargeInfoWidget(
      {super.key, required this.title, required this.token});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
                    height: 50,
                  ),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
