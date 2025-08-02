import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/view_models/base_model.dart';

import 'package:flutter/cupertino.dart';

class BottomBarVisibleModel extends BaseModel {
  bool bottomVisibleStatus = true;
  bool userLogin = false;
  BuildContext context;

  BottomBarVisibleModel({this.context});

  setBottomBarVisibleStatus(bool value) {
    try {
      bottomVisibleStatus = value;
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  getUserStatus(BuildContext context) async {
    try {
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
    } catch (e) {
      print(e);
    }
  }
}
