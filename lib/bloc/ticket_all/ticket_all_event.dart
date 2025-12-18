import 'package:equatable/equatable.dart';

abstract class TicketAllEvent extends Equatable {
  const TicketAllEvent();
}

class LoadTicketsByEvent extends TicketAllEvent {
  final String eventId;

  const LoadTicketsByEvent(this.eventId);

  @override
  List<Object> get props => [];
}
