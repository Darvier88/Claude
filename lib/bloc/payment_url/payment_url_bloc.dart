import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/payment_url/payment_url_event.dart';
import 'package:token_app/bloc/payment_url/payment_url_state.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

class PaymentUrlBloc extends Bloc<PaymentUrlEvent, PaymentUrlState> {
  final ApiRepository _apiRepository;
  final SecureStorageRepository _secureStorage;

  PaymentUrlBloc({
    required ApiRepository apiRepository,
    required SecureStorageRepository secureStorage,
  }) : _apiRepository = apiRepository,
       _secureStorage = secureStorage,
       super(const GettingPaymentUrl()) {
    on<GetPaymentUrl>((event, emit) async {
      try {
        emit(const GettingPaymentUrl());
        String payUrl = await _apiRepository.getPayLink(
          event.amount,
          event.clientTransactionId,
        );

        if (event.toBuyTickets.isNotEmpty) {
          final userId = await _secureStorage.getUserId();
          if (userId == null) {
            throw Exception('User not logged in. Cannot create transaction.');
          }
          final eventId = event.toBuyTickets.keys.first.eventId;

          await _apiRepository.createPayphoneTransaction(
            attenderId: userId,
            eventId: eventId,
            tickets: event.toBuyTickets,
            clientTransactionId: event.clientTransactionId,
            observation: event.observation,
          );
        }

        emit(GettedPaymentUrl(payUrl));
      } catch (e) {
        emit(ErrorGettingPaymentUrl(e.toString()));
      }
    });
  }
}
