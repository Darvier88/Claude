import 'package:equatable/equatable.dart';
import 'package:token_app/models/order.dart';

abstract class CreateOrderState extends Equatable {
  const CreateOrderState();
}

class LoadingOrder extends CreateOrderState {
  const LoadingOrder();
  @override
  List<Object> get props => [];
}

class OrderUpdated extends CreateOrderState {
  final StoreOrder order;

  const OrderUpdated(this.order);
  @override
  List<Object> get props => [order.getOrder().hashCode];
}

class Error extends CreateOrderState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}
