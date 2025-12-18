import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/balance_check/bloc.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class LoadedAccessControlWidget extends StatefulWidget {
  final String tokenCode;
  final String tokenId;
  final String eventName;

  const LoadedAccessControlWidget({
    super.key,
    required this.tokenId,
    required this.tokenCode,
    required this.eventName,
  });

  @override
  State<LoadedAccessControlWidget> createState() =>
      _LoadedAccessControlWidgetState();
}

class _LoadedAccessControlWidgetState extends State<LoadedAccessControlWidget> {
  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Control de acceso",
        canPop: true,
        automaticallyImplyLeading: false,
        bottom: [
          ButtonWidget(
            text: "VOLVER",
            isBackButton: true,
            onPressed: () {
              BlocProvider.of<BalanceCheckBloc>(context)
                  .add(const ScanToken("admin"));
            },
          ),
        ],
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: AppColor.secondaryColor(),
            size: 120,
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            "El token",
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
            "Se encuentra registrado en este evento",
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
