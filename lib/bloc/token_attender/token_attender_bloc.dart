import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/token_attender/token_attender_event.dart';
import 'package:token_app/bloc/token_attender/token_attender_state.dart';
import 'package:token_app/models/tickets.dart';
import 'package:token_app/repository/api_repository.dart';

class TokenAttenderBloc extends Bloc<TokenAttenderEvent, TokenAttenderState> {
  ApiRepository apiRepository;

  TokenAttenderBloc(this.apiRepository) : super(const TokenAttenderInitial()) {
    on<FetchTokens>((event, emit) async {
      emit(const TokenAttenderLoading());
      try {
        List<TokenItem> tokens = await apiRepository.fetchTokens(event.attenderId);
        emit(TokenAttenderLoaded(tokens));
      } catch (e) {
        emit(TokenAttenderError(e.toString()));
      }
    });
  }
}
