import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/register_token/register_token_event.dart';
import 'package:token_app/bloc/register_token/register_token_state.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/repository/token_repository.dart';

class RegisterTokenBloc extends Bloc<RegisterTokenEvent, RegisterTokenState> {
  final ApiRepository apiRepository;
  final TokenRepository tokenRepository;
  final SecureStorageRepository secureStorageRepository;

  RegisterTokenBloc(
    this.tokenRepository,
    this.apiRepository,
    this.secureStorageRepository,
  ) : super(const Scanning()) {
    on<ScanToken>((event, emit) async {
      emit(const Scanning());
      bool nfcIsEnabled = await tokenRepository.nfcIsEnabled();
      if (!nfcIsEnabled) {
        return emit(const ScanningError("El NFC esta desactivado"));
      }
      String? readedToken = await tokenRepository.readToken();
      if (readedToken == null) {
        return emit(const ScanningError("Token no compatible"));
      }
      try {
        emit(Registering(readedToken));
        final String? eventId = await secureStorageRepository.getEventId();
        if (eventId == null) {
          throw Exception("No se ha seleccionado un evento");
        }
        String idToken = await apiRepository.addNewToken(
          readedToken,
          0,
          eventId,
          event.attenderId,
        );
        return emit(Registered(readedToken, idToken));
      } catch (e) {
        debugPrint('Error during token registration: $e');
        return emit(
          RegisteringError(readedToken, e.toString().replaceFirst('Exception: ', '')),
        );
      }
    });
  }
}
