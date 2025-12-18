import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/balance_check/bloc.dart';
import 'package:token_app/screens/transfer_balance/write_update_balance.dart';
import 'package:token_app/screens/update_balance_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class LoadedBalanceCheckWidget extends StatefulWidget {
  final String tokenCode;
  final String tokenId;
  final double balance;
  final String eventName;
  final bool isAdmin;
  const LoadedBalanceCheckWidget(
      {super.key,
      required this.tokenId,
      required this.tokenCode,
      required this.balance,
      required this.eventName,
      required this.isAdmin});

  @override
  State<LoadedBalanceCheckWidget> createState() => _LoadedBalanceCheckWidgetState();
}

class _LoadedBalanceCheckWidgetState extends State<LoadedBalanceCheckWidget> {
  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Consulta de saldo",
        canPop: true,
        automaticallyImplyLeading: false,
        bottom: [
          if (widget.isAdmin) ...[
            ButtonWidget(
              text: "RECARGAR SALDO",
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => UpdateBalanceScreen(
                          tokenId: widget.tokenId,
                          tokenCode: widget.tokenCode,
                          tokensLeft: 1,
                        )));
              },
            ),
            ButtonWidget(
              text: "TRANSFERIR SALDO",
              onPressed: (widget.balance > 0)
                  ? () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => WriteUpdateBalanceScreen(
                                tokenId: widget.tokenId,
                                tokenCode: widget.tokenCode,
                                balance: widget.balance,
                              )));
                    }
                  : null,
            ),
          ],
          ButtonWidget(
            text: "VOLVER",
            isBackButton: true,
            onPressed: () {
              BlocProvider.of<BalanceCheckBloc>(context)
                  .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
            },
          ),
        ],
        children: [
          Text(
            "Saldo disponible",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            widget.tokenCode,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            "\$ ${widget.balance.toStringAsFixed(2)}",
            textAlign: TextAlign.center,
            style: StyleConstants.superNumberTS.copyWith(
                color: Theme.of(context).appBarTheme.backgroundColor, fontSize: 60),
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
            widget.eventName,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
        ]);
  }
}
