import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/update_balance_bloc/bloc.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/update_balance_widgets/updating_deposit_widget.dart';
import 'package:token_app/screens/register_token/updated_balance.dart';
import 'package:token_app/screens/register_token/write_update_balance.dart';

class UpdateBalanceScreen extends StatefulWidget {
  final String attenderId;
  final String tokenCode;
  final String tokenId;
  final int tokensLeft;
  final double balance;
  const UpdateBalanceScreen({
    super.key,
    required this.attenderId,
    required this.tokenId,
    required this.tokenCode,
    required this.tokensLeft,
    required this.balance,
  });

  @override
  State<UpdateBalanceScreen> createState() => _UpdateBalanceScreenState();
}

class _UpdateBalanceScreenState extends State<UpdateBalanceScreen> {
  @override
  void initState() {
    BlocProvider.of<UpdateBalanceBloc>(context).add(const SetInitialState());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UpdateBalanceBloc, UpdateBalanceState>(
      builder: (context, state) {
        if (state is WrittingBalance) {
          return WriteUpdateBalanceScreen(
            attenderId: widget.attenderId,
            tokenId: widget.tokenId,
            tokenCode: widget.tokenCode,
            balance: widget.balance,
            tokensLeft: widget.tokensLeft,
          );
        } else if (state is UpdatingBalance) {
          return UpdatingBalanceScreen(
            token: widget.tokenCode,
          );
        } else if (state is UpdatedBalanceWhileRegister) {
          return UpdatedBalanceScreen(
            token: widget.tokenCode,
            tokensLeft: widget.tokensLeft,
            updatedBalance: state.balance,
            remainingBalance: state.remainingBalance,
            attenderId: state.attenderId,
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
