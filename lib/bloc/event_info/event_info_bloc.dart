import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/event_info/event_info_event.dart';
import 'package:token_app/bloc/event_info/event_info_state.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';
import 'package:token_app/repository/secure_storage_repository.dart';

class EventInfoBloc extends Bloc<EventInfoEvent, EventInfoState> {
  ApiRepository apiRepository;
  SecureStorageRepository secureStorageRepository;
  EventInfoBloc(this.apiRepository, this.secureStorageRepository)
    : super(const Loading()) {
    on<LoadEvent>((event, emit) async {
      emit(const Loading());
      try {
        final String? eventId = await secureStorageRepository.getEventId();
        if (eventId == null) {
          throw Exception("No se ha encontrado el ID del evento");
        }
        Event eventLoaded = await apiRepository.getEventById(eventId);
        emit(Loaded(eventLoaded));
      } catch (e) {
        emit(Error(e.toString()));
      }
    });
  }
}
