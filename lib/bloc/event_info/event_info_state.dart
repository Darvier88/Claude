import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class EventInfoState extends Equatable {
  const EventInfoState();
}

class Loading extends EventInfoState {
  const Loading();
  @override
  List<Object> get props => [];
}

class Loaded extends EventInfoState {
  final Event event;
  const Loaded(this.event);
  @override
  List<Object> get props => [event];
}

class Error extends EventInfoState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}
