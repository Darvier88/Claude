import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
}

class AppStarted extends AuthEvent {
  @override
  String toString() => 'AppStarted';

  @override
  List<Object?> get props => [];
}

class LoggedIn extends AuthEvent {
  final LoginResponse loginResponse;

  const LoggedIn({required this.loginResponse});

  @override
  List<Object?> get props => [loginResponse];

  @override
  String toString() => 'LoggedIn { jwt: ${loginResponse.jwt} }';
}

class LoggedInAttender extends AuthEvent {
  final AttenderLoginResponse loginResponse;

  const LoggedInAttender({required this.loginResponse});

  @override
  List<Object?> get props => [loginResponse];

  @override
  String toString() => 'LoggedInAttender { jwt: ${loginResponse.jwt} }';
}

class LoggedOut extends AuthEvent {
  @override
  List<Object?> get props => [];

  @override
  String toString() => 'LoggedOut';
}

class AccountDeleted extends AuthEvent {
  @override
  List<Object?> get props => [];

  @override
  String toString() => 'AccountDeleted';
}

class LogoutAllSessions extends AuthEvent {
  @override
  List<Object?> get props => [];

  @override
  String toString() => 'LogoutAllSessions';
}
