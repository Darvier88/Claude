import 'package:flutter/material.dart';
import 'package:token_app/models/tickets.dart';
import 'package:token_app/widgets/ticket_clipper.dart';

class TicketCard extends StatelessWidget {
  final PurchaseTicketReponse purchaseTicket;
  final void Function()? onMoreOptionsPressed;

  const TicketCard({
    super.key,
    required this.purchaseTicket,
    required this.onMoreOptionsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
      child: ClipPath(
        clipper: TicketClipper(),
        child: Card(
          color: Colors.white,
          child: Container(
            constraints: const BoxConstraints(minHeight: 140),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Información del evento
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _parseOrderId(purchaseTicket.tickets.id),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            purchaseTicket.event.name,
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            purchaseTicket.tickets.parseTicketItems(),
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          _buildTicketStatusRow(purchaseTicket.tickets),
                        ],
                      ),
                    ),
                    // Botón y saldos
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.more_vert),
                          onPressed: onMoreOptionsPressed,
                          tooltip: 'Más opciones',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(height: 4),
                        _buildBalanceTexts(purchaseTicket),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildDashedDivider(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _parseOrderId(String orderIdString) {
    final orderId = orderIdString.split('-');
    return 'Orden-${orderId.first}';
  }

  static Widget _buildTicketStatusRow(PurchaseTicket ticket) {
    return Row(
      children: [
        if (ticket.hasUnreadTickets) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.visibility_off, size: 12, color: Colors.orange.shade700),
                const SizedBox(width: 4),
                Text(
                  '${ticket.unreadTickets} sin usar',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
        ],
        if (ticket.readTickets > 0) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 12, color: Colors.green.shade700),
                const SizedBox(width: 4),
                Text(
                  '${ticket.readTickets} usados',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static Widget _buildBalanceTexts(PurchaseTicketReponse purchaseTicket) {
    final total = purchaseTicket.tickets.amount;
    final precharge = purchaseTicket.tickets.precharge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '\$${total.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const Text(
          'total de la orden',
          style: TextStyle(fontSize: 10, color: Colors.black54),
        ),
        // const SizedBox(height: 4),
        // Text(
        //   '\$${precharge.toStringAsFixed(2)}',
        //   style: const TextStyle(
        //     fontSize: 14,
        //     fontWeight: FontWeight.w600,
        //     color: Colors.black,
        //   ),
        // ),
        // const Text(
        //   'saldo precargado',
        //   style: TextStyle(fontSize: 10, color: Colors.black54),
        // ),
      ],
    );
  }

  static Widget _buildDashedDivider() {
    return Container(
      width: double.infinity,
      height: 1,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dashWidth = 5.0;
          final dashCount = (constraints.constrainWidth() / (2 * dashWidth)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(dashCount, (_) {
              return const SizedBox(
                width: 5,
                height: 1,
                child: DecoratedBox(decoration: BoxDecoration(color: Colors.grey)),
              );
            }),
          );
        },
      ),
    );
  }
}
