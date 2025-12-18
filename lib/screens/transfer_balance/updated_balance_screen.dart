import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/admin_event/admin_event_loaded.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class UpdatedBalanceScreen extends StatelessWidget {
  final String firstTokenCode;
  final double firstTokenBalance;
  final String secondTokenCode;
  final double secondTokenId;
  const UpdatedBalanceScreen(
      {super.key,
      required this.firstTokenCode,
      required this.firstTokenBalance,
      required this.secondTokenCode,
      required this.secondTokenId});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Carga de saldo",
        canPop: false,
        automaticallyImplyLeading: false,
        bottom: [
          ButtonWidget(
            text: "Regresar a la pantalla principal",
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => AdminEventLoadedWidget(
                    event: Provider.of<EventProvider>(context, listen: false).event!,
                    role: 'event_admin',
                  ),
                ),
                (route) => false,
              );
            },
          ),
        ],
        children: [
          Text(
            "Carga exitosa",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            secondTokenCode,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 20,
          ),
          FaIcon(
            FontAwesomeIcons.solidCircleCheck,
            size: 120,
            color: AppColor.secondaryColor(),
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            "Evento registrado",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            Provider.of<EventProvider>(context, listen: false).event != null
                ? Provider.of<EventProvider>(context, listen: false).event!.name
                : "",
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            "Nuevo saldo disponible",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            "\$${secondTokenId.toStringAsFixed(2)}",
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
        ]);
  }
}
