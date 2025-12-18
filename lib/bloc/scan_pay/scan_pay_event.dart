import 'package:equatable/equatable.dart';
import 'package:token_app/models/order.dart';

abstract class ScanPayEvent extends Equatable {
  const ScanPayEvent();
}

class ScanAndPayToken extends ScanPayEvent {
  final StoreOrder order;
  const ScanAndPayToken(this.order);

  @override
  List<Object> get props => [order.getOrder().hashCode];
}
