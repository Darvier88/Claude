import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/event_all/event_all_event.dart';
import 'package:token_app/bloc/event_all/event_all_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';

class EventAllBloc extends Bloc<EventAllEvent, EventAllState> {
  final ApiRepository apiRepository;

  EventAllBloc(this.apiRepository) : super(Loading()) {
    on<LoadAllEvents>((event, emit) async {
      emit(const Loading());

      try {
        List<Event> events = await apiRepository.getAllEvents();
        emit(LoadedEvents(events));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
