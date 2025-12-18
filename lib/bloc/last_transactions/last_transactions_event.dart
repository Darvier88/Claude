import 'package:equatable/equatable.dart';

abstract class LastTransactionsEvent extends Equatable {
  const LastTransactionsEvent();
}

class ScanToken extends LastTransactionsEvent {
  const ScanToken();

  @override
  List<Object> get props => [];
}

class DeleteLastTransaction extends LastTransactionsEvent {
  final String tokenCode;
  const DeleteLastTransaction(this.tokenCode);

  @override
  List<Object> get props => [];
}

class Reload extends LastTransactionsEvent {
  final String tokenCode;
  const Reload(this.tokenCode);

  @override
  List<Object> get props => [];
}
