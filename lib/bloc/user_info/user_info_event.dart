part of 'user_info_bloc.dart';

sealed class UserInfoEvent extends Equatable {
  const UserInfoEvent();

  @override
  List<Object> get props => [];
}

class LoadUserInfo extends UserInfoEvent {
  final String userId;

  const LoadUserInfo(this.userId);

  @override
  List<Object> get props => [userId];
}

class ClearUserInfo extends UserInfoEvent {}
