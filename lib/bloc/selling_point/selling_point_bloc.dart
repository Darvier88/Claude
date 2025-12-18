import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/selling_point/selling_point_event.dart';
import 'package:token_app/bloc/selling_point/selling_point_state.dart';
import 'package:token_app/models/store.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

class StoreBloc extends Bloc<StoreEvent, StoreState> {
  ApiRepository apiRepository;
  SecureStorageRepository secureStorageRepository;
  StoreBloc(this.apiRepository, this.secureStorageRepository) : super(const Loading()) {
    on<LoadStore>((event, emit) async {
      emit(const Loading());
      try {
        final String? storeId = await secureStorageRepository.getStoreId();
        if (storeId == null) {
          throw Exception("No se ha encontrado el ID de la tienda");
        }
        Store storeLoaded = await apiRepository.getStoreById(storeId);
        emit(Loaded(storeLoaded));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
