import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:token_app/bloc/create_order/bloc.dart';
import 'package:token_app/models/order.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class PaidSuccessWidget extends StatelessWidget {
  final String token;
  final StoreOrder order;
  final double finalPrice;
  final double balance;
  const PaidSuccessWidget(
      {super.key,
      required this.token,
      required this.order,
      required this.finalPrice,
      required this.balance});

  @override
  Widget build(BuildContext context) {
    return BasicScafold(
        title: "Cobro de orden",
        canPop: false,
        automaticallyImplyLeading: false,
        bottom: [
          ButtonWidget(
            text: "CREAR NUEVA ORDEN",
            onPressed: () {
              BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
              Navigator.of(context).pop();
            },
          ),
        ],
        children: [
          Text("Transacción efectuada con éxito",
              textAlign: TextAlign.center, style: StyleConstants.midBoldTS),
          const SizedBox(
            height: 25,
          ),
          FaIcon(
            FontAwesomeIcons.solidCircleCheck,
            size: 120,
            color: AppColor.secondaryColor(),
          ),
          const SizedBox(
            height: 25,
          ),
          Text(
            "Se debitó del token",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text(
            token,
            textAlign: TextAlign.center,
            style: StyleConstants.midRegularTS,
          ),
          Text("US\$${finalPrice.toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: StyleConstants.superNumberTS.copyWith(
                  color: Theme.of(context).appBarTheme.backgroundColor)),
          Text(
            "Saldo disponible",
            textAlign: TextAlign.center,
            style: StyleConstants.midBoldTS,
          ),
          Text("US\$${balance.toStringAsFixed(2)}",
              textAlign: TextAlign.center,
              style: StyleConstants.semiSuperNumberTS.copyWith(
                  color: Theme.of(context).appBarTheme.backgroundColor)),
        ]);
  }
}
