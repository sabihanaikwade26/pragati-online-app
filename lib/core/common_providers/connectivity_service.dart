import 'dart:async';

import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/utils/ael_utils.dart';

class ConnectivityService extends ChangeNotifier {
  bool isOnline = true;
  bool isShouldShowSnackBar = false;

  bool isCurrent = true;

  StreamController<ConnectivityStatus> connectionStatusController =
      StreamController.broadcast();

  ConnectivityService({BuildContext context, this.isCurrent}) {
    try {
      DataConnectionChecker().connectionStatus.then((value) {
        if (DataConnectionStatus.connected == value) {
          isOnline = true;
        } else {
          isOnline = false;
        }
        notifyListeners();
      });
      DataConnectionChecker().onStatusChange.listen((result) {
        if (DataConnectionStatus.connected == result) {
          isOnline = true;
          if (isShouldShowSnackBar) {
            isShouldShowSnackBar = false;
            if (isCurrent != null) {
              if (isCurrent && context != null) {
                /*showSnackBar(context,
                  content: Text("Back Online"), backgroundColor: Colors.green);*/
              }
            }
          }
          if (isCurrent != null) {
            if (isCurrent)
              connectionStatusController.add(ConnectivityStatus.Online);
          }
        } else {
          isShouldShowSnackBar = true;
          isOnline = false;
          if (isCurrent != null) {
            if (isCurrent && context != null) {
              //showSnackBar(context, content: Text("You are Offline"));
            }
          }
          //connectionStatusController.add(ConnectivityStatus.Offline);
        }
        CommonConst.isOnline = isOnline;
        showLog("ConnectivityService :: isOnline -> $isOnline");
        notifyListeners();
      });
    } catch (e) {
      print(e);
    }
  }
}

enum ConnectivityStatus { Online, Offline }

class DataConnectivityService {
  StreamController<DataConnectionStatus> connectivityStreamController =
      StreamController<DataConnectionStatus>();

  DataConnectivityService() {
    try {
      DataConnectionChecker().onStatusChange.listen((dataConnectionStatus) {
        connectivityStreamController.add(dataConnectionStatus);
      });
    } catch (e) {
      print(e);
    }
  }
}
