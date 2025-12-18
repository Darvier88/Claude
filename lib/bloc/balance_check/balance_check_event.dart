import 'package:equatable/equatable.dart';

abstract class BalanceCheckEvent extends Equatable {
  const BalanceCheckEvent();
}

class ScanToken extends BalanceCheckEvent {
  final String role;
  const ScanToken(this.role);

  @override
  List<Object> get props => [];
}
