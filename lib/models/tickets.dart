class Attender {
  final String id;
  final String fullName;
  final String? idDocument; // Ahora es opcional
  final String email;

  const Attender({
    required this.id,
    required this.fullName,
    this.idDocument,
    required this.email,
  });

  factory Attender.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('full_name') &&
            json.containsKey('email'))
        ? Attender(
          id: json['_id'],
          fullName: json['full_name'],
          idDocument: json['id_document'], // Puede ser null
          email: json['email'],
        )
        : throw const FormatException("Fail to parse Attender");
  }

  @override
  String toString() {
    return 'Attender{id: $id, fullName: $fullName, idDocument: $idDocument, email: $email}';
  }
}

class TokenItem {
  final String id;
  final String code;
  final String name;
  final double balance;
  final String status;
  final int? timestamp;
  final EventItem? event;

  const TokenItem({
    required this.id,
    required this.code,
    required this.name,
    required this.balance,
    required this.status,
    this.timestamp,
    this.event,
  });

  factory TokenItem.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('code') &&
            json.containsKey('name') &&
            json.containsKey('balance') &&
            json.containsKey('status'))
        ? TokenItem(
          id: json['_id'],
          code: json['code'],
          name: json['name'],
          balance: json['balance'].toDouble(),
          status: json['status'],
          timestamp: json.containsKey('timestamp') ? json['timestamp'] : null,
          event: json.containsKey('event') ? EventItem.fromJson(json['event']) : null,
        )
        : throw const FormatException("Fail to parse TokenItem");
  }
}

class EventItem {
  final String id;
  final String name;
  final DateTime date;

  const EventItem({required this.id, required this.name, required this.date});

  factory EventItem.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('name') &&
            json.containsKey('start_date'))
        ? EventItem(
          id: json['_id'],
          name: json['name'],
          date: DateTime.parse(json['start_date']),
        )
        : throw const FormatException("Fail to parse EventItem");
  }
}

class PurchaseTicket {
  final String id;
  final double amount;
  final double precharge;
  final List<TicketItem> items;
  final String? observation;

  const PurchaseTicket({
    required this.id,
    required this.amount,
    required this.precharge,
    required this.items,
    this.observation,
  });

  factory PurchaseTicket.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('total_amount') &&
            json.containsKey('precharge_amount') &&
            json.containsKey('purchase_ticket_items'))
        ? PurchaseTicket(
          id: json['_id'],
          amount: json['total_amount'].toDouble(),
          precharge: json['precharge_amount'].toDouble(),
          items:
              (json['purchase_ticket_items'] as List)
                  .map((item) => TicketItem.fromJson(item))
                  .toList(),
          observation: json['observation'],
        )
        : throw const FormatException("Fail to parse Ticket");
  }

  String parseTicketItems() {
    final Map<String, int> itemCounts = {};

    for (var item in items) {
      if (itemCounts.containsKey(item.ticketName)) {
        itemCounts[item.ticketName] = (itemCounts[item.ticketName] ?? 0) + 1;
      } else {
        itemCounts[item.ticketName] = 1;
      }
    }

    return itemCounts.entries
        .map((entry) => '${entry.key} x (${entry.value})')
        .join(', ');
  }

  int get totalTickets => items.length;
  int get readTickets => items.where((item) => item.isRead).length;
  int get unreadTickets => items.where((item) => !item.isRead).length;

  bool get hasUnreadTickets => unreadTickets > 0;
  bool get allTicketsRead => readTickets == totalTickets;

  @override
  String toString() {
    return 'Ticket{id: $id, amount: $amount, precharge: $precharge, items: $items}';
  }
}

class TicketItem {
  final String id;
  final String ticketName;
  final String ticketId;
  final double price;
  final bool isRead;

  const TicketItem({
    required this.id,
    required this.ticketName,
    required this.ticketId,
    required this.price,
    this.isRead = false,
  });

  factory TicketItem.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('ticket_name') &&
            json.containsKey('ticket_id') &&
            json.containsKey('price'))
        ? TicketItem(
          id: json.containsKey('_id') ? json['_id'] : null,
          ticketName: json['ticket_name'],
          ticketId: json['ticket_id'],
          price: json['price'].toDouble(),
          isRead: json['isRead'] ?? json['is_read'] ?? false,
        )
        : throw const FormatException("Fail to parse TicketItem");
  }

  @override
  String toString() {
    return 'TicketItem{id: $id, ticketName: $ticketName, price: $price, ticketId: $ticketId, isRead: $isRead}';
  }
}

class PurchaseTicketReponse {
  final EventItem event;
  final PurchaseTicket tickets;

  const PurchaseTicketReponse({required this.event, required this.tickets});

  factory PurchaseTicketReponse.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('event') && json.containsKey('purchase_ticket'))
        ? PurchaseTicketReponse(
          event: EventItem.fromJson(json['event']),
          tickets: PurchaseTicket.fromJson(json['purchase_ticket']),
        )
        : throw const FormatException("Fail to parse PurchaseTicketReponse");
  }
}

class CheckTicketResponse {
  final Attender attender;
  final List<PurchaseTicket> tickets;
  final List<TokenItem> tokenItems;
  final double prechargeTotal;

  const CheckTicketResponse({
    required this.attender,
    required this.tickets,
    required this.tokenItems,
    required this.prechargeTotal,
  });

  factory CheckTicketResponse.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('attender') &&
            json.containsKey('tickets') &&
            json.containsKey('total') &&
            json.containsKey('tokens'))
        ? CheckTicketResponse(
          attender: Attender.fromJson(json['attender']),
          tickets:
              (json['tickets'] as List)
                  .map((ticket) => PurchaseTicket.fromJson(ticket))
                  .toList(),
          tokenItems:
              (json['tokens'] as List)
                  .map((tokenItem) => TokenItem.fromJson(tokenItem))
                  .toList(),
          prechargeTotal: json['total'].toDouble(),
        )
        : throw const FormatException("Fail to parse CheckTicketResponse");
  }

  Map<String, int> getUniqueTicketItemsAndQuantity() {
    final Map<String, int> uniqueItems = {};

    for (var ticket in tickets) {
      for (var item in ticket.items) {
        if (uniqueItems.containsKey(item.ticketName)) {
          uniqueItems[item.ticketName] = (uniqueItems[item.ticketName] ?? 0) + 1;
        } else {
          uniqueItems[item.ticketName] = 1;
        }
      }
    }

    return uniqueItems;
  }

  int countTotalTickets() {
    int totalTickets = 0;

    for (var ticket in tickets) {
      totalTickets += ticket.items.length;
    }

    return totalTickets;
  }
}
