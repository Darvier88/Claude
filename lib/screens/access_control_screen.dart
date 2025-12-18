import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/balance_check/bloc.dart';
import 'package:token_app/widgets/admin_access_control/loaded_access_control.dart';
import 'package:token_app/widgets/admin_access_control/loading_access_control.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/scanning_widgets/scanning_token_widget.dart';

class AccessControlScreen extends StatefulWidget {
  final bool isAdmin;
  const AccessControlScreen({super.key, required this.isAdmin});

  @override
  State<AccessControlScreen> createState() => _AccessControlScreenState();
}

class _AccessControlScreenState extends State<AccessControlScreen>
    with AutomaticKeepAliveClientMixin<AccessControlScreen> {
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
            scafoldTitle: "Control de acceso",
          );
        } else if (state is LoadingBalance) {
          return LoadingAccessControlWidget(
            token: state.token,
          );
        } else if (state is LoadedBalance) {
          return LoadedAccessControlWidget(
            tokenId: state.tokenId,
            tokenCode: state.tokenCode,
            eventName: state.eventName,
          );
        } else if (state is ScanningError) {
          return BasicErrorScreen(
            title: "Control de acceso",
            error: state.error,
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<BalanceCheckBloc>(context)
                  .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
            },
          );
        } else if (state is LoadingBalanceError) {
          return BasicErrorScreen(
            title: "Control de acceso",
            error: state.error,
            errorButtonText: "Volver a escanear",
            onError: () {
              BlocProvider.of<BalanceCheckBloc>(context)
                  .add(ScanToken(widget.isAdmin ? "admin" : "sales"));
            },
          );
        } else {
          return BasicErrorScreen(
            title: "Control de acceso",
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
