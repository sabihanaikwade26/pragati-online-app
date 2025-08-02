import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/payment/model/payment_status_model.dart';

class PaymentStatusViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;

  PaymentStatusViewModel({this.context, this.ulektzApis});

  PaymentStatusApiModel paymentStatusApiModel;

  getPaymentStatusDetails(String orderId) async {
    try {
      setState(ViewState.BUSY);
      paymentStatusApiModel = await ulektzApis.getPaymentStatus(context, orderId);
      showLog("order$paymentStatusApiModel");
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}
