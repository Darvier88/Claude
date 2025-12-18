import 'package:flutter/widgets.dart';
import 'package:token_app/models/store.dart';

class StoreProvider extends ChangeNotifier {
  Store? _store;

  Store? get store => _store;

  void setStore(Store store) {
    _store = store;
    notifyListeners();
  }
}
