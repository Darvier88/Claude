import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class LastOrdersFromAdminState extends Equatable {
  const LastOrdersFromAdminState();
}

class Scanning extends LastOrdersFromAdminState {
  const Scanning();
  @override
  List<Object> get props => [];
}

class Loading extends LastOrdersFromAdminState {
  const Loading();
  @override
  List<Object> get props => [];
}

class Loaded extends LastOrdersFromAdminState {
  final Token token;
  final List<LiteTransaction> transactions;
  //final String tokenCode;
  const Loaded(this.transactions, this.token);
  @override
  List<Object> get props => [transactions];
}

class Error extends LastOrdersFromAdminState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}

class ScanningError extends LastOrdersFromAdminState {
  final String error;
  const ScanningError(this.error);
  @override
  List<Object> get props => [error];
}
