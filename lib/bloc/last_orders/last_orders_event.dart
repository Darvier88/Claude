import 'package:equatable/equatable.dart';

abstract class LastOrdersEvent extends Equatable {
  const LastOrdersEvent();
}

class LoadLastOrders extends LastOrdersEvent {
  final int limit;
  const LoadLastOrders(this.limit);

  @override
  List<Object> get props => [];
}
