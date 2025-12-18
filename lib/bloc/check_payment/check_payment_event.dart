import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class CheckPaymentEvent extends Equatable {
  const CheckPaymentEvent();

  @override
  List<Object> get props => [];
}

class CreateTicketWithPayment extends CheckPaymentEvent {
  final String paymentId;
  final Map<Ticket, int> toBuyTickets;
  final String? observation;

  const CreateTicketWithPayment({
    required this.paymentId,
    required this.toBuyTickets,
    this.observation,
  });

  @override
  List<Object> get props => [paymentId, toBuyTickets, observation ?? ''];
}

class CreateTicketWithoutPayment extends CheckPaymentEvent {
  final Map<Ticket, int> toBuyTickets;
  final String? observation;

  const CreateTicketWithoutPayment({required this.toBuyTickets, this.observation});

  @override
  List<Object> get props => [toBuyTickets, observation ?? ''];
}

class CreatePrechargeTransaction extends CheckPaymentEvent {
  final String paymentId;
  final String purchaseTicketId;
  final String amount;

  const CreatePrechargeTransaction({
    required this.paymentId,
    required this.purchaseTicketId,
    required this.amount,
  });

  @override
  List<Object> get props => [paymentId, purchaseTicketId, amount];
}

class CreateAttenderRecharge extends CheckPaymentEvent {
  final String paymentId;
  final String tokenId;
  final String amount;

  const CreateAttenderRecharge({
    required this.paymentId,
    required this.tokenId,
    required this.amount,
  });

  @override
  List<Object> get props => [paymentId, tokenId, amount];
}
