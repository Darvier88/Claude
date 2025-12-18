import 'package:equatable/equatable.dart';

abstract class UpdateBalanceEvent extends Equatable {
  const UpdateBalanceEvent();
}

class UpdateBalance extends UpdateBalanceEvent {
  final String tokenId;
  final String tokenCode;
  final double balanceToBeAdded;
  final String method;
  const UpdateBalance(this.tokenId, this.tokenCode, this.balanceToBeAdded, this.method);

  @override
  List<Object> get props => [tokenId, balanceToBeAdded];
}

class TransferBalance extends UpdateBalanceEvent {
  final String firstTokenId;
  final String firstTokenCode;
  final String secondTokenId;
  final String secondTokenCode;
  final double balanceToTransfer;

  const TransferBalance(
    this.firstTokenId,
    this.firstTokenCode,
    this.secondTokenId,
    this.secondTokenCode,
    this.balanceToTransfer,
  );

  @override
  List<Object> get props => [
        firstTokenId,
        firstTokenCode,
        secondTokenId,
        secondTokenCode,
        balanceToTransfer,
      ];
}

class UpdateBalanceWhileRegister extends UpdateBalanceEvent {
  final String tokenId;
  final String tokenCode;
  final double balanceToBeAdded;
  final double remainingBalance;
  final String method;
  const UpdateBalanceWhileRegister(
    this.tokenId,
    this.tokenCode,
    this.balanceToBeAdded,
    this.remainingBalance,
    this.method,
  );

  @override
  List<Object> get props => [tokenId, balanceToBeAdded];
}

class SetInitialState extends UpdateBalanceEvent {
  const SetInitialState();
  @override
  List<Object> get props => [];
}
