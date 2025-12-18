import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/reports/reports_event.dart';
import 'package:token_app/bloc/reports/reports_state.dart';
import 'package:token_app/models/order.dart';
import 'package:token_app/models/reports.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  StoreOrder order = StoreOrder();
  final ApiRepository _apiRepository;
  final SecureStorageRepository _secureStorageRepository;
  ReportsBloc(this._apiRepository, this._secureStorageRepository)
    : super(const LoadingReports()) {
    on<LoadReports>((event, emit) async {
      try {
        emit(const LoadingReports());
        final String? storeId = await _secureStorageRepository.getStoreId();
        if (storeId == null) {
          throw Exception("No se ha encontrado el ID de la tienda");
        }
        ReportByQuantity reportByQuantity = await _apiRepository.getReportByQuantity(
          storeId,
        );
        ReportByCost reportByCost = await _apiRepository.getReportByCost(storeId);

        emit(
          ReportsLoaded(reportByQuantity: reportByQuantity, reportByCost: reportByCost),
        );
      } catch (e) {
        emit(ErrorLoading(e.toString().replaceAll("Exception: ", "")));
      }
    });
  }
}
