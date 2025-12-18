import 'package:equatable/equatable.dart';

abstract class PurchaseTicketEvent extends Equatable {
  const PurchaseTicketEvent();
}

class LoadAllOrders extends PurchaseTicketEvent {
  final String idUser;

  const LoadAllOrders(this.idUser);

  @override
  List<Object> get props => [];
}
