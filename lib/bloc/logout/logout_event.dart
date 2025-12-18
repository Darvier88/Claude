import 'package:equatable/equatable.dart';

abstract class LogoutEvent extends Equatable {
  const LogoutEvent();
}

class LogoutButtonPressed extends LogoutEvent {
  const LogoutButtonPressed();
  @override
  List<Object> get props => [];
}
