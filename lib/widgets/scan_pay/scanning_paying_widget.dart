import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/models/order.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';

class ScanningPayingWidget extends StatefulWidget {
  final StoreOrder order;
  const ScanningPayingWidget({super.key, required this.order});

  @override
  State<ScanningPayingWidget> createState() => _ScanningPayingWidgetState();
}

class _ScanningPayingWidgetState extends State<ScanningPayingWidget> {
  @override
  Widget build(BuildContext context) {
    List<Product> productsList = widget.order.getProducts();

    return BasicScafold(
      title: "Cobro de orden",
      bottom: [
        ButtonWidget(
          text: "CANCELAR ORDEN",
          isBackButton: true,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ],
      children: [
        Text(
          "Acerca el token al lector",
          textAlign: TextAlign.center,
          style: StyleConstants.midRegularTS,
        ),
        const SizedBox(height: 20),
        const FaIcon(FontAwesomeIcons.nfcSymbol, size: 80),
        const SizedBox(height: 20),
        Text(
          "Valor por cobrar",
          textAlign: TextAlign.center,
          style: StyleConstants.midRegularTS,
        ),
        const SizedBox(height: 20),
        Text(
          "US\$${widget.order.getTotalProductPrice().toStringAsFixed(2)}",
          textAlign: TextAlign.center,
          style: StyleConstants.superNumberTS.copyWith(
            color: Theme.of(context).appBarTheme.backgroundColor,
          ),
        ),
        const SizedBox(height: 20),
        SingleChildScrollView(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: productsList.length,
            itemBuilder: (context, index) {
              Product product = productsList[index];
              int productCount = widget.order.getProductCount(product.id);
              if (productCount > 0) {
                return Text(
                  "${productCount}x ${product.description}",
                  textAlign: TextAlign.center,
                  style: StyleConstants.smallRegularTS,
                );
              }
              return Container();
            },
          ),
        ),
      ],
    );
  }
}
