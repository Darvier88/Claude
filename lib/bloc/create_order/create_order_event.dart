import 'package:equatable/equatable.dart';

abstract class CreateOrderEvent extends Equatable {
  const CreateOrderEvent();
}

class NewOrder extends CreateOrderEvent {
  const NewOrder();

  @override
  List<Object> get props => [];
}

class ClearOrder extends CreateOrderEvent {
  const ClearOrder();

  @override
  List<Object> get props => [];
}

class AddProduct extends CreateOrderEvent {
  final String idProduct;
  const AddProduct(this.idProduct);

  @override
  List<Object> get props => [idProduct];
}

class DeleteProduct extends CreateOrderEvent {
  final String idProduct;
  const DeleteProduct(this.idProduct);

  @override
  List<Object> get props => [idProduct];
}
