import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/check_payment/check_payment_event.dart';
import 'package:token_app/bloc/check_payment/check_payment_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

enum TicketCreationResult { success, emailFailed }

class CheckPaymentBloc extends Bloc<CheckPaymentEvent, CheckPaymentState> {
  final ApiRepository _apiRepository;
  final SecureStorageRepository _secureStorage;

  CheckPaymentBloc({
    required ApiRepository apiRepository,
    required SecureStorageRepository secureStorage,
  }) : _apiRepository = apiRepository,
       _secureStorage = secureStorage,
       super(const CreatingTicket()) {
    on<CreateTicketWithPayment>(_handleCreateTicketWithPayment);
    on<CreateTicketWithoutPayment>(_handleCreateTicketWithoutPayment);
    on<CreatePrechargeTransaction>(_handlePrechargeTransaction);
    on<CreateAttenderRecharge>(_handleAttenderRecharge);
  }

  Future<void> _handleCreateTicketWithPayment(
    CreateTicketWithPayment event,
    Emitter<CheckPaymentState> emit,
  ) async {
    emit(const CreatingTicket());
    await _executePaymentAndCreateTicket(
      emit,
      paymentId: event.paymentId,
      toBuyTickets: event.toBuyTickets,
      observation: event.observation,
    );
  }

  Future<void> _executePaymentAndCreateTicket(
    Emitter<CheckPaymentState> emit, {
    required String paymentId,
    required Map<Ticket, int> toBuyTickets,
    String? observation,
  }) async {
    try {
      final isPaid = await _verifyPayment(paymentId);

      if (isPaid) {
        await _apiRepository.updatePayphoneTransaction(
          clientTransactionId: paymentId,
          statusCode: 3,
        );

        final creationResult = await _createTicket(
          toBuyTickets,
          observation: observation,
        );
        if (creationResult == TicketCreationResult.success) {
          emit(const TicketCreated(true));
        } else {
          emit(
            const TicketCreatedEmailFailed(
              'Pago confirmado. Hubo un problema enviando tu PDF. Inténtalo más tarde.',
            ),
          );
        }
      } else {
        await _apiRepository.updatePayphoneTransaction(
          clientTransactionId: paymentId,
          statusCode: 2,
        );
        emit(
          const ErrorCreatingTicket(
            'El pago fue rechazado o cancelado.',
            PaymentErrorType.paymentFailed,
          ),
        );
      }
    } on PaymentPendingException catch (e) {
      emit(PaymentPending(e.message));
    } catch (e) {
      emit(PaymentPending('El pago sigue pendiente. Por favor, espere la confirmación.'));
    }
  }

  Future<void> _handleCreateTicketWithoutPayment(
    CreateTicketWithoutPayment event,
    Emitter<CheckPaymentState> emit,
  ) async {
    try {
      emit(const CreatingTicket());
      await _createTicket(event.toBuyTickets, observation: event.observation);
      emit(const TicketCreated(true));
    } catch (e) {
      emit(
        ErrorCreatingTicket(
          'Error al crear ticket sin pago: ${e.toString()}',
          PaymentErrorType.ticketCreation,
        ),
      );
    }
  }

  Future<void> _handlePrechargeTransaction(
    CreatePrechargeTransaction event,
    Emitter<CheckPaymentState> emit,
  ) async {
    try {
      emit(const CreatingTicket());

      final isPaid = await _verifyPayment(event.paymentId);
      if (!isPaid) {
        throw const PaymentException('El pago fue rechazado');
      }

      await _apiRepository.createPrechargeTransaction(
        event.purchaseTicketId,
        event.amount,
      );
      emit(const TicketCreated(true));
    } on PaymentException catch (e) {
      emit(ErrorCreatingTicket(e.message, PaymentErrorType.paymentCheck));
    } catch (e) {
      emit(
        ErrorCreatingTicket(
          'Error en transacción de precarga: ${e.toString()}',
          PaymentErrorType.ticketCreation,
        ),
      );
    }
  }

  Future<void> _handleAttenderRecharge(
    CreateAttenderRecharge event,
    Emitter<CheckPaymentState> emit,
  ) async {
    try {
      emit(const CreatingTicket());

      final isPaid = await _verifyPayment(event.paymentId);
      if (!isPaid) {
        throw const PaymentException('El pago fue rechazado');
      }

      await _apiRepository.rechargeBalanceAttenderByTokenId(
        event.tokenId,
        double.parse(event.amount),
      );
      emit(const TicketCreated(true));
    } on PaymentException catch (e) {
      emit(ErrorCreatingTicket(e.message, PaymentErrorType.paymentCheck));
    } catch (e) {
      emit(
        ErrorCreatingTicket(
          'Error al recargar saldo: ${e.toString()}',
          PaymentErrorType.ticketCreation,
        ),
      );
    }
  }

  Future<bool> _verifyPayment(String paymentId) async {
    int attempt = 0;
    const int maxAttempts = 10;
    Duration delay = const Duration(seconds: 4);
    final random = Random();

    while (attempt < maxAttempts) {
      try {
        final statusCode = await _apiRepository.checkPaymentStatus(paymentId);

        if (statusCode == 3) return true;
        if (statusCode == 2) return false;
      } on PaymentApiPermanentException {
        rethrow;
      } on PaymentApiTransientException {
        // Log transient error and continue to retry
      }

      await Future.delayed(delay);

      delay = delay * 1.5;

      final jitter = Duration(milliseconds: random.nextInt(2000) - 1000);
      delay += jitter;

      if (delay > const Duration(minutes: 1)) {
        delay = const Duration(minutes: 1);
      }

      attempt++;
    }

    throw const PaymentPendingException(
      'El pago sigue pendiente. Por favor, espere la confirmación.',
    );
  }

  Future<TicketCreationResult> _createTicket(
    Map<Ticket, int> toBuyTickets, {
    String? observation,
  }) async {
    final String eventId = toBuyTickets.keys.first.eventId;
    final String? userId = await _secureStorage.getUserId();
    if (userId == null) {
      throw Exception('User ID no encontrado en almacenamiento seguro');
    }

    final purchaseId = await _apiRepository.createPurchaseTicket(
      eventId,
      userId,
      toBuyTickets,
      observation: observation,
    );

    try {
      await _apiRepository.sendTicketEmail(purchaseId);
      return TicketCreationResult.success;
    } catch (e) {
      return TicketCreationResult.emailFailed;
    }
  }
}

class PaymentPendingException implements Exception {
  final String message;
  const PaymentPendingException(this.message);
}

class PaymentException implements Exception {
  final String message;
  const PaymentException(this.message);
}
