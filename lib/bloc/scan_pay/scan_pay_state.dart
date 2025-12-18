import 'package:equatable/equatable.dart';
import 'package:token_app/models/order.dart';

abstract class ScanPayState extends Equatable {
  const ScanPayState();
}

class Initial extends ScanPayState {
  const Initial();
  @override
  List<Object> get props => [];
}

class Scanning extends ScanPayState {
  final StoreOrder order;
  const Scanning(this.order);
  @override
  List<Object> get props => [order.getOrder().hashCode];
}

class Paying extends ScanPayState {
  final String tokenCode;
  const Paying(this.tokenCode);
  @override
  List<Object> get props => [tokenCode];
}

class PaidSuccess extends ScanPayState {
  final String tokenCode;
  final StoreOrder order;
  final double finalPrice;
  final double balance;

  const PaidSuccess(this.tokenCode, this.order, this.finalPrice, this.balance);
  @override
  List<Object> get props => [tokenCode, order.getOrder().hashCode];
}

class ScanningError extends ScanPayState {
  final String error;
  const ScanningError(this.error);
  @override
  List<Object> get props => [error];
}

class PaidError extends ScanPayState {
  final String tokenCode;
  final String error;
  const PaidError(this.tokenCode, this.error);
  @override
  List<Object> get props => [tokenCode, error];
}
