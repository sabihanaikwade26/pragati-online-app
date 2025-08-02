import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_orders/model/my_orders_detail_model.dart';
import 'package:ulektz/ui/my_orders/model/my_orders_model.dart';
import 'package:ulektz/ui/my_orders/view/my_order_details_view.dart';
import 'package:ulektz/widgets/common.dart';

class MyOrdersViewModel extends BaseModel {
  UlektzApis ulektzApis;
  BuildContext context;
  MyOrdersModel myOrdersModel;
  MyOrdersDetailModel myOrdersDetailModel;
  MiddleWare middleWare = MiddleWare();
  List<Orders> orders = List();

  MyOrdersViewModel({this.context, this.ulektzApis});

  getMyOrders() async {
    try {
      setState(ViewState.BUSY);
      myOrdersModel = await ulektzApis.callMyOrders(context);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  getMyOrderDetails(
      String orderId, String paymentId, BuildContext context) async {
    try {
      showLog("orderId : $orderId");
      showLog("paymentId : $paymentId");
      Navigator.pushNamed(context, RoutePaths.MyOrderDetails,
          arguments: MyOrderDetailsViewArguments(
              //paymentID: paymentId, orderID: orderId
            )
      );
    } catch (e) {
      showLog("paymentId Error : ${e.toString()}");
    }
  }

  getMyOrderDetail(String paymentId) async {
    try {
      setState(ViewState.BUSY);
      myOrdersDetailModel =
          await ulektzApis.callMyOrderDetails(context, paymentId);
      if (myOrdersDetailModel.statusmsg == "success") {
        orders = myOrdersDetailModel.result.orders;
        if (orders == null || orders.length < 0) {
          orders = List();
        }
        setState(ViewState.IDLE);
      } else {
        setState(ViewState.IDLE);
        showSnackBar(context, content: Text(middleWare.validString(myOrdersDetailModel.statusmsg)));
      }
    } catch (e) {
      print(e);
    }
  }
}
