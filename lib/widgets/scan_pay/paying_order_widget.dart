import 'package:flutter/material.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';

class PayingOrderWidget extends StatelessWidget {
  final String token;
  const PayingOrderWidget({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Cobro de orden",
        canPop: false,
        automaticallyImplyLeading: false,
        bottom: const [],
        children: [
          Text(
            "Procesando pago de orden al token",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            token,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 20,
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
            height: 20,
          ),
          Text(
            "No salgas de esta pantalla",
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
        ]);
  }
}
