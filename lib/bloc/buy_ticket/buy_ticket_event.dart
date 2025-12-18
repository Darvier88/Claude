import 'package:equatable/equatable.dart';

abstract class BuyTicketEvent extends Equatable {
  const BuyTicketEvent();
}

class CreatePurchaseTicket extends BuyTicketEvent {
  final String eventId;
  final String attenderId;
  const CreatePurchaseTicket(this.eventId, this.attenderId);

  @override
  List<Object> get props => [];
}

class CreatePurchaseTicketItem extends BuyTicketEvent {
  final String ticketId;
  final int quantity;
  final String purchaseId;
  const CreatePurchaseTicketItem(this.ticketId, this.quantity, this.purchaseId);

  @override
  List<Object> get props => [ticketId, quantity];
}

class DeletePurchaseTicket extends BuyTicketEvent {
  final String purchaseId;
  const DeletePurchaseTicket(this.purchaseId);

  @override
  List<Object> get props => [purchaseId];
}
