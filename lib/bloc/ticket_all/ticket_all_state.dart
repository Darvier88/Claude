import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class TicketAllState extends Equatable {
  const TicketAllState();
}

class Loading extends TicketAllState {
  const Loading();
  @override
  List<Object> get props => [];
}

class Loaded extends TicketAllState {
  final List<Ticket> tickets;
  const Loaded(this.tickets);
  @override
  List<Object> get props => [tickets];
}

class Error extends TicketAllState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}
