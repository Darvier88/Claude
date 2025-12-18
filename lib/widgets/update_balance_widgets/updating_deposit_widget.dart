import 'package:flutter/material.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class UpdatingBalanceScreen extends StatelessWidget {
  final String token;
  const UpdatingBalanceScreen({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Carga de saldo",
        canPop: false,
        automaticallyImplyLeading: false,
        bottom: const [
          ButtonWidget(
            text: "VOLVER",
            isBackButton: true,
          )
        ],
        children: [
          Text(
            "Actualizando saldo",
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
            height: 60,
            width: 60,
            child: CircularProgressIndicator(
              color: Colors.grey,
              strokeWidth: 4,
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
