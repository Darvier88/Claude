import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/last_orders_from_admin/last_orders_from_admin_event.dart';
import 'package:token_app/bloc/last_orders_from_admin/last_orders_from_admin_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/token_repository.dart';

class LastOrdersFromAdminBloc
    extends Bloc<LastOrdersFromAdminEvent, LastOrdersFromAdminState> {
  ApiRepository apiRepository;
  TokenRepository tokenRepository;
  LastOrdersFromAdminBloc(this.apiRepository, this.tokenRepository)
      : super(const Loading()) {
    on<ScanToken>((event, emit) async {
      emit(const Scanning());
      bool nfcIsEnabled = await tokenRepository.nfcIsEnabled();
      if (nfcIsEnabled) {
        String? readedToken = await tokenRepository.readToken();
        if (readedToken != null) {
          try {
            emit(const Loading());
            Token token = await apiRepository.getTokenByCode(readedToken);
            List<LiteTransaction> orders =
                await apiRepository.getNOrdersByTokenCode(readedToken);
            if (orders.isEmpty) {
              return emit(const Error("No existen ordenes registradas"));
            }
            emit(Loaded(orders, token));
          } catch (e) {
            emit(Error(e.toString()));
          }
        } else {
          emit(const ScanningError("Token no compatible"));
        }
      } else {
        emit(const ScanningError("El NFC esta desactivado"));
      }
    });
    on<DeleteLastOrder>((event, emit) async {
      try {
        emit(const Loading());
        await apiRepository.cancelLastOrder(event.tokenCode);
        Token token = await apiRepository.getTokenByCode(event.tokenCode);
        List<LiteTransaction> orders =
            await apiRepository.getNOrdersByTokenCode(event.tokenCode);
        emit(Loaded(orders, token));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });

    on<Reload>((event, emit) async {
      try {
        emit(const Loading());
        Token token = await apiRepository.getTokenByCode(event.tokenCode);

        List<LiteTransaction> orders =
            await apiRepository.getNOrdersByTokenCode(event.tokenCode);
        emit(Loaded(orders, token));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
