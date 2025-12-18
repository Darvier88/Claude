import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/purchase_ticket/purchase_ticket_event.dart';
import 'package:token_app/bloc/purchase_ticket/purchase_ticket_state.dart';
import 'package:token_app/models/tickets.dart';
import 'package:token_app/repository/api_repository.dart';

class PurchaseTicketBloc extends Bloc<PurchaseTicketEvent, PurchaseTicketState> {
  final ApiRepository apiRepository;

  PurchaseTicketBloc(this.apiRepository) : super(const Loading()) {
    on<LoadAllOrders>((event, emit) async {
      emit(const Loading());

      try {
        final ordersFuture = apiRepository.getPurchaseTicketsByAttender(event.idUser);
        final pendingCountFuture = apiRepository.getPayphoneTransactionsByAttender(
          event.idUser,
        );

        final results = await Future.wait([ordersFuture, pendingCountFuture]);

        final List<PurchaseTicketReponse> orders =
            results[0] as List<PurchaseTicketReponse>;
        final int pendingCount = results[1] as int;

        emit(LoadedOrders(orders, pendingCount));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
