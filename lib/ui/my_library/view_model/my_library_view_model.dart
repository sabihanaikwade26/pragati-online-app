import 'package:flutter/src/widgets/framework.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/view_models/base_model.dart';

class MyLibraryViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;
  bool userLogin = false;
  ApiHandler apiHandler;

  MyLibraryViewModel({this.context, this.ulektzApis, this.apiHandler});

  getHelpData(BuildContext context, {bool isShowProgress = true}) async {
    try {
      if (isShowProgress) setState(ViewState.BUSY);
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}
