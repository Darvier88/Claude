import 'package:token_app/models/api_responses.dart';

class StoreOrder {
  final Map<String, int> _order = {};
  final List<Product> _products = [];
  StoreOrder();

  List<Map<String, dynamic>> getItems() {
    List<Map<String, dynamic>> items = [];
    for (Product product in _products) {
      int count = getProductCount(product.id);
      if (count > 0) {
        items.add({"product_id": product.id, "number_of_product": count});
      }
    }
    return items;
  }

  void loadProducts(List<Product> products) {
    _products.clear();
    _products.addAll(products);
  }

  Map<String, int> getOrder() {
    Map<String, int> copyMap = {..._order};
    return copyMap;
  }

  void clearOrder() {
    _products.clear();
    _order.clear();
  }

  List<Product> getProducts() {
    return [..._products];
  }

  void addProduct(String idProduct) {
    if (_order.keys.toList().contains(idProduct)) {
      _order[idProduct] = _order[idProduct]! + 1;
    } else {
      _order[idProduct] = 1;
    }
  }

  void deleteProduct(String idProduct) {
    if (_order.keys.toList().contains(idProduct)) {
      if (_order[idProduct]! > 0) {
        _order[idProduct] = _order[idProduct]! - 1;
      }
    }
  }

  int getProductCount(String idProduct) {
    if (_order.keys.toList().contains(idProduct)) {
      return _order[idProduct]!;
    } else {
      return 0;
    }
  }

  int getTotalProductCount() {
    int count = 0;
    for (Product product in getProducts()) {
      count = count + getProductCount(product.id);
    }
    return count;
  }

  double getTotalProductPrice() {
    double price = 0;
    for (Product product in getProducts()) {
      price = price + (getProductCount(product.id) * product.price);
    }
    return price;
  }
}
