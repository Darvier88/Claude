import 'package:equatable/equatable.dart';

enum PaymentErrorType { paymentCheck, ticketCreation, paymentFailed }

abstract class CheckPaymentState extends Equatable {
  const CheckPaymentState();
}

class CreatingTicket extends CheckPaymentState {
  const CreatingTicket();

  @override
  List<Object> get props => [];
}

class TicketCreated extends CheckPaymentState {
  final bool status;
  const TicketCreated(this.status);

  @override
  List<Object> get props => [status];
}

class TicketCreatedEmailFailed extends CheckPaymentState {
  final String message;
  const TicketCreatedEmailFailed(this.message);

  @override
  List<Object> get props => [message];
}

class ErrorCreatingTicket extends CheckPaymentState {
  final String message;
  final PaymentErrorType errorType;
  const ErrorCreatingTicket(this.message, this.errorType);

  @override
  List<Object> get props => [message, errorType];
}

class PaymentPending extends CheckPaymentState {
  final String message;
  const PaymentPending(this.message);

  @override
  List<Object> get props => [message];
}

class PayphoneTransactionCreationError extends CheckPaymentState {
  const PayphoneTransactionCreationError();

  @override
  List<Object> get props => [];
}
