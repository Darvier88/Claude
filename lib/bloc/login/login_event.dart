import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();
}

class Login extends LoginEvent {
  final String username;
  final String password;
  const Login(this.username, this.password);
  @override
  List<Object> get props => [];
}

class LoginAttender extends LoginEvent {
  final String username;
  final String password;
  const LoginAttender(this.username, this.password);
  @override
  List<Object> get props => [];
}
