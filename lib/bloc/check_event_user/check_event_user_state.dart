import 'package:equatable/equatable.dart';
import 'package:token_app/models/tickets.dart';

abstract class CheckEventUserState extends Equatable {
  const CheckEventUserState();
}

class InitialCheckEventUserState extends CheckEventUserState {
  const InitialCheckEventUserState();
  @override
  List<Object> get props => [];
}

class CheckingUser extends CheckEventUserState {
  const CheckingUser();
  @override
  List<Object> get props => [];
}

class UserChecked extends CheckEventUserState {
  final CheckTicketResponse user;
  const UserChecked(this.user);
  @override
  List<Object> get props => [];
}

class ErrorCheckingUser extends CheckEventUserState {
  final String error;
  const ErrorCheckingUser(this.error);
  @override
  List<Object> get props => [];
}
