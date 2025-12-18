import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';

abstract class EventAllState extends Equatable {
  const EventAllState();
}

class Loading extends EventAllState {
  const Loading();
  @override
  List<Object> get props => [];
}

class LoadedEvents extends EventAllState {
  final List<Event> events;
  const LoadedEvents(this.events);
  @override
  List<Object> get props => [events];
}

class Error extends EventAllState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}
