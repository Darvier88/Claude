import 'package:flutter/material.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/widgets/matrix_theater.dart';

class BuyNumberTicketsScreen extends StatefulWidget {
  final Event event;
  final Map<Ticket, int> toBuyTickets;
  final Duration duration;

  const BuyNumberTicketsScreen({
    super.key,
    required this.event,
    required this.toBuyTickets,
    required this.duration,
  });

  static Route<void> route(
      Event event, Map<Ticket, int> toBuyTickets, Duration duration) {
    return MaterialPageRoute<void>(
        builder: (_) => BuyNumberTicketsScreen(
              event: event,
              toBuyTickets: toBuyTickets,
              duration: duration,
            ));
  }

  @override
  State<BuyNumberTicketsScreen> createState() => _BuyNumberTicketsScreenState();
}

class _BuyNumberTicketsScreenState extends State<BuyNumberTicketsScreen> {
  double calculateHeight(int rows, int columns, double boxSize) {
    return (rows * boxSize);
  }

  @override
  Widget build(BuildContext context) {
    double boxSize = MediaQuery.of(context).size.width / 12;
    int maxSelection = widget.toBuyTickets.values.reduce((a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar asientos'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Center(
              child: Column(
                children: [
                  TweenAnimationBuilder<Duration>(
                    duration: widget.duration,
                    tween: Tween(begin: widget.duration, end: Duration.zero),
                    onEnd: () {
                      // Handle timer end
                    },
                    builder: (BuildContext context, Duration value, Widget? child) {
                      final minutes = value.inMinutes;
                      final seconds = value.inSeconds % 60;
                      return Text(
                        '$minutes:${seconds.toString().padLeft(2, '0')} restantes',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.event.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Asientos",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Align(
              alignment: Alignment.center,
              child: Text(
                "| Escenario |",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            SizedBox(
              height: calculateHeight(10, 10, boxSize),
              child: MatrixTheater(
                rows: 10,
                columns: 12,
                maxSelection: maxSelection,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Cancelar orden'),
                  content: const Text('¿Estás seguro de que deseas cancelar la orden?'),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('No'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.pop(context);
                      },
                      child: const Text('Sí'),
                    ),
                  ],
                );
              },
            );
          },
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 50),
          ),
          child: const Text("SALIR", style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
