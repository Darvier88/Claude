import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/register_token/bloc.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/register_widgets/registered_token_widget.dart';
import 'package:token_app/widgets/register_widgets/registering_token_widget.dart';
import 'package:token_app/widgets/scanning_widgets/scanning_token_widget.dart';

class RegisterTokenMainScreen extends StatefulWidget {
  final bool flag;
  final String balance;
  final String attenderId;
  final int tokenLeft;
  const RegisterTokenMainScreen(
      {super.key,
      required this.flag,
      this.balance = "",
      this.attenderId = "",
      this.tokenLeft = 1});

  @override
  State<RegisterTokenMainScreen> createState() => _RegisterTokenMainScreenState();
}

class _RegisterTokenMainScreenState extends State<RegisterTokenMainScreen>
    with AutomaticKeepAliveClientMixin<RegisterTokenMainScreen> {
  late int tokensForRegister;

  @override
  bool get wantKeepAlive => true;
  @override
  void initState() {
    BlocProvider.of<RegisterTokenBloc>(context).add(ScanToken(widget.attenderId));
    tokensForRegister = widget.tokenLeft - 1;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<RegisterTokenBloc, RegisterTokenState>(
      builder: (context, state) {
        if (state is Scanning) {
          return const ScanningTokenScreen(
            scafoldTitle: "Registro de token",
          );
        } else if (state is Registering) {
          return RegisteringTokenScreen(token: state.token);
        } else if (state is Registered) {
          if (widget.flag) {
            return RegisteredTokenScreen(
              flag: true,
              tokenId: state.tokenId,
              tokenCode: state.token,
              balance: widget.balance,
              tokensLeft: tokensForRegister,
            );
          } else {
            return RegisteredTokenScreen(
              tokenId: state.tokenId,
              tokenCode: state.token,
              flag: false,
              tokensLeft: tokensForRegister,
            );
          }
        } else if (state is ScanningError) {
          return BasicErrorScreen(
            title: "Registro de token",
            error: state.error,
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<RegisterTokenBloc>(context)
                  .add(ScanToken(widget.attenderId));
            },
          );
        } else if (state is RegisteringError) {
          return BasicErrorScreen(
            title: "Registro de token",
            error: state.error,
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<RegisterTokenBloc>(context)
                  .add(ScanToken(widget.attenderId));
            },
          );
        } else {
          return BasicErrorScreen(
            title: "Registro de token",
            error: "Estado desconocido en RegisterTokenState",
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<RegisterTokenBloc>(context)
                  .add(ScanToken(widget.attenderId));
            },
          );
        }
      },
    );
  }
}
