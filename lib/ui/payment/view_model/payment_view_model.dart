import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/payment/model/payment_model.dart';

class PaymentViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;

  PaymentViewModel({this.context, this.ulektzApis});

  PaymentApiModel paymentApiModel;

  getPaymentDetails(bool walletApplyStatus, String totalAmount) async {
    try {
      setState(ViewState.BUSY);
      /*paymentApiModel = await ulektzApis.getPayment(
          context, walletApplyStatus.toString(), totalAmount,"");*/
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}
