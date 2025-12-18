part of 'user_info_bloc.dart';

sealed class UserInfoState extends Equatable {
  const UserInfoState();

  @override
  List<Object> get props => [];
}

class UserInitial extends UserInfoState {}

class UserLoading extends UserInfoState {}

class UserLoaded extends UserInfoState {
  final AttenderProfile user;

  const UserLoaded(this.user);

  @override
  List<Object> get props => [user];
}

class UserError extends UserInfoState {
  final String message;

  const UserError(this.message);

  @override
  List<Object> get props => [message];
}
