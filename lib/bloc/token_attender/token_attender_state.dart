import 'package:equatable/equatable.dart';
import 'package:token_app/models/tickets.dart';

abstract class TokenAttenderState extends Equatable {
  const TokenAttenderState();
}

class TokenAttenderInitial extends TokenAttenderState {
  const TokenAttenderInitial();
  @override
  List<Object> get props => [];
}

class TokenAttenderLoading extends TokenAttenderState {
  const TokenAttenderLoading();
  @override
  List<Object> get props => [];
}

class TokenAttenderLoaded extends TokenAttenderState {
  final List<TokenItem> tokens;
  const TokenAttenderLoaded(this.tokens);
  @override
  List<Object> get props => [tokens];
}

class TokenAttenderError extends TokenAttenderState {
  final String error;
  const TokenAttenderError(this.error);
  @override
  List<Object> get props => [error];
}
