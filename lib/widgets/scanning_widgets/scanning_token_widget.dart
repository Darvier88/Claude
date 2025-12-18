import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class ScanningTokenScreen extends StatelessWidget {
  final String scafoldTitle;
  const ScanningTokenScreen({super.key, required this.scafoldTitle});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: scafoldTitle,
        canPop: true,
        automaticallyImplyLeading: false,
        bottom: [
          ButtonWidget(
            text: "VOLVER",
            isBackButton: true,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
        children: [
          Text(
            "Acerca el token al lector",
            textAlign: TextAlign.center,
            // style: Theme.of(context).textTheme.bodyMedium
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 20,
          ),
          const FaIcon(
            FontAwesomeIcons.nfcSymbol,
            size: 160,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            "Escaneando...",
            textAlign: TextAlign.center,
            // style: Theme.of(context).textTheme.bodyMedium
            style: StyleConstants.midRegularTS,
          ),
        ]);
  }
}
