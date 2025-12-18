import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:token_app/bloc/update_balance_bloc/bloc.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/repository/api_repository.dart';

class UpdateBalanceBloc extends Bloc<UpdateBalanceEvent, UpdateBalanceState> {
  ApiRepository apiRepository;

  UpdateBalanceBloc(this.apiRepository) : super(const WrittingBalance()) {
    on<UpdateBalance>((event, emit) async {
      try {
        emit(const UpdatingBalance());
        double balanceToBeAdded = event.balanceToBeAdded;
        String tokenId = await apiRepository.rechargeBalanceByTokenId(
          event.tokenId,
          balanceToBeAdded,
          event.method,
        );
        Token token = await apiRepository.getTokenById(tokenId);
        emit(UpdatingSuccess(token.code, token.balance, token.attenderId));
      } catch (e) {
        emit(UpdatingError(event.tokenCode, e.toString()));
      }
    });

    on<TransferBalance>((event, emit) async {
      try {
        emit(const UpdatingBalance());

        TokenTransferResponse tokens = await apiRepository.transferToken(
          event.firstTokenId,
          event.secondTokenId,
          event.balanceToTransfer,
        );

        Token token = await apiRepository.getTokenById(tokens.token1.id);
        Token token2 = await apiRepository.getTokenById(tokens.token2.id);
        emit(
          TransferBalanceSuccess(token.code, token.balance, token2.code, token2.balance),
        );
      } catch (e) {
        emit(UpdatingError(event.firstTokenCode, e.toString()));
      }
    });

    on<UpdateBalanceWhileRegister>((event, emit) async {
      try {
        emit(const UpdatingBalance());
        double balanceToBeAdded = event.balanceToBeAdded;
        String tokenId = await apiRepository.rechargeBalanceByTokenId(
          event.tokenId,
          balanceToBeAdded,
          event.method,
        );
        Token token = await apiRepository.getTokenById(tokenId);
        double returnBalance = event.remainingBalance - balanceToBeAdded;
        emit(
          UpdatedBalanceWhileRegister(
            token.balance,
            returnBalance,
            token.code,
            token.attenderId,
          ),
        );
      } catch (e) {
        emit(UpdatingError(event.tokenCode, e.toString()));
      }
    });

    on<SetInitialState>((event, emit) async {
      emit(const WrittingBalance());
    });
  }
}
