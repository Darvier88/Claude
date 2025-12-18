import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/balance_check/balance_check_event.dart';
import 'package:token_app/bloc/balance_check/balance_check_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/repository/token_repository.dart';

class BalanceCheckBloc extends Bloc<BalanceCheckEvent, BalanceCheckState> {
  final TokenRepository tokenRepository;
  final ApiRepository apiRepository;
  final SecureStorageRepository secureStorageRepository;
  BalanceCheckBloc(this.tokenRepository, this.apiRepository, this.secureStorageRepository)
    : super(const Scanning()) {
    on<ScanToken>((event, emit) async {
      emit(const Scanning());
      bool nfcIsEnabled = await tokenRepository.nfcIsEnabled();
      if (nfcIsEnabled) {
        String? readedToken = await tokenRepository.readToken();
        if (readedToken != null) {
          try {
            emit(LoadingBalance(readedToken));
            Token token = await apiRepository.getTokenByCode(readedToken);

            if (event.role == "admin") {
              final String? adminEventId = await secureStorageRepository.getEventId();
              if (adminEventId == null) {
                throw Exception("No se ha seleccionado un evento");
              }
              if (adminEventId != token.eventId) {
                throw Exception("El token ${token.code} no esta registrado en el evento");
              }
            }

            Event event_1 = await apiRepository.getEventById(token.eventId);
            emit(LoadedBalance(token.id, token.code, token.balance, event_1.name));
          } catch (e) {
            emit(
              LoadingBalanceError(
                readedToken,
                e.toString().replaceAll("Exception: ", e.toString()),
              ),
            );
          }
        } else {
          emit(const ScanningError("Token no compatible"));
        }
      } else {
        emit(const ScanningError("El NFC esta desactivado"));
      }
    });
  }
}
