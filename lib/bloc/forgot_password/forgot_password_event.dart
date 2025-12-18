import 'package:equatable/equatable.dart';

abstract class ForgotPasswordEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class RequestPasswordReset extends ForgotPasswordEvent {
  final String email;

  RequestPasswordReset(this.email);

  @override
  List<Object?> get props => [email];
}

class ResetPassword extends ForgotPasswordEvent {
  final String email;
  final int token;
  final String newPassword;

  ResetPassword({
    required this.email,
    required this.token,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [email, token, newPassword];
}
