import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:nanoid/nanoid.dart';
import 'package:token_app/bloc/payment_url/payment_url_bloc.dart';
import 'package:token_app/bloc/payment_url/payment_url_event.dart';
import 'package:token_app/bloc/payment_url/payment_url_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/payment_screens/payment_confirmation.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';

enum PaymentType { precharge, recharge, ticketPurchase }

class PaymentRenderScreen extends StatefulWidget {
  final String amount;
  final String clientTransactionId;
  final PaymentType paymentType;
  final String? purchaseTicketId;
  final String? tokenId;
  final Map<Ticket, int>? toBuyTickets;
  final String? observation;

  const PaymentRenderScreen({
    super.key,
    required this.amount,
    required this.clientTransactionId,
    required this.paymentType,
    this.purchaseTicketId,
    this.toBuyTickets,
    this.tokenId,
    this.observation,
  });

  factory PaymentRenderScreen.precharge({
    required String amount,
    required String purchaseTicketId,
  }) {
    return PaymentRenderScreen(
      amount: amount,
      clientTransactionId: nanoid(15),
      paymentType: PaymentType.precharge,
      purchaseTicketId: purchaseTicketId,
    );
  }

  factory PaymentRenderScreen.recharge({
    required String amount,
    required String tokenId,
  }) {
    return PaymentRenderScreen(
      amount: amount,
      clientTransactionId: nanoid(15),
      paymentType: PaymentType.recharge,
      tokenId: tokenId,
    );
  }

  factory PaymentRenderScreen.ticketPurchase({
    required String amount,
    required Map<Ticket, int> toBuyTickets,
    String? observation,
  }) {
    return PaymentRenderScreen(
      amount: amount,
      clientTransactionId: nanoid(15),
      paymentType: PaymentType.ticketPurchase,
      toBuyTickets: toBuyTickets,
      observation: observation,
    );
  }

  @override
  State<PaymentRenderScreen> createState() => _PaymentRenderScreenState();
}

class _PaymentRenderScreenState extends State<PaymentRenderScreen> {
  bool _isLoadingPage = true;

  @override
  void initState() {
    super.initState();
    BlocProvider.of<PaymentUrlBloc>(context).add(
      GetPaymentUrl(
        widget.amount,
        widget.clientTransactionId,
        widget.toBuyTickets ?? {},
        widget.observation ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) => _handleBackNavigation(didPop),
      child: Scaffold(
        appBar: AppBar(title: const Text('Plataforma de Pago')),
        body: BlocBuilder<PaymentUrlBloc, PaymentUrlState>(
          builder: (context, state) {
            if (state is GettingPaymentUrl) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ErrorGettingPaymentUrl) {
              return BasicErrorScreen(error: state.message);
            }
            if (state is GettedPaymentUrl) {
              return Stack(
                children: [
                  InAppWebView(
                    initialUrlRequest: URLRequest(url: WebUri(state.url)),
                    onLoadStart: (controller, url) {
                      setState(() {
                        _isLoadingPage = true;
                      });
                    },
                    onLoadStop: (controller, url) {
                      setState(() {
                        _isLoadingPage = false;
                      });
                    },
                    shouldOverrideUrlLoading: (controller, navigationAction) async {
                      final url = navigationAction.request.url.toString();

                      if (url.contains('PayPhone/Cancelled') ||
                          url.contains('Home/Expired')) {
                        Navigator.of(context).pop();
                        return NavigationActionPolicy.CANCEL;
                      } else if (url.contains('Direct/Result')) {
                        _navigateToConfirmationScreen();
                        return NavigationActionPolicy.CANCEL;
                      } else {
                        return NavigationActionPolicy.ALLOW;
                      }
                    },
                  ),
                  if (_isLoadingPage) const Center(child: CircularProgressIndicator()),
                ],
              );
            }
            return BasicErrorScreen(error: "Error desconocido");
          },
        ),
      ),
    );
  }

  Future<void> _handleBackNavigation(bool didPop) async {
    if (didPop) return;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Cancelar orden'),
            content: const Text('¿Estás seguro de que deseas cancelar la orden?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Sí'),
              ),
            ],
          ),
    );

    if (shouldPop == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _navigateToConfirmationScreen() {
    final route =
        widget.paymentType == PaymentType.precharge
            ? MaterialPageRoute(
              builder:
                  (context) => PaymentConfirmationScreen.precharge(
                    clientTransactionId: widget.clientTransactionId,
                    purchaseTicketId: widget.purchaseTicketId!,
                    amount: widget.amount,
                  ),
            )
            : widget.paymentType == PaymentType.recharge
            ? MaterialPageRoute(
              builder:
                  (context) => PaymentConfirmationScreen.recharge(
                    clientTransactionId: widget.clientTransactionId,
                    tokenId: widget.tokenId!,
                    amount: widget.amount,
                  ),
            )
            : MaterialPageRoute(
              builder:
                  (context) => PaymentConfirmationScreen.ticketPurchase(
                    clientTransactionId: widget.clientTransactionId,
                    toBuyTickets: widget.toBuyTickets!,
                    observation: widget.observation,
                  ),
            );

    Navigator.of(context).push(route);
  }
}
