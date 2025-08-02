import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/checkout/view/my_checkout_view.dart';
import 'package:ulektz/ui/payment/view_model/payment_view_model.dart';

import '../../../themes/app_colors.dart';
import '../../../wooComm_ApiHandler/wooComApiHandler.dart';
import '../../base_widget.dart';
import '../../my_orders/view/my_order_details_view.dart';

class PaymentView extends StatefulWidget {
  final ProceedToPaymentViewArguments arguments;

  PaymentView({this.arguments});

  @override
  _PaymentState createState() => _PaymentState();
}

class _PaymentState extends State<PaymentView> {
  InAppWebViewController _webViewController;
  PaymentViewModel model;
  wooComApiHandler wooModel;
  wooComApiHandler wooComApihandler = wooComApiHandler();
  String postData = '', url = "";
  MiddleWare middleWare = MiddleWare();

  @override
  void initState() {
    try {
      super.initState();
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return onBackPress();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Payment",
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white,
            ),
          ),
        ),
        body: BaseWidgetWithNetworkConnectivity<PaymentViewModel>(
          model: PaymentViewModel(
            context: context,
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
          ),
          onModelReady: (model) async {
            //await model.getPaymentDetails(widget.arguments.walletApplyStatus, widget.arguments.totalPrice.toString());
            return true;
          },
          builder: (context, model, child) {
            this.model = model;
            return Container(
              color: Theme.of(context).backgroundColor,
              child: model.state == ViewState.BUSY
                  ? Container(
                      child: Center(
                        child: middleWare.circularProgressIndicator(
                          "Loading, Please Wait...",
                          middleWare.uiPacificBlueColor,
                          middleWare.uiNordicColor,
                        ),
                      ),
                    )
                  : Container(
                      child: Builder(
                        builder: (BuildContext context) {
                          return InAppWebView(
                            initialOptions: InAppWebViewGroupOptions(
                              crossPlatform: InAppWebViewOptions(
                                javaScriptEnabled: true,
                                useShouldOverrideUrlLoading: true,
                                disableContextMenu: false,
                                javaScriptCanOpenWindowsAutomatically: true,
//                                 useOnTextInputPluginStateChanged: true, // Enables text input change handling
                                mediaPlaybackRequiresUserGesture: false, // Enable media playback without gesture
                                allowFileAccessFromFileURLs: true, // Allow file inputs
//                                 geolocationEnabled: true, // Enable location access
                                allowUniversalAccessFromFileURLs: true, // Allow universal access for file URLs
                              ),
                              android: AndroidInAppWebViewOptions(
                                useHybridComposition: true,
                              ),
                              ios: IOSInAppWebViewOptions(
                                allowsInlineMediaPlayback: true, // iOS-specific inline media playback
                              ),
                            ),
                            onWebViewCreated: (InAppWebViewController controller) {
                              _webViewController = controller;
                              _webViewController.loadUrl(
                                urlRequest: URLRequest(
                                  url: Uri.parse(widget.arguments.url),
                                ),
                              );
                            },
                            onLoadStart: (InAppWebViewController controller, Uri url) {
                              try {
                                setState(() {
                                  this.url = url.toString();
                                });
                              } catch (e) {
                                print(e);
                              }
                            },
                            onLoadStop: (InAppWebViewController controller, Uri url) async {
                              try {
                                setState(() {
                                  this.url = url.toString();
                                  print("url $url");
                                  print("controller $controller");
                                  if (url.toString().contains("https://www.ulektz.com/myaccountAPI/payuMoney/mobile_post_data.php")) {
                                    Uri uri = Uri.parse(url.toString());
                                    showLog("URL $uri");
                                    if (url.toString().contains("orderId")) {
                                      String orderNumber = uri.queryParameters['orderId'];
                                      Navigator.pop(context);
                                      Navigator.pushNamed(
                                        context,
                                        RoutePaths.PaymentStatusView,
                                        arguments: orderNumber,
                                      );
                                    }
                                  }
                                });
                              } catch (e) {
                                print(e);
                              }
                            },
                          );
                        },
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  Future<bool> onBackPress() async {
    var bytes1 = utf8.encode("/pg/v1/status/PRAGATIBOOKCENTREONLINE/${widget.arguments.orderid}3609f2ba-17a8-44c3-9ea7-843adf2115a5"); // data being hashed
    var statuschecksum = "${sha256.convert(bytes1)}" + "###" + "1";
    var response = await wooComApihandler.getPhonepeorderStatus(statuschecksum, widget.arguments.orderid.toString());

    if (response) {
      print("wooComApihandler.phonepeorderstatus ${wooComApihandler.phonepeorderstatus}");
      if (wooComApihandler.phonepeorderstatus != "") {
        wooComApihandler.updateOrder(widget.arguments.orderid, wooComApihandler.phonepeorderstatus.toLowerCase());
        print('Success Response: $response');
        Navigator.pushReplacementNamed(
          context,
          RoutePaths.MyOrderDetails,
          arguments: MyOrderDetailsViewArguments(orderID: widget.arguments.orderid),
        );

        if (wooComApihandler.phonepeorderstatus.toLowerCase() == "completed") {
          String status = '';
          int ebookvalue = wooModel.bookTypeList.indexWhere(
            (f) => f.type.toLowerCase() == 'print' || f.type.toLowerCase() == 'both',
          );
          if (ebookvalue == -1) {
            status = "completed";
          } else {
            status = "processing";
          }
          wooModel.updateOrder(wooModel.wooCreateOrderModel.data.orderId, status);
          showAlertDialogforpayment(context, widget.arguments.orderid.toString(),
              "Thank you for shopping with us. Your account has been charged and your transaction is successful.");
        } else if (wooComApihandler.phonepeorderstatus.toLowerCase() == "failed") {
          showAlertDialogforpayment(context, widget.arguments.orderid.toString(), "Payment failed");
        } else {
          showAlertDialogforpayment(context, widget.arguments.orderid.toString(), "Payment pending");
        }
      } else {
        wooComApihandler.updateOrder(widget.arguments.orderid, "pending");
        Navigator.pushReplacementNamed(
          context,
          RoutePaths.MyOrderDetails,
          arguments: MyOrderDetailsViewArguments(orderID: widget.arguments.orderid),
        );
        showAlertDialogforpayment(context, widget.arguments.orderid.toString(), "Payment pending");
      }
    }
    return Future.value(true);
  }

  showAlertDialogforpayment(BuildContext context, String orderid, String status) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: Container(
            height: 250,
            width: double.infinity,
            child: Column(
              children: [
                Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/pragatiBanner.png'),
                      fit: BoxFit.fill,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text("Order Id : $orderid", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      status,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                TextButton(
                  style: TextButton.styleFrom(
                    side: BorderSide(width: 1, color: buttoncolor),
                    primary: buttoncolor,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text("OK"),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
