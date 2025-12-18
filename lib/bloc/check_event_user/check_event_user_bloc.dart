import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/check_event_user/check_event_user_event.dart';
import 'package:token_app/bloc/check_event_user/check_event_user_state.dart';
import 'package:token_app/repository/api_repository.dart';

class CheckEventUserBloc extends Bloc<CheckEventUserEvent, CheckEventUserState> {
  final ApiRepository _apiRepository;

  CheckEventUserBloc(this._apiRepository) : super(const InitialCheckEventUserState()) {
    on<CheckUser>((event, emit) async {
      try {
        emit(const CheckingUser());
        final user = await _apiRepository.checkUser(event.idEvent, event.documentId);
        emit(UserChecked(user));
      } catch (e) {
        emit(ErrorCheckingUser(e.toString().substring(11)));
      }
    });
    on<ResetCheckUser>((event, emit) {
      emit(const InitialCheckEventUserState());
    });
  }
}
