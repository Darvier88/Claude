import 'package:equatable/equatable.dart';

abstract class UpdateBalanceState extends Equatable {
  const UpdateBalanceState();
}

class WrittingBalance extends UpdateBalanceState {
  const WrittingBalance();
  @override
  List<Object> get props => [];
}

class UpdatingBalance extends UpdateBalanceState {
  const UpdatingBalance();
  @override
  List<Object> get props => [];
}

class UpdatedBalanceWhileRegister extends UpdateBalanceState {
  final double balance;
  final double remainingBalance;
  final String tokenCode;
  final String attenderId;
  const UpdatedBalanceWhileRegister(
      this.balance, this.remainingBalance, this.tokenCode, this.attenderId);
  @override
  List<Object> get props => [balance, remainingBalance, tokenCode, attenderId];
}

class UpdatingSuccess extends UpdateBalanceState {
  final String tokenCode;
  final double balance;
  final String userId;
  const UpdatingSuccess(this.tokenCode, this.balance, this.userId);
  @override
  List<Object> get props => [tokenCode, balance, userId];
}

class TransferBalanceSuccess extends UpdateBalanceState {
  final String tokenCode1;
  final double balance1;
  final String tokenCode2;
  final double balance2;
  const TransferBalanceSuccess(
      this.tokenCode1, this.balance1, this.tokenCode2, this.balance2);
  @override
  List<Object> get props => [tokenCode1, balance1, tokenCode2, balance2];
}

class UpdatingError extends UpdateBalanceState {
  final String tokenCode;
  final String error;
  const UpdatingError(this.tokenCode, this.error);
  @override
  List<Object> get props => [tokenCode, error];
}
