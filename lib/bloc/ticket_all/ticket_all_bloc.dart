import 'package:bloc/bloc.dart';
import 'package:token_app/bloc/ticket_all/ticket_all_event.dart';
import 'package:token_app/bloc/ticket_all/ticket_all_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';

class TicketAllBloc extends Bloc<TicketAllEvent, TicketAllState> {
  ApiRepository apiRepository;
  TicketAllBloc(this.apiRepository) : super(Loading()) {
    on<LoadTicketsByEvent>((event, emit) async {
      emit(const Loading());
      try {
        List<Ticket> tickets = await apiRepository.getTicketsByEvent(event.eventId);
        emit(Loaded(tickets));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
