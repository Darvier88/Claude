import 'package:equatable/equatable.dart';
import 'package:token_app/models/tickets.dart';

abstract class PurchaseTicketState extends Equatable {
  const PurchaseTicketState();
}

class Loading extends PurchaseTicketState {
  const Loading();
  @override
  List<Object> get props => [];
}

class LoadedOrders extends PurchaseTicketState {
  final List<PurchaseTicketReponse> purchaseTickets;
  final int pendingTransactionsCount;

  const LoadedOrders(this.purchaseTickets, this.pendingTransactionsCount);
  @override
  List<Object> get props => [purchaseTickets, pendingTransactionsCount];
}

class Error extends PurchaseTicketState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}
