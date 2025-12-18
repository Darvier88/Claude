import 'package:flutter_bloc/flutter_bloc.dart';
import 'forgot_password_event.dart';
import 'forgot_password_state.dart';
import '../../repository/api_repository.dart';

class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final ApiRepository apiRepository;

  ForgotPasswordBloc({required this.apiRepository})
      : super(ForgotPasswordInitial()) {
    on<RequestPasswordReset>((event, emit) async {
      emit(ForgotPasswordLoading());
      try {
        await apiRepository.requestPasswordReset(event.email);
        emit(PasswordResetEmailSent());
      } catch (e) {
        emit(ForgotPasswordError(e.toString()));
      }
    });

    on<ResetPassword>((event, emit) async {
      emit(ForgotPasswordLoading());
      try {
        await apiRepository.resetPassword(
          email: event.email,
          token: event.token,
          newPassword: event.newPassword,
        );
        emit(PasswordResetSuccess());
      } catch (e) {
        emit(ForgotPasswordError(e.toString()));
      }
    });
  }
}
