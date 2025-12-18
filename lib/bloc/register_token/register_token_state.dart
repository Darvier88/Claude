import 'package:equatable/equatable.dart';

abstract class RegisterTokenState extends Equatable {
  const RegisterTokenState();
}

class Scanning extends RegisterTokenState {
  const Scanning();
  @override
  List<Object> get props => [];
}

class ScanningError extends RegisterTokenState {
  final String error;
  const ScanningError(this.error);
  @override
  List<Object> get props => [error];
}

class Registering extends RegisterTokenState {
  final String token;
  const Registering(this.token);
  @override
  List<Object> get props => [token];
}

class Registered extends RegisterTokenState {
  final String token;
  final String tokenId;
  const Registered(this.token, this.tokenId);
  @override
  List<Object> get props => [token, tokenId];
}

class RegisteringError extends RegisterTokenState {
  final String token;
  final String error;
  const RegisteringError(this.token, this.error);
  @override
  List<Object> get props => [token, error];
}
