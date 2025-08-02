import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/view_models/base_model.dart';

class EbookSearchViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;
  bool userLogin = false;
  ApiHandler apiHandler;

  EbookSearchViewModel({this.context, this.ulektzApis, this.apiHandler});

  getEBookData(BuildContext context, {bool isShowProgress = true}) async {
    try {
      if (isShowProgress) setState(ViewState.BUSY);
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}
