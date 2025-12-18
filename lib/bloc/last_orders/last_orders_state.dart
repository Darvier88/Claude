import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class LastOrdersState extends Equatable {
  const LastOrdersState();
}

class Loading extends LastOrdersState {
  const Loading();
  @override
  List<Object> get props => [];
}

class Loaded extends LastOrdersState {
  final List<LiteTransaction> orders;
  const Loaded(this.orders);
  @override
  List<Object> get props => [orders];
}

class Error extends LastOrdersState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}
