import 'package:equatable/equatable.dart';

abstract class LastOrdersFromAdminEvent extends Equatable {
  const LastOrdersFromAdminEvent();
}

class ScanToken extends LastOrdersFromAdminEvent {
  const ScanToken();

  @override
  List<Object> get props => [];
}

class DeleteLastOrder extends LastOrdersFromAdminEvent {
  final String tokenCode;
  const DeleteLastOrder(this.tokenCode);

  @override
  List<Object> get props => [];
}

class Reload extends LastOrdersFromAdminEvent {
  final String tokenCode;
  const Reload(this.tokenCode);

  @override
  List<Object> get props => [];
}
