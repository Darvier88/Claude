import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/balance_check/bloc.dart';
import 'package:token_app/screens/transfer_balance/transfer_balance_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class LoadedBalanceCheckWidget extends StatefulWidget {
  final String firstTokenCode;
  final String firstTokenId;
  final String secondTokenCode;
  final String secondTokenId;
  final double balanceToTransfer;
  final double balance;
  final String eventName;
  final bool isAdmin;
  const LoadedBalanceCheckWidget(
      {super.key,
      required this.firstTokenId,
      required this.firstTokenCode,
      required this.secondTokenId,
      required this.secondTokenCode,
      required this.balanceToTransfer,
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
          ButtonWidget(
              text: "CONFIRMAR",
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => UpdateBalanceScreen(
                          firstTokenId: widget.firstTokenId,
                          firstTokenCode: widget.firstTokenCode,
                          secondTokenId: widget.secondTokenId,
                          secondTokenCode: widget.secondTokenCode,
                          balanceToTransfer: widget.balanceToTransfer,
                        )));
              }),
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
            "Saldo Actual",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            widget.secondTokenCode,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 5,
          ),
          Text(
            "US\$ ${widget.balance.toStringAsFixed(2)}",
            textAlign: TextAlign.center,
            style: StyleConstants.mediumSuperNumberTS
                .copyWith(color: Theme.of(context).appBarTheme.backgroundColor),
          ),
          const SizedBox(
            height: 20,
          ),
          Divider(
            color: Theme.of(context).appBarTheme.backgroundColor,
            height: 1,
            thickness: 1,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            "Saldo a recibir",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            widget.firstTokenCode,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 5,
          ),
          Text(
            "US\$ ${widget.balanceToTransfer.toStringAsFixed(2)}",
            textAlign: TextAlign.center,
            style: StyleConstants.mediumSuperNumberTS
                .copyWith(color: Theme.of(context).appBarTheme.backgroundColor),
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
