import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/widgets/button_widget.dart';

class ChargeSuccessWidget extends StatelessWidget {
  final String token;
  final double charge;
  final double balance;
  const ChargeSuccessWidget(
      {super.key,
      required this.token,
      required this.charge,
      required this.balance});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  const Text(
                    "Transacción efectuada con éxito",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 25,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  FaIcon(
                    FontAwesomeIcons.solidCircleCheck,
                    size: 120,
                    color: AppColor.secondaryColor(),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Se debitaron del token $token",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "\$ ${charge.toString()}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColor.salesColor(),
                        fontSize: 40,
                        fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    "Saldo restante",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 25,
                    ),
                  ),
                  Text(
                    "\$ ${balance.toString()}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColor.salesColor(),
                        fontSize: 40,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: ButtonWidget(
                    text: "VOLVER",
                    isBackButton: true,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
