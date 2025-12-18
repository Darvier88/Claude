import 'package:equatable/equatable.dart';

abstract class CheckEventUserEvent extends Equatable {
  const CheckEventUserEvent();
}

class CheckUser extends CheckEventUserEvent {
  final String idEvent;
  final String documentId;
  const CheckUser(this.idEvent, this.documentId);

  @override
  List<Object> get props => [idEvent, documentId];
}

class ResetCheckUser extends CheckEventUserEvent {
  const ResetCheckUser();

  @override
  List<Object> get props => [];
}
