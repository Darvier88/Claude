import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

part 'user_info_event.dart';
part 'user_info_state.dart';

class UserInfoBloc extends Bloc<UserInfoEvent, UserInfoState> {
  ApiRepository apiRepository;
  SecureStorageRepository secureStorageRepository;

  UserInfoBloc(this.apiRepository, this.secureStorageRepository) : super(UserInitial()) {
    on<LoadUserInfo>(_onLoadUserInfo);
    on<ClearUserInfo>(_onClearUserInfo);
  }

  Future<void> _onLoadUserInfo(LoadUserInfo event, Emitter<UserInfoState> emit) async {
    emit(UserLoading());
    try {
      final user = await apiRepository.getAttenderById(event.userId);
      emit(UserLoaded(user));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  void _onClearUserInfo(ClearUserInfo event, Emitter<UserInfoState> emit) {
    emit(UserInitial());
  }
}
