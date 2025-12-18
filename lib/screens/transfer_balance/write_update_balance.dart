import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:token_app/providers/event_provider.dart';
import 'package:token_app/screens/transfer_balance/balance_check_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/styles/themes/theme_provider.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class WriteUpdateBalanceScreen extends StatefulWidget {
  final double balance;
  final String tokenId;
  final String tokenCode;

  const WriteUpdateBalanceScreen({
    super.key,
    required this.balance,
    required this.tokenId,
    required this.tokenCode,
  });

  @override
  State<WriteUpdateBalanceScreen> createState() => _WriteUpdateBalanceScreenState();
}

class _WriteUpdateBalanceScreenState extends State<WriteUpdateBalanceScreen> {
  final TextEditingController depositController = TextEditingController();
  String paymentMethod = "credit_card";
  String? errorMessage;

  @override
  void initState() {
    super.initState();
  }

  double get remainingBalance {
    final amount = double.tryParse(depositController.text.trim()) ?? 0.0;
    return widget.balance - amount;
  }

  void _onConfirm() {
    final text = depositController.text.trim();
    final double? amount = double.tryParse(text);

    if (amount == null || amount <= 0) {
      setState(() {
        errorMessage = "Ingrese un valor válido.";
      });
      return;
    }

    if (amount > widget.balance) {
      setState(() {
        errorMessage = "El valor excede el saldo disponible.";
      });
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (context) => BalanceCheckScreen(
                isAdmin: true,
                tokenCode: widget.tokenCode,
                balance: amount,
                tokenId: widget.tokenId,
              )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).currentTheme;
    final event = Provider.of<EventProvider>(context, listen: false).event;

    return BasicScafold(
      title: "Cargar Saldo",
      resizeToAvoidBottomInset: false,
      bottom: [
        ButtonWidget(
          text: "CONTINUAR",
          onPressed: (depositController.text.isNotEmpty) ? _onConfirm : null,
        ),
      ],
      children: [
        Text("Token detectado",
            textAlign: TextAlign.center, style: StyleConstants.midBoldTS),
        Text(widget.tokenCode,
            textAlign: TextAlign.center, style: StyleConstants.midRegularTS),
        const SizedBox(height: 25),
        (widget.balance > 0)
            ? _buildDepositInput(theme)
            : Text(
                'Saldo insuficiente',
                textAlign: TextAlign.center,
                style: StyleConstants.midRegularTS,
              ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            "Saldo restante: \$${remainingBalance.toStringAsFixed(2)}",
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS.copyWith(
              color: remainingBalance < 0 ? Colors.red : null,
            ),
          ),
        ),
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(errorMessage!, style: const TextStyle(color: Colors.red)),
          ),
        const SizedBox(height: 25),
        Text("Evento registrado",
            textAlign: TextAlign.center, style: StyleConstants.midBoldTS),
        Text(event?.name ?? "",
            textAlign: TextAlign.center, style: StyleConstants.midRegularTS),
      ],
    );
  }

  Widget _buildDepositInput(ThemeData theme) {
    final primaryColor = theme.primaryColor;

    return Container(
      width: 220,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)),
      child: TextField(
        key: const Key('deposit_textField'),
        controller: depositController,
        autofocus: true,
        textAlign: TextAlign.center,
        scrollPadding: EdgeInsets.zero,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        ],
        style: StyleConstants.superNumberTS.copyWith(color: primaryColor),
        decoration: InputDecoration(
          prefix: const Text("US\$ "),
          prefixStyle: StyleConstants.semiSuperNumberTS
              .copyWith(fontSize: 20, color: primaryColor),
          border: InputBorder.none,
          hintText: "__.__",
          hintStyle: StyleConstants.superNumberTS,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (_) {
          setState(() {
            errorMessage = null;
          });
        },
      ),
    );
  }
}
