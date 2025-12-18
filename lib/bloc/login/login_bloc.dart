import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/login/login_event.dart';
import 'package:token_app/bloc/login/login_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  ApiRepository apiRepository;
  LoginBloc(this.apiRepository) : super(LoginInitial()) {
    on<Login>((event, emit) async {
      try {
        emit(LogingIn());
        LoginResponse loginResponse = await apiRepository.login(
          event.username,
          event.password,
        );
        emit(LogingSuccess(loginResponse));
      } catch (e) {
        emit(LoginFailure(e.toString()));
      }
    });

    on<LoginAttender>((event, emit) async {
      try {
        emit(LogingIn());
        AttenderLoginResponse loginResponse = await apiRepository.loginAttender(
          event.username,
          event.password,
        );
        emit(LogingSuccessAttender(loginResponse));
      } catch (e) {
        emit(LoginFailure(e.toString().replaceFirst('Exception: ', '')));
      }
    });
  }
}
