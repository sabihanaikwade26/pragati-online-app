import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/my_book/view/my_book_view.dart';
import 'package:ulektz/ui/payment/view_model/payment_status_view_model.dart';

import '../../../main.dart';
import '../../base_widget.dart';

// ignore: must_be_immutable
class PaymentStatusView extends StatelessWidget {
  String orderId;
  PaymentStatusViewModel model;
  MiddleWare middleWare = MiddleWare();

  PaymentStatusView({Key key, @required this.orderId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text(
            "Payment Status",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white),
          ),
        ),
        body: BaseWidgetWithNetworkConnectivity<PaymentStatusViewModel>(
            model: PaymentStatusViewModel(
                context: context,
                ulektzApis: Provider.of<UlektzApis>(context, listen: false)),
            onModelReady: (model) async {
              if (orderId != null) await model.getPaymentStatusDetails(orderId);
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
                            "Loading,Please Wait...",
                            middleWare.uiPacificBlueColor,
                            middleWare.uiNordicColor,
                          ),
                        ),
                      )
                    : Container(
                        color: Theme.of(context).backgroundColor,
                        child: orderId != null
                            ? model.paymentStatusApiModel.output.result
                                        .Status ==
                                    "error"
                                ? _paymentFailure(
                                    model.paymentStatusApiModel.output.result
                                        .txn_id,
                                    context)
                                : _paymentSuccess(
                                    model.paymentStatusApiModel.output.result
                                        .txn_id,
                                    context)
                            : _paymentStatus(context)),
              );
            }));
  }

  _paymentStatus(BuildContext context) {
    return Container(
      child: ListView(
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        children: <Widget>[
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding:
                    EdgeInsets.only(top: 20, left: 10, right: 10, bottom: 20),
                height: 200,
                child: Container(
                  child: Center(
                    child: Column(
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: Colors.green.withOpacity(0.8),
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(
                          height: 14.0,
                        ),
                        Container(
                          child: Center(
                            child: Text(
                              "Thank you for your Purchase",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                letterSpacing: 0.5,
                                color: Colors.white,
                                wordSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 14.0),
                          child: Container(
                            child: Center(
                              child: Text(
                                "This may take several minutes. eBook will be added to your My Books when your purchase has been confirmed.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: successColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                decoration: new BoxDecoration(
                  image: new DecorationImage(
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    image: AssetImage(
                      'assets/images/book_detail_background.png',
                    ),
                  ),
                ),
              ),
              /*Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 14.0, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      orderID,
                      style: TextStyle(
                          fontSize: 17.6,
                          fontWeight: FontWeight.w500,
                          color: primaryColor),
                    ),
                    Text(
                      "",
                      style: TextStyle(
                          fontSize: 17.6,
                          fontWeight: FontWeight.w500,
                          color: Colors.black.withOpacity(0.8)),
                    ),
                  ],
                ),
              ),*/
              _divider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14.0, vertical: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Container(
                      height: 60,
                      padding: EdgeInsets.all(10.0),
                      child: RaisedButton(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3),
                        ),
                        color: primaryColor,
                        child: Center(
                          child: Text(
                            "Go to Home",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        onPressed: () {
                          try {
                            Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                    settings:
                                        RouteSettings(name: RoutePaths.Home),
                                    builder: (context) => MainRoute()),
                                (Route<dynamic> route) => false);
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),
                    ),
                    Container(
                      height: 60,
                      padding: EdgeInsets.all(10.0),
                      child: RaisedButton(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3),
                        ),
                        color: primaryColor,
                        child: Center(
                          child: Text(
                            "Go to My Books",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        onPressed: () {
                          try {
                            Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                    settings: RouteSettings(
                                        name: RoutePaths.MyBookViewPage),
                                    builder: (context) =>
                                        MyBookView(isBackArrow: false)),
                                (Route<dynamic> route) => false);
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              _divider(),
              Container(
                padding: EdgeInsets.only(bottom: 20, left: 14.0, right: 14.0),
                child: Center(
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 14.0,
                      ),
                      Container(
                        child: Center(
                          child: Text(
                            "No physical copy will be delivered.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 14.0),
                        child: Container(
                          child: Center(
                            child: Text(
                              "For any queries write to",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 5.0),
                        child: Container(
                          child: Center(
                            child: Text(
                              middleWare.strEmailSupport,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                decoration: new BoxDecoration(
                  image: new DecorationImage(
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    image: AssetImage(
                      'assets/images/book_detail_background.png',
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  _paymentSuccess(String orderID, BuildContext context) {
    return Container(
      child: ListView(
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        children: <Widget>[
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding:
                    EdgeInsets.only(top: 20, left: 10, right: 10, bottom: 20),
                height: 200,
                child: Container(
                  child: Center(
                    child: Column(
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: Colors.green.withOpacity(0.8),
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(
                          height: 14.0,
                        ),
                        Container(
                          child: Center(
                            child: Text(
                              "Thank you for your Purchase",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                letterSpacing: 0.5,
                                color: Colors.white,
                                wordSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 14.0),
                          child: Container(
                            child: Center(
                              child: Text(
                                "This may take several minutes. eBook will be added to your My Books when your purchase has been confirmed.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: successColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                decoration: new BoxDecoration(
                  image: new DecorationImage(
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    image: AssetImage(
                      'assets/images/book_detail_background.png',
                    ),
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14.0, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      orderID,
                      style: TextStyle(
                          fontSize: 17.6,
                          fontWeight: FontWeight.w500,
                          color: primaryColor),
                    ),
                    Text(
                      "",
                      style: TextStyle(
                          fontSize: 17.6,
                          fontWeight: FontWeight.w500,
                          color: Colors.black.withOpacity(0.8)),
                    ),
                  ],
                ),
              ),
              _divider(),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14.0, vertical: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Container(
                      height: 60,
                      padding: EdgeInsets.all(10.0),
                      child: RaisedButton(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3),
                        ),
                        color: primaryColor,
                        child: Center(
                          child: Text(
                            "Go to Home",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        onPressed: () {
                          try {
                            Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                    settings:
                                        RouteSettings(name: RoutePaths.Home),
                                    builder: (context) => MainRoute()),
                                (Route<dynamic> route) => false);
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),
                    ),
                    Container(
                      height: 60,
                      padding: EdgeInsets.all(10.0),
                      child: RaisedButton(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(3),
                        ),
                        color: primaryColor,
                        child: Center(
                          child: Text(
                            "Go to My Books",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        onPressed: () {
                          try {
                            Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                    settings: RouteSettings(
                                        name: RoutePaths.MyBookViewPage),
                                    builder: (context) =>
                                        MyBookView(isBackArrow: false)),
                                (Route<dynamic> route) => false);
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              _divider(),
              Container(
                padding: EdgeInsets.only(bottom: 20, left: 14.0, right: 14.0),
                child: Center(
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 14.0,
                      ),
                      Container(
                        child: Center(
                          child: Text(
                            "No physical copy will be delivered.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 14.0),
                        child: Container(
                          child: Center(
                            child: Text(
                              "For any queries write to",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.black.withOpacity(0.6),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 5.0),
                        child: Container(
                          child: Center(
                            child: Text(
                              middleWare.strEmailSupport,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                decoration: new BoxDecoration(
                  image: new DecorationImage(
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    image: AssetImage(
                      'assets/images/book_detail_background.png',
                    ),
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  _paymentFailure(String orderID, BuildContext context) {
    return Container(
      color: Colors.white,
      child: ListView(
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        children: <Widget>[
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding:
                    EdgeInsets.only(top: 20, left: 10, right: 10, bottom: 20),
                height: 200,
                child: Container(
                  child: Center(
                    child: Column(
                      children: <Widget>[
                        CircleAvatar(
                          backgroundColor: Colors.red,
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(
                          height: 15.0,
                        ),
                        Center(
                          child: Text(
                            "Payment Failed",
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                decoration: new BoxDecoration(
                  image: new DecorationImage(
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    image: AssetImage(
                      'assets/images/book_detail_background.png',
                    ),
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14.0, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 20.0, bottom: 8.0),
                      child: Center(
                        child: Text(
                          "Your Order id for the payment is",
                          style: TextStyle(
                              fontSize: 17.6,
                              fontWeight: FontWeight.w500,
                              color: Colors.black.withOpacity(0.8)),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        orderID,
                        style: TextStyle(
                            fontSize: 17.6,
                            fontWeight: FontWeight.w500,
                            color: newButtonColor),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 30.0,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 25.0, right: 25.0),
                child: Container(
                  height: 48,
                  child: RaisedButton(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    color: primaryColor,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          "Continue Shopping",
                          style: TextStyle(fontSize: 17.2, color: Colors.white),
                        ),
                        SizedBox(
                          width: 8,
                        ),
                        model.state == ViewState.BUSY
                            ? Container(
                                width: 25,
                                height: 25,
                                child: CircularProgressIndicator(
                                  valueColor: new AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : Container()
                      ],
                    ),
                    onPressed: () {
                      try {
                        Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                settings: RouteSettings(name: RoutePaths.Home),
                                builder: (context) => MainRoute()),
                            (Route<dynamic> route) => false);
                      } catch (e) {
                        print(e);
                      }
                    },
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  _divider() {
    return Divider(
      height: 0.0,
      thickness: 8.0,
      color: Color(0xffF1F2F6),
    );
  }
}
