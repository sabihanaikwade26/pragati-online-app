import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:ulektz/ui/checkout/model/my_checkout_model.dart';
import 'package:ulektz/ui/payment/model/payment_model.dart';

class MyCheckoutViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;
  MiddleWare middleWare = MiddleWare();

  MyCheckoutViewModel({this.context, this.ulektzApis});

  CheckoutApiModel checkoutApiModel;

  List<CartInfo> cartInfo = [];

  PaymentApiModel paymentApiModel;

  getMyCart({bool isChecked = false}) async {
    try {
      setState(ViewState.BUSY);
      checkoutApiModel = await ulektzApis.getWalletApplyStatusCheckoutDetails(
          context, isChecked.toString());
      if (checkoutApiModel.output != null) {
        cartInfo = checkoutApiModel.output.result.cartInfo;
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  Future<String> applyCoupon(
      String couponCode, String bookId, String type, String pubId) async {
    var statusMsg = await ulektzApis.callApplyCoupon(
        context, couponCode, bookId, type, pubId);
    return statusMsg;
  }

  Future<String> removeCoupon(String couponId) async {
    var statusMsg = await ulektzApis.callRemoveCoupon(context, couponId);
    return statusMsg;
  }

  getWalletApplyStatus({bool isChecked = false}) async {
    try {
      setState(ViewState.BUSY);
      checkoutApiModel = await ulektzApis.getWalletApplyStatusCheckoutDetails(
          context, middleWare.validString(isChecked.toString()));
      if (checkoutApiModel.output != null) {
        cartInfo = checkoutApiModel.output.result.cartInfo;
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  Future<bool> getPaymentDetails(bool walletApplyStatus, String totalAmount,
      String walletAppiledAmt) async {
    {
      setState(ViewState.PROCESS);
      paymentApiModel = await ulektzApis.getPayment(
          context,
          middleWare.validString(walletApplyStatus.toString()),
          totalAmount,
          walletAppiledAmt);
      setState(ViewState.IDLE);
      return true;
    }
  }

  Future<bool> getPaymentStatus(bool walletApplyStatus, String totalAmount,
      String walletAppiledAmt) async {
    {
      setState(ViewState.PROCESS);
      paymentApiModel = await ulektzApis.getPayment(
          context,
          middleWare.validString(walletApplyStatus.toString()),
          totalAmount,
          walletAppiledAmt);
      setState(ViewState.IDLE);
      return true;
    }
  }
}
