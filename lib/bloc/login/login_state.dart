import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object> get props => [];
}

class LoginInitial extends LoginState {}

class LogingIn extends LoginState {}

class LogingSuccess extends LoginState {
  final LoginResponse loginResponse;

  const LogingSuccess(this.loginResponse);
}

class LogingSuccessAttender extends LoginState {
  final AttenderLoginResponse loginResponse;

  const LogingSuccessAttender(this.loginResponse);
}

class LoginFailure extends LoginState {
  final String error;
  const LoginFailure(this.error);

  @override
  List<Object> get props => [error];

  @override
  String toString() => 'LoginFailure { error: $error }';
}
