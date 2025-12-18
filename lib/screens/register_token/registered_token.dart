import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/screens/register_token/update_balance.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class RegisteredTokenScreen extends StatelessWidget {
  final String attenderId;
  final String tokenCode;
  final String tokenId;
  final double balance;
  final int tokensLeft;
  const RegisteredTokenScreen(
      {super.key,
      required this.attenderId,
      required this.tokenId,
      required this.tokenCode,
      required this.tokensLeft,
      required this.balance});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Registrar token",
        canPop: true,
        automaticallyImplyLeading: false,
        bottom: [
          ButtonWidget(
            text: "Continuar",
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => UpdateBalanceScreen(
                        attenderId: attenderId,
                        tokenId: tokenId,
                        tokenCode: tokenCode,
                        tokensLeft: tokensLeft,
                        balance: balance,
                      )));
            },
          )
        ],
        children: [
          const Text(
            "Token detectado",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          Text(
            tokenCode,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
            ),
          ),
          const SizedBox(
            height: 25,
          ),
          FaIcon(
            FontAwesomeIcons.solidCircleCheck,
            size: 120,
            color: AppColor.secondaryColor(),
          ),
          const SizedBox(
            height: 25,
          ),
          const Text(
            "Token registrado en",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
            ),
          ),
          Text(
            Provider.of<EventProvider>(context, listen: false).event != null
                ? Provider.of<EventProvider>(context, listen: false).event!.name
                : "",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ]);
  }
}
