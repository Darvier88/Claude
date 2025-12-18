import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/scan_pay/scan_pay_event.dart';
import 'package:token_app/bloc/scan_pay/scan_pay_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/repository/token_repository.dart';

class ScanPayBloc extends Bloc<ScanPayEvent, ScanPayState> {
  final TokenRepository _tokenRepository;
  final ApiRepository _apiRepository;
  final SecureStorageRepository _secureStorageRepository;
  ScanPayBloc(this._tokenRepository, this._apiRepository, this._secureStorageRepository)
    : super(const Initial()) {
    on<ScanAndPayToken>((event, emit) async {
      emit(Scanning(event.order));
      bool nfcIsEnabled = await _tokenRepository.nfcIsEnabled();
      if (nfcIsEnabled) {
        String? readedToken = await _tokenRepository.readToken();

        if (readedToken != null) {
          try {
            emit(Paying(readedToken));
            Token token = await _apiRepository.getTokenByCode(readedToken);
            final String? store = await _secureStorageRepository.getStoreId();

            if (store == null) {
              throw Exception("No se ha encontrado el ID de la tienda");
            }

            String eventId = await _apiRepository
                .getStoreById(store)
                .then((value) => value.eventId);

            if (token.eventId != eventId) {
              return emit(const ScanningError("Token no pertenece a este evento"));
            }
            OrderResponse orderResponse = await _apiRepository.postOrder(
              token.id,
              event.order,
            );
            return emit(
              PaidSuccess(
                readedToken,
                event.order,
                orderResponse.finalPrice,
                orderResponse.balance,
              ),
            );
          } catch (e) {
            return emit(PaidError(readedToken, e.toString()));
          }
        } else {
          return emit(const ScanningError("Token no compatible"));
        }
      } else {
        return emit(const ScanningError("El NFC esta desactivado"));
      }
    });
  }
}
