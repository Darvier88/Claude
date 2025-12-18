import 'package:equatable/equatable.dart';
import 'package:token_app/models/store.dart';

abstract class StoreState extends Equatable {
  const StoreState();
}

class Loading extends StoreState {
  const Loading();
  @override
  List<Object> get props => [];
}

class Loaded extends StoreState {
  final Store store;
  const Loaded(this.store);
  @override
  List<Object> get props => [store];
}

class Error extends StoreState {
  final String error;
  const Error(this.error);
  @override
  List<Object> get props => [error];
}
