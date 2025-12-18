import 'package:flutter/material.dart';
import 'package:token_app/styles/text/teststyle.dart';

enum UiType { admin, sales, cancel }

class ButtonWidget extends StatelessWidget {
  // final UiType type;
  final String text;
  final VoidCallback? onPressed;
  final bool isBackButton;
  const ButtonWidget(
      {super.key,
      required this.text,
      this.onPressed,
      this.isBackButton = false});
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
        style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(40),
            textStyle: StyleConstants.midBoldTS,
            foregroundColor: Colors.white,
            backgroundColor: isBackButton ? Colors.grey : null,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.zero))),
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            text.toUpperCase(),
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
        ));
  }
}
