import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object> get props => [];
}

class AttenderAuthenticated extends AuthState {}

class AdminAuthenticated extends AuthState {}

class SuperAdminAuthenticated extends AuthState {}

class SalesAuthenticated extends AuthState {}

class Unauthenticated extends AuthState {}

class AuthenticationLoading extends AuthState {}
