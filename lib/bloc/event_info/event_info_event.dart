import 'package:equatable/equatable.dart';

abstract class EventInfoEvent extends Equatable {
  const EventInfoEvent();
}

class LoadEvent extends EventInfoEvent {
  const LoadEvent();

  @override
  List<Object> get props => [];
}
