import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/scan_pay/bloc.dart';
import 'package:token_app/models/order.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_loading_screen.dart';
import 'package:token_app/widgets/scan_pay/paid_success_widget.dart';
import 'package:token_app/widgets/scan_pay/paying_order_widget.dart';
import 'package:token_app/widgets/scan_pay/scanning_paying_widget.dart';

class ScanAndPayScreen extends StatefulWidget {
  final StoreOrder order;
  const ScanAndPayScreen({super.key, required this.order});

  @override
  State<ScanAndPayScreen> createState() => _ScanAndPayScreenState();
}

class _ScanAndPayScreenState extends State<ScanAndPayScreen> {
  @override
  void initState() {
    BlocProvider.of<ScanPayBloc>(context).add(ScanAndPayToken(widget.order));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<ScanPayBloc, ScanPayState>(
        builder: (context, state) {
          if (state is Initial) {
            return const BasicLoadingScreen(
                message: "Estado por defecto ScanPayState");
          } else if (state is Scanning) {
            return ScanningPayingWidget(order: state.order);
          } else if (state is Paying) {
            return PayingOrderWidget(token: state.tokenCode);
          } else if (state is PaidSuccess) {
            return PaidSuccessWidget(
              token: state.tokenCode,
              order: state.order,
              finalPrice: state.finalPrice,
              balance: state.balance,
            );
          } else if (state is PaidError) {
            return BasicErrorScreen(
              error: state.error,
              title: "Punto de venta",
              errorButtonText: "Reintentar",
              onError: () {
                BlocProvider.of<ScanPayBloc>(context)
                    .add(ScanAndPayToken(widget.order));
              },
            );
          } else if (state is ScanningError) {
            return BasicErrorScreen(
              error: state.error,
              title: "Punto de venta",
              errorButtonText: "Reintentar",
              onError: () {
                BlocProvider.of<ScanPayBloc>(context)
                    .add(ScanAndPayToken(widget.order));
              },
            );
          } else {
            return BasicErrorScreen(
              error:
                  "Error: Estado desconocido en ScanPayState ${state.toString()}",
              title: "Punto de venta",
              errorButtonText: "Reintentar",
              onError: () {
                BlocProvider.of<ScanPayBloc>(context)
                    .add(ScanAndPayToken(widget.order));
              },
            );
          }
        },
      ),
    );
  }
}
