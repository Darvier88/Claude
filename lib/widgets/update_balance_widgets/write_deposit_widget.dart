import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:token_app/bloc/register_token/bloc.dart';
import 'package:token_app/bloc/update_balance_bloc/bloc.dart';
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/styles/themes/theme_provider.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class WriteUpdateBalanceScreen extends StatefulWidget {
  final String tokenCode;
  final String tokenId;
  const WriteUpdateBalanceScreen(
      {super.key, required this.tokenId, required this.tokenCode});

  @override
  State<WriteUpdateBalanceScreen> createState() => _WriteUpdateBalanceScreenState();
}

class _WriteUpdateBalanceScreenState extends State<WriteUpdateBalanceScreen> {
  final depositController = TextEditingController();
  String paymentMethod = "cash";
  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Cargar Saldo",
        resizeToAvoidBottomInset: false,
        // () {
        //       if (depositController.text != "") {
        //         print(double.parse(depositController.text));
        //         BlocProvider.of<UpdateBalanceBloc>(context).add(UpdateBalance(
        //             widget.tokenId,
        //             widget.tokenCode,
        //             double.parse(depositController.text)));
        //       }
        //     },
        bottom: [
          ButtonWidget(
            text: "CONFIRMAR",
            onPressed: (depositController.text != "")
                ? () {
                    if (depositController.text != "") {
                      BlocProvider.of<UpdateBalanceBloc>(context).add(UpdateBalance(
                          widget.tokenId,
                          widget.tokenCode,
                          double.parse(depositController.text),
                          paymentMethod));
                    }
                  }
                : null,
          ),
          ButtonWidget(
            text: "VOLVER",
            isBackButton: true,
            onPressed: () {
              BlocProvider.of<RegisterTokenBloc>(context).add(const ScanToken("admin"));
              Navigator.of(context).pop();
            },
          ),
        ],
        children: [
          Text(
            "Token detectado",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            widget.tokenCode,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          const SizedBox(
            height: 25,
          ),
          Container(
            width: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              // color: Colors.grey[200],
            ),
            padding: const EdgeInsets.all(0),
            child: TextField(
              autofocus: true,
              scrollPadding: const EdgeInsets.all(0),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true, signed: false),
              controller: depositController,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              key: const Key('deposit_textField'),
              textAlign: TextAlign.center,
              style: StyleConstants.superNumberTS.copyWith(
                  color: Provider.of<ThemeProvider>(context).currentTheme.primaryColor),
              decoration: InputDecoration(
                prefix: const Text("US\$ "),
                prefixStyle: StyleConstants.semiSuperNumberTS.copyWith(
                    fontSize: 20,
                    color: Provider.of<ThemeProvider>(context).currentTheme.primaryColor),
                border: InputBorder.none,
                hintStyle: StyleConstants.superNumberTS,
                alignLabelWithHint: true,
                hintText: "__.__",
                contentPadding: EdgeInsets.zero,
              ),
              // style: GoogleFonts.lato(),
              onChanged: (value) {
                setState(() {
                  // depositController.text = "\$${depositController.text}";
                });
              },
            ),
          ),
          const SizedBox(
            height: 25,
          ),
          PayMethodSelector(
            onChanged: (method) {
              setState(() {
                paymentMethod = method;
              });
            },
          ),
          const SizedBox(
            height: 25,
          ),
          Text(
            "Evento registrado",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            Provider.of<EventProvider>(context, listen: false).event != null
                ? Provider.of<EventProvider>(context, listen: false).event!.name
                : "",
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          )
        ]);
  }
}

typedef OnChangeMethod = void Function(String);

class PayMethodSelector extends StatefulWidget {
  final OnChangeMethod onChanged;
  const PayMethodSelector({super.key, required this.onChanged});

  @override
  State<PayMethodSelector> createState() => _PayMethodSelectorState();
}

class _PayMethodSelectorState extends State<PayMethodSelector> {
  String selectedMethod = "cash";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedMethod = "cash";
                  widget.onChanged(selectedMethod);
                });
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 40,
                color: selectedMethod == "cash"
                    ? Provider.of<ThemeProvider>(context).currentTheme.primaryColor
                    : null,
                child: Center(
                    child: Text(
                  "Efectivo",
                  textAlign: TextAlign.center,
                  style: StyleConstants.midBoldTS
                      .copyWith(color: selectedMethod == "cash" ? Colors.white : null),
                )),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedMethod = "credit_card";
                  widget.onChanged(selectedMethod);
                });
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                color: selectedMethod == "credit_card"
                    ? Provider.of<ThemeProvider>(context).currentTheme.primaryColor
                    : null,
                height: 40,
                child: Center(
                  child: Text(
                    "Tarjeta",
                    textAlign: TextAlign.center,
                    style: StyleConstants.midBoldTS.copyWith(
                        color: selectedMethod == "credit_card" ? Colors.white : null),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
