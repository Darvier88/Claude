import 'package:equatable/equatable.dart';

abstract class StoreEvent extends Equatable {
  const StoreEvent();
}

class LoadStore extends StoreEvent {
  const LoadStore();

  @override
  List<Object> get props => [];
}
