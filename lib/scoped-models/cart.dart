import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:ulektz/core/middleware.dart';

mixin CartModel on Model {
  MiddleWare middleWare = MiddleWare();
  bool isOnline = false;
  bool isValidUsers = false;

  void checkConnectivityStatus() {
    try {
      Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
        if (result == ConnectivityResult.mobile ||
            result == ConnectivityResult.wifi) {
          isOnline = true;
        } else {
          isOnline = false;
          middleWare.showToastMsg('You are offline. Check your connection!!!',
              13.00, Colors.red, Colors.yellow, Toast.LENGTH_LONG);
        }
      });
    } catch (e) {
      print("checkConnectivityStatus error ${e.toString()}");
    }
  }
}
