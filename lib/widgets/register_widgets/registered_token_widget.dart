import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:token_app/bloc/event_info/bloc.dart';
import 'package:token_app/bloc/register_token/bloc.dart';
import 'package:token_app/bloc/update_balance_bloc/update_balance_bloc.dart';
import 'package:token_app/bloc/update_balance_bloc/update_balance_event.dart';
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/screens/update_balance_screen.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class RegisteredTokenScreen extends StatelessWidget {
  final String tokenCode;
  final String tokenId;
  final bool flag;
  final String balance;
  final int tokensLeft;
  const RegisteredTokenScreen(
      {super.key,
      required this.tokenId,
      required this.tokenCode,
      required this.flag,
      required this.tokensLeft,
      this.balance = ""});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Registrar token",
        canPop: true,
        automaticallyImplyLeading: false,
        bottom: (!flag)
            ? [
                ButtonWidget(
                  text: "CARGAR SALDO",
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => UpdateBalanceScreen(
                              tokenId: tokenId,
                              tokenCode: tokenCode,
                              tokensLeft: tokensLeft,
                            )));
                  },
                ),
                ButtonWidget(
                  text: "VOLVER",
                  isBackButton: true,
                  onPressed: () {
                    BlocProvider.of<RegisterTokenBloc>(context)
                        .add(const ScanToken("admin"));
                    BlocProvider.of<EventInfoBloc>(context).add(const LoadEvent());
                  },
                ),
              ]
            : [
                ButtonWidget(
                  text: "Continuar",
                  onPressed: () {
                    BlocProvider.of<UpdateBalanceBloc>(context).add(UpdateBalance(
                        tokenId, tokenCode, double.parse(balance), "credit_card"));
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => UpdateBalanceScreen(
                              tokenId: tokenId,
                              tokenCode: tokenCode,
                              flag: true,
                              tokensLeft: tokensLeft,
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
