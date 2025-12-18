import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/create_order/bloc.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/image.dart';

class ProductCardWidget extends StatefulWidget {
  final Product product;
  final int count;
  const ProductCardWidget({super.key, required this.product, required this.count});

  @override
  State<ProductCardWidget> createState() => _ProductCardWidgetState();
}

class _ProductCardWidgetState extends State<ProductCardWidget> {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.black12),
        borderRadius: BorderRadius.circular(5.0), //<-- SEE HERE
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              widget.product.description,
              style: StyleConstants.smallBoldTS,
              textAlign: TextAlign.center,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: UniversalImageWidget(imageSource: widget.product.pathToImage),
              ),
            ),
            Text(
              "US\$ ${widget.product.price.toStringAsFixed(2)}",
              style: StyleConstants.smallBoldTS,
            ),
            const SizedBox(height: 10),
            ProductCounter(idProduct: widget.product.id, initialCount: widget.count),
          ],
        ),
      ),
    );
  }
}

class ProductCounter extends StatefulWidget {
  final String idProduct;
  final int initialCount;
  const ProductCounter({super.key, required this.idProduct, required this.initialCount});

  @override
  State<ProductCounter> createState() => _ProductCounterState();
}

class _ProductCounterState extends State<ProductCounter> {
  int _counter = 0;
  @override
  void initState() {
    _counter = widget.initialCount;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CounterSign(
          text: "-",
          onTap: () {
            if (_counter - 1 >= 0) {
              setState(() {
                _counter -= 1;
                BlocProvider.of<CreateOrderBloc>(
                  context,
                ).add(DeleteProduct(widget.idProduct));
              });
            }
          },
        ),
        const SizedBox(width: 10),
        Text("$_counter", style: StyleConstants.midBoldTS),
        const SizedBox(width: 10),
        CounterSign(
          text: "+",
          onTap: () {
            setState(() {
              _counter += 1;
              BlocProvider.of<CreateOrderBloc>(context).add(AddProduct(widget.idProduct));
            });
          },
        ),
      ],
    );
  }
}

class CounterSign extends StatelessWidget {
  final VoidCallback onTap;
  final String text;
  const CounterSign({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap();
      },
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey, width: 0.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.grey,
              offset: Offset(0.0, 0.1), //(x,y)
              blurRadius: 1,
            ),
          ],
        ),
        child: Text(text, textAlign: TextAlign.center, style: StyleConstants.midBoldTS),
      ),
    );
  }
}
