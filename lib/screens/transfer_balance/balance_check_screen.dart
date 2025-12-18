import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/balance_check/bloc.dart';
import 'package:token_app/screens/transfer_balance/loaded_check_screen.dart';
import 'package:token_app/widgets/admin_balance_check_widgets/loading_balance_check_widget.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/scanning_widgets/scanning_token_widget.dart';

class BalanceCheckScreen extends StatefulWidget {
  final String tokenCode;
  final String tokenId;
  final double balance;
  final bool isAdmin;
  const BalanceCheckScreen({
    super.key,
    required this.isAdmin,
    required this.tokenCode,
    required this.balance,
    required this.tokenId,
  });

  @override
  State<BalanceCheckScreen> createState() => _BalanceCheckScreenState();
}

class _BalanceCheckScreenState extends State<BalanceCheckScreen>
    with AutomaticKeepAliveClientMixin<BalanceCheckScreen> {
  @override
  bool get wantKeepAlive => true;
  @override
  void initState() {
    BlocProvider.of<BalanceCheckBloc>(context)
        .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<BalanceCheckBloc, BalanceCheckState>(
      builder: (context, state) {
        if (state is Scanning) {
          return const ScanningTokenScreen(
            scafoldTitle: "Consulta de saldo",
          );
        } else if (state is LoadingBalance) {
          return LoadingBalanceCheckWidget(
            token: state.token,
          );
        } else if (state is LoadedBalance) {
          if (widget.tokenCode == state.tokenCode && widget.tokenId == state.tokenId) {
            return BasicErrorScreen(
              title: "Consulta de saldo",
              error: "El token escaneado es el mismo que el anterior",
              errorButtonText: "Volver a escanear",
              onError: () {
                BlocProvider.of<BalanceCheckBloc>(context)
                    .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
              },
            );
          }

          return LoadedBalanceCheckWidget(
            firstTokenCode: widget.tokenCode,
            firstTokenId: widget.tokenId,
            secondTokenCode: state.tokenCode,
            secondTokenId: state.tokenId,
            balanceToTransfer: widget.balance,
            balance: state.balance,
            eventName: state.eventName,
            isAdmin: widget.isAdmin,
          );
        } else if (state is ScanningError) {
          return BasicErrorScreen(
            title: "Consulta de saldo",
            error: state.error,
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<BalanceCheckBloc>(context)
                  .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
            },
          );
        } else if (state is LoadingBalanceError) {
          return BasicErrorScreen(
            title: "Consulta de saldo",
            error: state.error,
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<BalanceCheckBloc>(context)
                  .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
            },
          );
        } else {
          return BasicErrorScreen(
            title: "Consulta de saldo",
            error: "Estado desconocido en BalanceCheckState",
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<BalanceCheckBloc>(context)
                  .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
            },
          );
        }
      },
    );
  }
}
