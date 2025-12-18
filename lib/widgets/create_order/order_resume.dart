import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/create_order/bloc.dart';
import 'package:token_app/models/order.dart';
import 'package:token_app/screens/scan_and_pay_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/button_widget.dart';

class OrderResume extends StatelessWidget {
  final StoreOrder order;
  const OrderResume({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.black12, width: 0.5))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 5,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${order.getTotalProductCount()} ${(order.getTotalProductCount() > 1) ? "productos" : "producto"}",
                style: StyleConstants.midRegularTS,
              ),
              Text(
                "US\$ ${order.getTotalProductPrice().toStringAsFixed(2)}",
                style: StyleConstants.midBoldTS,
              ),
            ],
          ),
          const SizedBox(
            height: 5,
          ),
          ButtonWidget(
            text: "Vaciar orden",
            isBackButton: true,
            onPressed: () {
              BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
            },
          ),
          ButtonWidget(
            text: "COBRAR",
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => ScanAndPayScreen(order: order),
              ));
            },
          ),
        ],
      ),
    );
  }
}
