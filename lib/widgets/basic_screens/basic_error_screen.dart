import 'package:flutter/material.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class BasicErrorScreen extends StatelessWidget {
  final String? title;
  final String error;
  final String? errorButtonText;
  final VoidCallback? onError;
  const BasicErrorScreen(
      {super.key,
      required this.error,
      this.title,
      this.errorButtonText,
      this.onError});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: title ?? "",
        canPop: true,
        automaticallyImplyLeading: false,
        bottom: [
          if (errorButtonText != null)
            ButtonWidget(
              text: errorButtonText!,
              onPressed: () {
                if (onError != null) {
                  onError!();
                }
              },
            )
        ],
        children: [
          const Icon(
            Icons.error,
            color: Colors.red,
            size: 180,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            error.replaceAll("Exception: ", ""),
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 20,
          ),
        ]);
  }
}
