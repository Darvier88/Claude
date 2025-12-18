import 'package:equatable/equatable.dart';

abstract class BalanceCheckState extends Equatable {
  const BalanceCheckState();
}

class Scanning extends BalanceCheckState {
  const Scanning();
  @override
  List<Object> get props => [];
}

class ScanningError extends BalanceCheckState {
  final String error;
  const ScanningError(this.error);
  @override
  List<Object> get props => [error];
}

class LoadingBalance extends BalanceCheckState {
  final String token;
  const LoadingBalance(
    this.token,
  );
  @override
  List<Object> get props => [token];
}

class LoadedBalance extends BalanceCheckState {
  final String tokenCode;
  final String tokenId;
  final double balance;
  final String eventName;
  const LoadedBalance(
      this.tokenId, this.tokenCode, this.balance, this.eventName);
  @override
  List<Object> get props => [tokenCode, balance];
}

class LoadingBalanceError extends BalanceCheckState {
  final String token;
  final String error;

  const LoadingBalanceError(this.token, this.error);

  @override
  List<Object> get props => [token];
}
