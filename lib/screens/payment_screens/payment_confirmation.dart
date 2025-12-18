import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/check_payment/check_payment_bloc.dart';
import 'package:token_app/bloc/check_payment/check_payment_event.dart';
import 'package:token_app/bloc/check_payment/check_payment_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/screens/main_page_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/button_widget.dart';

enum PaymentConfirmationType { precharge, recharge, ticketPurchase }

class PaymentConfirmationScreen extends StatefulWidget {
  final PaymentConfirmationType type;
  final String? clientTransactionId;
  final String? purchaseTicketId;
  final String? tokenId;
  final String? amount;
  final Map<Ticket, int>? toBuyTickets;
  final String? observation;

  const PaymentConfirmationScreen._({
    required this.type,
    this.clientTransactionId,
    this.purchaseTicketId,
    this.tokenId,
    this.amount,
    this.toBuyTickets,
    this.observation,
  });

  factory PaymentConfirmationScreen.precharge({
    required String clientTransactionId,
    required String purchaseTicketId,
    required String amount,
  }) {
    return PaymentConfirmationScreen._(
      type: PaymentConfirmationType.precharge,
      clientTransactionId: clientTransactionId,
      purchaseTicketId: purchaseTicketId,
      amount: amount,
    );
  }

  factory PaymentConfirmationScreen.recharge({
    required String clientTransactionId,
    required String tokenId,
    required String amount,
  }) {
    return PaymentConfirmationScreen._(
      type: PaymentConfirmationType.recharge,
      clientTransactionId: clientTransactionId,
      tokenId: tokenId,
      amount: amount,
    );
  }

  factory PaymentConfirmationScreen.ticketPurchase({
    String? clientTransactionId,
    required Map<Ticket, int> toBuyTickets,
    String? observation,
  }) {
    return PaymentConfirmationScreen._(
      type: PaymentConfirmationType.ticketPurchase,
      clientTransactionId: clientTransactionId,
      toBuyTickets: toBuyTickets,
      observation: observation,
    );
  }

  static Route<void> routeForPrecharge(
    String clientTransactionId,
    String purchaseTicketId,
    String amount,
  ) {
    return MaterialPageRoute(
      builder:
          (_) => PaymentConfirmationScreen.precharge(
            clientTransactionId: clientTransactionId,
            purchaseTicketId: purchaseTicketId,
            amount: amount,
          ),
    );
  }

  static Route<void> routeForRecharge({
    required String clientTransactionId,
    required String tokenId,
    required String amount,
  }) {
    return MaterialPageRoute(
      builder:
          (_) => PaymentConfirmationScreen.recharge(
            clientTransactionId: clientTransactionId,
            tokenId: tokenId,
            amount: amount,
          ),
    );
  }

  static Route<void> routeForTicketPurchase({
    String? clientTransactionId,
    required Map<Ticket, int> toBuyTickets,
    String? observation,
  }) {
    return MaterialPageRoute(
      builder:
          (_) => PaymentConfirmationScreen.ticketPurchase(
            clientTransactionId: clientTransactionId,
            toBuyTickets: toBuyTickets,
            observation: observation,
          ),
    );
  }

