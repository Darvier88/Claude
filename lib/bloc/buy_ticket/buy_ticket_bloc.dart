import 'package:bloc/bloc.dart';
import 'package:token_app/bloc/buy_ticket/buy_ticket_event.dart';
import 'package:token_app/bloc/buy_ticket/buy_ticket_state.dart';
import 'package:token_app/repository/api_repository.dart';

class BuyTicketBloc extends Bloc<BuyTicketEvent, BuyTicketState> {
  ApiRepository apiRepository;
  BuyTicketBloc(this.apiRepository) : super(CreatingTickets()) {
    on<CreatePurchaseTicket>((event, emit) async {
      try {
        emit(CreatingTickets());
        String id =
            await apiRepository.createPurchaseTicket(event.eventId, event.attenderId, {});
        emit(CreatedPurchaseTicket(event.attenderId, id));
      } catch (e) {
        emit(ErrorBuying(e.toString()));
      }
    });

    on<CreatePurchaseTicketItem>((event, emit) async {
      try {
        emit(CreatingTickets());
        String id = await apiRepository.createPurchaseTicketItem(
            event.ticketId, event.quantity, event.purchaseId);
        emit(CreatedPurchaseTicketItem(id));
      } catch (e) {
        emit(ErrorBuying(e.toString()));
      }
    });

    on<DeletePurchaseTicket>((event, emit) async {
      try {
        emit(CreatingTickets());
        await apiRepository.deletePurchaseTicket(event.purchaseId);
        emit(DeletedPurchaseTicket());
      } catch (e) {
        emit(ErrorBuying(e.toString()));
      }
    });
  }
}
