import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/last_orders/bloc.dart';

import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

class LastOrdersBloc extends Bloc<LastOrdersEvent, LastOrdersState> {
  ApiRepository apiRepository;
  SecureStorageRepository secureStorageRepository;
  LastOrdersBloc(this.apiRepository, this.secureStorageRepository)
    : super(const Loading()) {
    on<LoadLastOrders>((event, emit) async {
      emit(const Loading());
      try {
        final String? storeId = await secureStorageRepository.getStoreId();
        if (storeId == null) {
          throw Exception("No se ha encontrado el ID de la tienda");
        }
        List<LiteTransaction> orders = await apiRepository.getStoreDashboardTransactions(
          storeId,
        );
        emit(Loaded(orders));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
