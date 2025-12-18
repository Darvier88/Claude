import 'package:flutter/material.dart';

class LoadingOrderWidget extends StatelessWidget {
  const LoadingOrderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Punto de venta"),
      ),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: Colors.grey,
            ),
            SizedBox(
              height: 20,
            ),
            Text(
              "Cargando punto de venta...",
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
