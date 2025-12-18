import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/update_balance_bloc/bloc.dart';
import 'package:token_app/screens/transfer_balance/updated_balance_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/update_balance_widgets/updating_deposit_widget.dart';

class UpdateBalanceScreen extends StatefulWidget {
  final String firstTokenId;
  final String firstTokenCode;
  final String secondTokenId;
  final String secondTokenCode;
  final double balanceToTransfer;
  const UpdateBalanceScreen({
    super.key,
    required this.firstTokenId,
    required this.firstTokenCode,
    required this.secondTokenId,
    required this.secondTokenCode,
    required this.balanceToTransfer,
  });

  @override
  State<UpdateBalanceScreen> createState() => _UpdateBalanceScreenState();
}

class _UpdateBalanceScreenState extends State<UpdateBalanceScreen> {
  @override
  void initState() {
    BlocProvider.of<UpdateBalanceBloc>(context).add(TransferBalance(
      widget.firstTokenId,
      widget.firstTokenCode,
      widget.secondTokenId,
      widget.secondTokenCode,
      widget.balanceToTransfer,
    ));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UpdateBalanceBloc, UpdateBalanceState>(
      builder: (context, state) {
        if (state is WrittingBalance) {
          return UpdatingBalanceScreen(
            token: widget.secondTokenCode,
          );
        } else if (state is UpdatingBalance) {
          return UpdatingBalanceScreen(
            token: widget.secondTokenCode,
          );
        } else if (state is TransferBalanceSuccess) {
          return UpdatedBalanceScreen(
            firstTokenCode: state.tokenCode1,
            firstTokenBalance: state.balance1,
            secondTokenCode: state.tokenCode2,
            secondTokenId: state.balance2,
          );
        } else if (state is UpdatingError) {
          return BasicErrorScreen(
            title: "Cargar saldo",
            error: state.error,
            errorButtonText: "Volver a intentar",
            onError: () {
              BlocProvider.of<UpdateBalanceBloc>(context).add(const SetInitialState());
            },
          );
        } else {
          return BasicErrorScreen(
            title: "Cargar saldo",
            error: "Estado desconocido en UpdateBalanceState",
            errorButtonText: "Volver a intentar",
            onError: () {
              BlocProvider.of<UpdateBalanceBloc>(context).add(const SetInitialState());
            },
          );
        }
      },
    );
  }
}
