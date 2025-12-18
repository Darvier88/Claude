import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class LastTransactionsState extends Equatable {
  const LastTransactionsState();
}

class Scanning extends LastTransactionsState {
  const Scanning();
  @override
  List<Object> get props => [];
}

class Loading extends LastTransactionsState {
  const Loading();
  @override
  List<Object> get props => [];
}

class Loaded extends LastTransactionsState {
  final List<LiteTransaction> transactions;
  final Token token;
  const Loaded(this.transactions, this.token);
  @override
  List<Object> get props => [transactions];
}

class Error extends LastTransactionsState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}

class ScanningError extends LastTransactionsState {
  final String error;
  const ScanningError(this.error);
  @override
  List<Object> get props => [error];
}
