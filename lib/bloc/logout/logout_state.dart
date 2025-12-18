import 'package:equatable/equatable.dart';

abstract class LogoutState extends Equatable {
  const LogoutState();

  @override
  List<Object> get props => [];
}

class BlankState extends LogoutState {}

class LogedOut extends LogoutState {}
