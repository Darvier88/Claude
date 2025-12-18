import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/logout/logout_event.dart';
import 'package:token_app/bloc/logout/logout_state.dart';
import 'package:token_app/repository/api_repository.dart';

class LogoutBloc extends Bloc<LogoutEvent, LogoutState> {
  ApiRepository apiRepository;
  LogoutBloc(this.apiRepository) : super(BlankState()) {
    on<LogoutButtonPressed>((event, emit) async {
      emit(LogedOut());
      emit(BlankState());
    });
  }
}
