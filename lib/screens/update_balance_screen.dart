import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/update_balance_bloc/bloc.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/update_balance_widgets/updated_balance_widget.dart';
import 'package:token_app/widgets/update_balance_widgets/updating_deposit_widget.dart';
import 'package:token_app/widgets/update_balance_widgets/write_deposit_widget.dart';

class UpdateBalanceScreen extends StatefulWidget {
  final String tokenCode;
  final String tokenId;
  final bool flag;
  final int tokensLeft;
  const UpdateBalanceScreen({
    super.key,
    required this.tokenId,
    required this.tokenCode,
    required this.tokensLeft,
    this.flag = false,
  });

  @override
  State<UpdateBalanceScreen> createState() => _UpdateBalanceScreenState();
}

class _UpdateBalanceScreenState extends State<UpdateBalanceScreen> {
  @override
  void initState() {
    if (!widget.flag) {
      BlocProvider.of<UpdateBalanceBloc>(context).add(const SetInitialState());
      super.initState();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UpdateBalanceBloc, UpdateBalanceState>(
      builder: (context, state) {
        if (state is WrittingBalance) {
          return WriteUpdateBalanceScreen(
            tokenId: widget.tokenId,
            tokenCode: widget.tokenCode,
          );
        } else if (state is UpdatingBalance) {
          return UpdatingBalanceScreen(
            token: widget.tokenCode,
          );
        } else if (state is UpdatingSuccess) {
          if (widget.flag) {
            return UpdatedBalanceScreen(
              token: widget.tokenCode,
              updatedBalance: state.balance,
              flag: true,
              tokensLeft: widget.tokensLeft,
              attenderId: state.userId,
            );
          } else {
            return UpdatedBalanceScreen(
              token: widget.tokenCode,
              updatedBalance: state.balance,
              tokensLeft: widget.tokensLeft,
              attenderId: state.userId,
            );
          }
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
