import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:token_app/constants/api_constant.dart';
import 'qr_validation_event.dart';
import 'qr_validation_state.dart';

class QrValidationBloc extends Bloc<QrValidationEvent, QrValidationState> {
  QrValidationBloc() : super(QrValidationInitial()) {
    on<ValidateQrCode>(_onValidateQrCode);
    on<ResetQrValidation>(_onResetQrValidation);
    on<ErrorQrValidation>(_onErrorQrValidation);
  }

  Future<void> _onValidateQrCode(
    ValidateQrCode event,
    Emitter<QrValidationState> emit,
  ) async {
    emit(QrValidationLoading());

    try {
      final response = await http.post(
        Uri.https(ApiUrl.baseUrl, ApiUrl.checkPurchaseTicketItemEndpoint),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({
          'id': event.id.trim(),
          'purchase_ticket_id': event.purchaseTicketId.trim(),
        }),
      );

      if (response.statusCode == 200) {
        emit(QrValidationSuccess("Ticket validado correctamente"));
      } else if (response.statusCode == 400) {
        emit(QrValidationAlreadyRead("Este ticket ya fue leído"));
      } else if (response.statusCode == 404) {
        emit(QrValidationFailure("Este ticket no existe"));
      } else {
        emit(
          QrValidationFailure("Error en la validación (Código ${response.statusCode})"),
        );
      }
    } catch (e) {
      emit(QrValidationFailure("Error de conexión"));
    }
  }

  void _onResetQrValidation(ResetQrValidation event, Emitter<QrValidationState> emit) {
    emit(QrValidationInitial());
  }

  void _onErrorQrValidation(ErrorQrValidation event, Emitter<QrValidationState> emit) {
    emit(QrValidationFailure("Este ticket no existe"));
  }
}