  @override
  State<PaymentConfirmationScreen> createState() => _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState extends State<PaymentConfirmationScreen> {
  @override
  void initState() {
    super.initState();
    _initPaymentConfirmation();
  }

  void _initPaymentConfirmation() {
    final bloc = context.read<CheckPaymentBloc>();

    if (widget.type == PaymentConfirmationType.precharge) {
      bloc.add(
        CreatePrechargeTransaction(
          paymentId: widget.clientTransactionId!,
          purchaseTicketId: widget.purchaseTicketId!,
          amount: widget.amount!,
        ),
      );
    } else if (widget.type == PaymentConfirmationType.recharge) {
      bloc.add(
        CreateAttenderRecharge(
          paymentId: widget.clientTransactionId!,
          tokenId: widget.tokenId!,
          amount: widget.amount!,
        ),
      );
    } else {
      if (widget.clientTransactionId?.isNotEmpty ?? false) {
        bloc.add(
          CreateTicketWithPayment(
            paymentId: widget.clientTransactionId!,
            toBuyTickets: widget.toBuyTickets!,
            observation: widget.observation,
          ),
        );
      } else {
        bloc.add(
          CreateTicketWithoutPayment(
            toBuyTickets: widget.toBuyTickets!,
            observation: widget.observation,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) => _handleBackNavigation(didPop),
      child: Scaffold(
        appBar: AppBar(title: Text(_getAppBarTitle())),
        body: BlocBuilder<CheckPaymentBloc, CheckPaymentState>(
          builder: (context, state) {
            if (state is CreatingTicket) {
              return _buildLoadingState();
            }

            if (state is PaymentPending) {
              return _buildPendingState();
            }

            if (state is TicketCreated) {
              return _buildSuccessState();
            }

            if (state is TicketCreatedEmailFailed) {
              return _buildPartialSuccessState(state.message);
            }

            if (state is ErrorCreatingTicket) {
              return _buildErrorState();
            }

            if (state is PayphoneTransactionCreationError) {
              return _buildSupportErrorState();
            }

            return _buildLoadingState();
          },
        ),
      ),
    );
  }

  Widget _buildPartialSuccessState(String message) {
    return _buildPageLayout(
      card: _buildPartialSuccessCard(message),
      gradientColors: [const Color(0xFFFFFBE5), Colors.white],
    );
  }

  Widget _buildPartialSuccessCard(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withAlpha(51),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(51),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_unread_outlined,
              color: Colors.orange.shade700,
              size: 80,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Compra Exitosa',
            style: StyleConstants.semiSuperNumberBlackTS.copyWith(
              color: Colors.orange.shade800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: StyleConstants.midRegularTS.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getAppBarTitle() {
    switch (widget.type) {
      case PaymentConfirmationType.precharge:
        return 'Confirmación de Precarga';
      case PaymentConfirmationType.recharge:
        return 'Confirmación de Recarga';
      case PaymentConfirmationType.ticketPurchase:
        return 'Confirmación de Compra';
    }
  }

  Widget _buildPageLayout({required Widget card, required List<Color> gradientColors}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              card,
              const SizedBox(height: 24),
              _buildTransactionInfo(),
              const SizedBox(height: 32),
              _buildActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFF5F7FA)],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(26),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Color(0xFF0051D2),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(_getLoadingTitle(), style: StyleConstants.midBoldBlackTS),
                    const SizedBox(height: 8),
                    Text(
                      'Por favor espere mientras procesamos su solicitud',
                      style: StyleConstants.extraMidRegularTS,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildTransactionInfo(),
            ],
          ),
        ),
      ),
    );
  }

  String _getLoadingTitle() {
    switch (widget.type) {
      case PaymentConfirmationType.precharge:
        return 'Procesando precarga...';
      case PaymentConfirmationType.recharge:
        return 'Procesando recarga...';
      case PaymentConfirmationType.ticketPurchase:
        return 'Procesando compra...';
    }
  }

  Widget _buildSuccessState() {
    return _buildPageLayout(
      card: _buildSuccessCard(),
      gradientColors: [const Color(0xFFF0F9FF), Colors.white],
    );
  }

  Widget _buildSuccessCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withAlpha(26),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: Colors.green, size: 80),
          ),
          const SizedBox(height: 24),
          Text(
            '¡Operación Exitosa!',
            style: StyleConstants.semiSuperNumberBlackTS.copyWith(
              color: Colors.green.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _getStandardSuccessMessage(),
            style: StyleConstants.midRegularTS.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getStandardSuccessMessage() {
    switch (widget.type) {
      case PaymentConfirmationType.precharge:
        return 'Su precarga ha sido procesada correctamente.';
      case PaymentConfirmationType.recharge:
        return 'Su recarga ha sido procesada correctamente.';
      case PaymentConfirmationType.ticketPurchase:
        return 'Pago confirmado con éxito y tickets creados.';
    }
  }

  Widget _buildPendingState() {
    return _buildPageLayout(
      card: _buildPendingCard(),
      gradientColors: [const Color(0xFFFFFBE5), Colors.white],
    );
  }

  Widget _buildPendingCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.yellow.withAlpha(51),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.yellow.withAlpha(51),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.watch_later_outlined,
              color: Colors.yellow.shade700,
              size: 80,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pago en Proceso',
            style: StyleConstants.semiSuperNumberBlackTS.copyWith(
              color: Colors.yellow.shade800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Pago pendiente de verificación.',
            style: StyleConstants.midRegularTS.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return _buildPageLayout(
      card: _buildErrorCard(),
      gradientColors: [const Color(0xFFFFF5F5), Colors.white],
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withAlpha(26),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline, color: Colors.red, size: 80),
          ),
          const SizedBox(height: 24),
          Text(
            _getErrorTitle(),
            style: StyleConstants.semiSuperNumberBlackTS.copyWith(
              color: Colors.red.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Ha ocurrido un problema con su solicitud',
            style: StyleConstants.midRegularTS.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(13),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.withAlpha(51), width: 1),
            ),
            child: Text(
              'El pago fue rechazado o cancelado. Intente de nuevo en unos minutos.',
              style: StyleConstants.smallRegularTS.copyWith(color: Colors.red.shade700),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportErrorState() {
    return _buildPageLayout(
      card: _buildSupportErrorCard(),
      gradientColors: [const Color(0xFFFFF5F5), Colors.white],
    );
  }

  Widget _buildSupportErrorCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withAlpha(26),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.contact_support_outlined,
              color: Colors.red,
              size: 80,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Error de Registro',
            style: StyleConstants.semiSuperNumberBlackTS.copyWith(
              color: Colors.red.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Hubo un error al procesar tu transacción. Contacta al soporte de Macak.',
            style: StyleConstants.midRegularTS.copyWith(color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getErrorTitle() {
    switch (widget.type) {
      case PaymentConfirmationType.precharge:
        return 'Error en Precarga';
      case PaymentConfirmationType.recharge:
        return 'Error en Recarga';
      case PaymentConfirmationType.ticketPurchase:
        return 'Error en Compra';
    }
  }

  Widget _buildTransactionInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(51), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Detalles de la Transacción', style: StyleConstants.midBoldBlackTS),
          const SizedBox(height: 16),
          ..._buildTransactionDetails(),
        ],
      ),
    );
  }

  List<Widget> _buildTransactionDetails() {
    List<Widget> details = [];

    switch (widget.type) {
      case PaymentConfirmationType.precharge:
        if (widget.clientTransactionId != null) {
          details.add(_buildInfoRow('ID de Transacción:', widget.clientTransactionId!));
          details.add(_buildDivider());
        }
        if (widget.purchaseTicketId != null) {
          details.add(_buildInfoRow('ID del Ticket:', widget.purchaseTicketId!));
          details.add(_buildDivider());
        }
        if (widget.amount != null) {
          details.add(
            _buildInfoRow('Monto de Precarga:', '\$${widget.amount!}', isAmount: true),
          );
        }
        break;

      case PaymentConfirmationType.recharge:
        if (widget.clientTransactionId != null) {
          details.add(_buildInfoRow('ID de Transacción:', widget.clientTransactionId!));
          details.add(_buildDivider());
        }
        if (widget.tokenId != null) {
          details.add(_buildInfoRow('ID del Token:', widget.tokenId!));
          details.add(_buildDivider());
        }
        if (widget.amount != null) {
          details.add(
            _buildInfoRow('Monto de Recarga:', '\$${widget.amount!}', isAmount: true),
          );
        }
        break;

      case PaymentConfirmationType.ticketPurchase:
        if (widget.clientTransactionId?.isNotEmpty ?? false) {
          details.add(_buildInfoRow('ID de Transacción:', widget.clientTransactionId!));
          details.add(_buildDivider());
        }
        if (widget.toBuyTickets != null) {
          final totalAmount = widget.toBuyTickets!.entries
              .map((entry) => entry.key.price * entry.value)
              .fold(0.0, (a, b) => a + b);
          details.add(
            _buildInfoRow(
              'Total:',
              '\$${totalAmount.toStringAsFixed(2)}',
              isAmount: true,
            ),
          );
        }
        if (widget.observation?.isNotEmpty ?? false) {
          details.add(_buildDivider());
          details.add(_buildInfoRow('Observación:', widget.observation!));
        }
        break;
    }

    if (details.isNotEmpty && details.last is Divider) {
      details.removeLast();
    }

    return details;
  }

  Widget _buildInfoRow(String label, String value, {bool isAmount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: StyleConstants.smallRegularTS.copyWith(color: Colors.grey.shade600),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style:
                  isAmount
                      ? StyleConstants.smallBoldTS.copyWith(
                        color: const Color(0xFF0051D2),
                      )
                      : StyleConstants.smallRegularTS,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.transparent, Colors.grey.withAlpha(51), Colors.transparent],
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ButtonWidget(
        text: "Regresar a la pantalla principal",
        onPressed: () => _navigateToMainScreen(),
      ),
    );
  }

  Future<void> _handleBackNavigation(bool didPop) async {
    if (didPop) return;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Menú principal'),
            content: const Text('¿Deseas regresar al menú principal?'),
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
      _navigateToMainScreen();
    }
  }

  void _navigateToMainScreen() async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainPageScreen()),
      (route) => false,
    );
  }
}
