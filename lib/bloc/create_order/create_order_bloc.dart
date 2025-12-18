import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/create_order/create_order_event.dart';
import 'package:token_app/bloc/create_order/create_order_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/models/order.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

class CreateOrderBloc extends Bloc<CreateOrderEvent, CreateOrderState> {
  StoreOrder order = StoreOrder();
  final ApiRepository _apiRepository;
  final SecureStorageRepository _secureStorageRepository;
  CreateOrderBloc(this._apiRepository, this._secureStorageRepository)
    : super(const LoadingOrder()) {
    on<NewOrder>((event, emit) async {
      try {
        emit(const LoadingOrder());
        final String? storeId = await _secureStorageRepository.getStoreId();
        if (storeId == null) {
          throw Exception("No se ha encontrado el ID de la tienda");
        }
        List<Product> products = await _apiRepository.getProductsByStoreId(storeId);
        order.clearOrder();
        order.loadProducts(products);
        emit(OrderUpdated(order));
      } catch (e) {
        emit(Error(e.toString().replaceAll("Exception: ", "")));
      }
    });
    on<AddProduct>((event, emit) async {
      order.addProduct(event.idProduct);
      emit(OrderUpdated(order));
    });
    on<DeleteProduct>((event, emit) async {
      order.deleteProduct(event.idProduct);
      emit(OrderUpdated(order));
    });
    on<ClearOrder>((event, emit) async {
      order.clearOrder();
      emit(OrderUpdated(order));
    });
  }
}
