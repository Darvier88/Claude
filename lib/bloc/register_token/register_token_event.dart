import 'package:equatable/equatable.dart';

abstract class RegisterTokenEvent extends Equatable {
  const RegisterTokenEvent();
}

class ScanToken extends RegisterTokenEvent {
  final String attenderId;
  const ScanToken(this.attenderId);

  @override
  List<Object> get props => [];
}
