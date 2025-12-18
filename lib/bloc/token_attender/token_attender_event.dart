import 'package:equatable/equatable.dart';

abstract class TokenAttenderEvent extends Equatable {
  const TokenAttenderEvent();
}

class FetchTokens extends TokenAttenderEvent {
  final String attenderId;
  const FetchTokens(this.attenderId);
  @override
  List<Object> get props => [];
}
