import 'package:equatable/equatable.dart';

abstract class QrValidationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class QrValidationInitial extends QrValidationState {}

class QrValidationLoading extends QrValidationState {}

class QrValidationSuccess extends QrValidationState {
  final String message;
  QrValidationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class QrValidationAlreadyRead extends QrValidationState {
  final String error;
  QrValidationAlreadyRead(this.error);

  @override
  List<Object?> get props => [error];
}

class QrValidationFailure extends QrValidationState {
  final String error;
  QrValidationFailure(this.error);

  @override
  List<Object?> get props => [error];
}
