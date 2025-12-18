import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:token_app/bloc/balance_check/bloc.dart';
import 'package:token_app/providers/store_provider.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/widgets/button_widget.dart';

class LoadedBalanceCheckWidget extends StatefulWidget {
  final String tokenCode;
  final String tokenId;
  final double balance;
  const LoadedBalanceCheckWidget(
      {super.key,
      required this.tokenId,
      required this.tokenCode,
      required this.balance});

  @override
  State<LoadedBalanceCheckWidget> createState() =>
      _LoadedBalanceCheckWidgetState();
}

class _LoadedBalanceCheckWidgetState extends State<LoadedBalanceCheckWidget> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 25,
                ),
                const Text(
                  "Saldo disponible",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
                Text(
                  widget.tokenCode,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                  ),
                ),
                const SizedBox(
                  height: 25,
                ),
                Text(
                  "\$ ${widget.balance.toStringAsFixed(2)}",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColor.adminColor(),
                      fontSize: 40,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  height: 25,
                ),
                const Text(
                  "Evento registrado",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
                Text(
                  (Provider.of<StoreProvider>(context, listen: false).store !=
                          null)
                      ? Provider.of<StoreProvider>(context, listen: false)
                          .store!
                          .name
                      : "Punto de venta desconocido",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                  ),
                ),
                const SizedBox(
                  height: 25,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  ButtonWidget(
                    text: "VOLVER",
                    isBackButton: true,
                    onPressed: () {
                      BlocProvider.of<BalanceCheckBloc>(context)
                          .add(const ScanToken("sales"));
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
