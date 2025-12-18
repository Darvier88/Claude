import 'package:equatable/equatable.dart';

abstract class EventAllEvent extends Equatable {
  const EventAllEvent();
}

class LoadAllEvents extends EventAllEvent {
  const LoadAllEvents();

  @override
  List<Object> get props => [];
}
