import 'package:equatable/equatable.dart';

abstract class PaymentUrlState extends Equatable {
  const PaymentUrlState();
}

class GettingPaymentUrl extends PaymentUrlState {
  const GettingPaymentUrl();
  @override
  List<Object> get props => [];
}

class GettedPaymentUrl extends PaymentUrlState {
  final String url;
  const GettedPaymentUrl(this.url);
  @override
  List<Object> get props => [url];
}

class ErrorGettingPaymentUrl extends PaymentUrlState {
  final String message;
  const ErrorGettingPaymentUrl(this.message);
  @override
  List<Object> get props => [message];
}
