import 'package:flutter/material.dart';
import 'package:ulektz/core/utils/ael_utils.dart';

class BaseModel extends ChangeNotifier {
  ViewState _state = ViewState.IDLE;

  ViewState get state => _state;

  void setState(ViewState viewState) {
    _state = viewState;
    showLog("state: $viewState");
    notifyListeners();
  }
}

enum ViewState { BUSY, IDLE ,PROCESS}

/*class BaseModel extends ChangeNotifier {
  bool _busy = false;

  bool get busy => _busy;

   setBusy(bool value) {
    _busy = value;
    showLog("state: $_busy");
    notifyListeners();
  }
}*/
