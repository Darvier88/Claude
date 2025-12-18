import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:token_app/bloc/purchase_ticket/bloc.dart';
import 'package:token_app/models/tickets.dart';
import 'package:token_app/screens/precharge_screen.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/ticket_card.dart';
import 'package:token_app/repository/api_repository.dart';

class PurchaseTicketsScreen extends StatefulWidget {
  const PurchaseTicketsScreen({super.key, required this.userId});

  final String userId;

  static Route<void> route(String userId) {
    return MaterialPageRoute<void>(builder: (_) => PurchaseTicketsScreen(userId: userId));
  }

  @override
  State<PurchaseTicketsScreen> createState() => _PurchaseTicketsScreenState();
}

class _PurchaseTicketsScreenState extends State<PurchaseTicketsScreen> {
  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    context.read<PurchaseTicketBloc>().add(LoadAllOrders(widget.userId));
  }

  void _showOptionsDialog(PurchaseTicketReponse ticket) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Opciones del Ticket',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      // IconButton(
                      //   icon: const Icon(Icons.info_outline),
                      //   tooltip: '¿Cómo recargar?',
                      //   onPressed: _showHelpDialog,
                      // ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // ElevatedButton(
                  //   onPressed: () {
                  //     Navigator.pop(context);
                  //     _navigateToPrechargeScreen(ticket);
                  //   },
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: const Color(0xFF0051D2),
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(8),
                  //     ),
                  //     minimumSize: const Size(double.infinity, 40),
                  //   ),
                  //   child: const Text('Precargar', style: TextStyle(color: Colors.white)),
                  // ),
                  // const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showTicketQrCodes(ticket.tickets.id, ticket.tickets.items);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0051D2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    child: const Text(
                      'Generar QR',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _generatePdf(ticket);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0051D2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    child: const Text(
                      'Descargar PDF',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('¿Qué es una precarga?'),
            content: const Text(
              'Una precarga es una carga de saldo a tu cuenta en este evento. La precarga será transferida en su totalidad a los tokens el día del evento. Las precargas pueden ser efectuados hasta 24 horas del inicio del evento; luego de este periodo las recargas por token estarán habilitadas.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cerrar'),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<PurchaseTicketBloc, PurchaseTicketState>(
        listener: _blocListener,
        child: BlocBuilder<PurchaseTicketBloc, PurchaseTicketState>(
          builder: _blocBuilder,
        ),
      ),
    );
  }

  void _blocListener(BuildContext context, PurchaseTicketState state) {
    if (state is Error) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.error), backgroundColor: Colors.red));
    }
  }

  Widget _blocBuilder(BuildContext context, PurchaseTicketState state) {
    if (state is Loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is LoadedOrders) {
      return Column(
        children: [
          if (state.pendingTransactionsCount > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12.0),
              color: Colors.amber.shade100,
              child: Text(
                'Tienes ${state.pendingTransactionsCount} transaccione(s) pendientes.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.amber.shade800,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Expanded(child: _buildTicketList(state)),
        ],
      );
    }

    if (state is Error) {
      return _buildErrorWidget();
    }

    return const Center(child: Text('Espere...'));
  }

  Widget _buildTicketList(LoadedOrders state) {
    if (state.purchaseTickets.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<PurchaseTicketBloc>().add(LoadAllOrders(widget.userId));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.event_busy, size: 100, color: Colors.grey),
                const SizedBox(height: 16),
                Text('No tiene tickets adquiridos', style: StyleConstants.midRegularTS),
              ],
            ),
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        context.read<PurchaseTicketBloc>().add(LoadAllOrders(widget.userId));
      },
      child: ListView.builder(
        itemCount: state.purchaseTickets.length,
        itemBuilder: (context, index) {
          final purchaseTicket = state.purchaseTickets[index];
          return _buildTicketCard(purchaseTicket);
        },
      ),
    );
  }

  Widget _buildErrorWidget() {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<PurchaseTicketBloc>().add(LoadAllOrders(widget.userId));
      },
      child: ListView(
        children: const [Center(child: Text('Error al cargar los tickets'))],
      ),
    );
  }

  void _showTicketQrCodes(String purchaseTicketId, List<TicketItem> tickets) {
    final qrDataList = _generateQrDataList(purchaseTicketId, tickets);

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _buildQrCodeDialog(qrDataList),
    );
  }

  List<Map<String, String>> _generateQrDataList(
    String purchaseTicketId,
    List<TicketItem> tickets,
  ) {
    final qrDataList = <Map<String, String>>[];

    for (int i = 0; i < tickets.length; i++) {
      qrDataList.add({
        'ticketName': tickets[i].ticketName,
        'counter': '${i + 1} de ${tickets.length}',
        'qrData': '${tickets[i].id}^$purchaseTicketId',
        'isRead': tickets[i].isRead.toString(),
      });
    }

    return qrDataList;
  }

  Widget _buildQrCodeDialog(List<Map<String, String>> qrDataList) {
    return AlertDialog(
      title: const Text('Códigos QR de Tickets'),
      titleTextStyle: StyleConstants.midBoldBlackTS,
      content: SizedBox(
        height: 400,
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: CarouselSlider(
                options: CarouselOptions(
                  height: 300.0,
                  autoPlay: false,
                  enlargeCenterPage: true,
                  viewportFraction: 0.9,
                ),
                items: qrDataList.map(_buildQrCodeItem).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Desliza para ver todos los tickets',
              style: StyleConstants.extraSmallBoldBlackTS,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  Widget _buildQrCodeItem(Map<String, String> data) {
    final isRead = data['isRead'] == 'true';

    return Builder(
      builder:
          (context) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                children: [
                  SizedBox(
                    width: 200.0,
                    height: 200.0,
                    child: QrImageView(
                      data: data['qrData']!,
                      version: QrVersions.auto,
                      size: 200.0,
                    ),
                  ),
                  if (isRead)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.check, color: Colors.white, size: 16),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(data['ticketName']!, style: StyleConstants.smallBoldTS),
              Text(data['counter']!, style: StyleConstants.extraMidRegularTS),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      isRead ? Colors.green.withAlpha(26) : Colors.orange.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        isRead ? Colors.green.withAlpha(77) : Colors.orange.withAlpha(77),
                  ),
                ),
                child: Text(
                  isRead ? 'Usado' : 'Sin usar',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isRead ? Colors.green.shade700 : Colors.orange.shade700,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildTicketCard(PurchaseTicketReponse purchaseTicket) {
    return TicketCard(
      purchaseTicket: purchaseTicket,
      onMoreOptionsPressed: () => _showOptionsDialog(purchaseTicket),
    );
  }

  void _navigateToPrechargeScreen(PurchaseTicketReponse purchaseTicket) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => PrechargeScreen(
              id: purchaseTicket.tickets.id,
              rechargeType: RechargeType.precharge,
            ),
      ),
    );
  }

  Future<void> _generatePdf(PurchaseTicketReponse ticket) async {
    try {
      final ticketId = ticket.tickets.id;
      ApiRepository apiRepository = context.read<ApiRepository>();
      final result = await apiRepository.downloadTicketPdf(ticketId);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
