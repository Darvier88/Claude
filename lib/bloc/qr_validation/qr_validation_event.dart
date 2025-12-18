import 'package:equatable/equatable.dart';

abstract class QrValidationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ValidateQrCode extends QrValidationEvent {
  final String id;
  final String purchaseTicketId;

  ValidateQrCode(this.id, this.purchaseTicketId);

  @override
  List<Object?> get props => [id, purchaseTicketId];
}

class ResetQrValidation extends QrValidationEvent {}

class ErrorQrValidation extends QrValidationEvent {}
