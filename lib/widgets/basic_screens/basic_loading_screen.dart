import 'package:flutter/material.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';

class BasicLoadingScreen extends StatelessWidget {
  final String? title;
  final String message;
  // final VoidCallback? onCancel;
  final MaterialColor? progressColor;
  const BasicLoadingScreen(
      {super.key,
      required this.message,
      this.title,
      // this.onCancel,
      this.progressColor});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
      title: title,
      automaticallyImplyLeading: false,
      canPop: false,
      bottom: const [],
      children: [
        SizedBox(
          height: 50,
          width: 50,
          child: CircularProgressIndicator(
            color: progressColor,
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        Text(
          message,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
