import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class PaymentUrlEvent extends Equatable {
  const PaymentUrlEvent();
}

class GetPaymentUrl extends PaymentUrlEvent {
  final String amount;
  final String clientTransactionId;
  final Map<Ticket, int> toBuyTickets;
  final String? observation;

  const GetPaymentUrl(
    this.amount,
    this.clientTransactionId,
    this.toBuyTickets,
    this.observation,
  );

  @override
  List<Object> get props => [
    amount,
    clientTransactionId,
    toBuyTickets,
    observation ?? '',
  ];
}
