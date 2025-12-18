import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/last_transactions/last_transactions_event.dart';
import 'package:token_app/bloc/last_transactions/last_transactions_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/token_repository.dart';

class LastTransactionsBloc
    extends Bloc<LastTransactionsEvent, LastTransactionsState> {
  ApiRepository apiRepository;
  TokenRepository tokenRepository;
  LastTransactionsBloc(this.apiRepository, this.tokenRepository)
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

            List<LiteTransaction> transactions =
                await apiRepository.getNTransactions(readedToken, limit: 5);
            if (transactions.isEmpty) {
              return emit(const Error("No existen transacciones registradas"));
            }
            emit(Loaded(transactions, token));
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
    on<DeleteLastTransaction>((event, emit) async {
      try {
        emit(const Loading());
        await apiRepository.cancelLastTransaction(event.tokenCode);
        Token token = await apiRepository.getTokenByCode(event.tokenCode);

        List<LiteTransaction> transactions =
            await apiRepository.getNTransactions(event.tokenCode, limit: 5);
        emit(Loaded(transactions, token));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });

    on<Reload>((event, emit) async {
      try {
        emit(const Loading());
        Token token = await apiRepository.getTokenByCode(event.tokenCode);

        List<LiteTransaction> transactions =
            await apiRepository.getNTransactions(event.tokenCode, limit: 5);
        emit(Loaded(transactions, token));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
