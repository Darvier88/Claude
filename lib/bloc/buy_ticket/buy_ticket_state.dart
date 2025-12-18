import 'package:equatable/equatable.dart';

abstract class BuyTicketState extends Equatable {
  const BuyTicketState();
}

class CreatingTickets extends BuyTicketState {
  const CreatingTickets();
  @override
  List<Object> get props => [];
}

class CreatedPurchaseTicket extends BuyTicketState {
  final String userId;
  final String purchaseId;
  const CreatedPurchaseTicket(this.userId, this.purchaseId);
  @override
  List<Object> get props => [purchaseId];
}

class CreatedPurchaseTicketItem extends BuyTicketState {
  final String orderId;
  const CreatedPurchaseTicketItem(this.orderId);
  @override
  List<Object> get props => [orderId];
}

class DeletedPurchaseTicket extends BuyTicketState {
  const DeletedPurchaseTicket();
  @override
  List<Object> get props => [];
}

class ErrorBuying extends BuyTicketState {
  final String error;
  const ErrorBuying(this.error);
  @override
  List<Object> get props => [error];
}
