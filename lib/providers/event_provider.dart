import 'package:flutter/widgets.dart';
import 'package:token_app/models/api_responses.dart';

class EventProvider extends ChangeNotifier {
  Event? _event;

  Event? get event => _event;

  void setEvent(Event event) {
    _event = event;
    notifyListeners();
  }
}
