import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/check_payment/check_payment_bloc.dart';
import 'package:token_app/bloc/check_payment/check_payment_event.dart';
import 'package:token_app/bloc/check_payment/check_payment_state.dart';
import 'package:token_app/screens/main_page_screen.dart';
import 'package:token_app/widgets/button_widget.dart';

class CheckPrechargeScreen extends StatefulWidget {
  final String clientTransactionId;
  final String eventId;
  final String purchaseTicketId;
  final String amount;

  const CheckPrechargeScreen({
    super.key,
    required this.clientTransactionId,
    required this.eventId,
    required this.purchaseTicketId,
    required this.amount,
  });

  static Route<void> route(String clientTransactionId, String eventId,
      String purchaseTicketId, String amount) {
    return MaterialPageRoute<void>(
      builder: (_) => CheckPrechargeScreen(
        clientTransactionId: clientTransactionId,
        eventId: eventId,
        purchaseTicketId: purchaseTicketId,
        amount: amount,
      ),
    );
  }

  @override
  State<CheckPrechargeScreen> createState() => _CheckPrechargeScreenState();
}

class _CheckPrechargeScreenState extends State<CheckPrechargeScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<CheckPaymentBloc>(context).add(
      CreatePrechargeTransaction(
        paymentId: widget.clientTransactionId,
        purchaseTicketId: widget.purchaseTicketId,
        amount: widget.amount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Comprobación de pago'),
      ),
      body: BlocBuilder<CheckPaymentBloc, CheckPaymentState>(
        builder: (context, state) {
          if (state is CreatingTicket) {
            return Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is TicketCreated) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 200,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Pago aprobado',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: ButtonWidget(
                      text: "Regresar a la pantalla principal",
                      onPressed: () async {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const MainPageScreen()),
                          (route) => false,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          } else if (state is ErrorCreatingTicket) {
            return Center(
              child: Text('Error: ${state.message}'),
            );
          } else {
            return Container();
          }
        },
      ),
    );
  }
}
