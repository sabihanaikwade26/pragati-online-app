import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/orders/view_model/orders_view_model.dart';

import '../../base_widget.dart';

class OrdersView extends StatefulWidget {
  @override
  _OrdersViewState createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  OrdersViewModel model;
  ValueNotifier<String> totalCartItem = ValueNotifier('');
  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<String>(
            valueListenable: totalCartItem,
            builder: (context, value, child) {
              return Text(
                'Orders',
                style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.black
                        : Colors.white),
              );
            }),
        actions: <Widget>[
          Padding(
            padding:
                EdgeInsets.only(right: 10.0, bottom: 8.0, top: 8.0, left: 10.0),
            child: Material(
                shape: CircleBorder(),
                color: Theme.of(context).hoverColor,
                child: InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () {},
                  splashColor: Colors.grey.withOpacity(0.5),
                  child: Padding(
                    padding: const EdgeInsets.all(9.0),
                    child: Icon(
                      Icons.search,
                      size: 21,
                    ),
                  ),
                )),
          ),
        ],
      ),
      body: BaseWidget<OrdersViewModel>(
        model: OrdersViewModel(
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getOrdersData(context);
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
                    height: double.infinity,
                    child: SingleChildScrollView(
                      child: Column(
                        children: <Widget>[
                          _cartItemInnerView(context),
                          _cartItemInnerView2(context),
                          //_cartCheckoutView(model)
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }

  _cartItemInnerView(BuildContext context) {
    return InkWell(
      onTap: () {
        //TODO
      },
      child: Container(
          //color: Colors.white,
          color: Theme.of(context).backgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Padding(
                padding:
                    const EdgeInsets.only(top: 12.0, right: 12.0, left: 12.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Image.asset(
                        "assets/images/scratch_card.png",
                        height: 95.0,
                        width: 80.0,
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.tight,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 9.0, right: 9.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              "Transforms And Partial Differential Equation..",
                              /*maxLines: 1,*/
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 2.0, bottom: 3.0),
                              child: Opacity(
                                opacity: 0.6,
                                child: Text('MA6351',
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: Colors.black.withOpacity(0.6),
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3.0),
                              child: Text("\u20B988",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 17.0,
                                      color: Colors.red),
                                  overflow: TextOverflow.ellipsis),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3.0),
                              child: Text(
                                "TXN_ORD_1462879698",
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.50,
                                    color: Colors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                    top: 5.0, left: 102.0, right: 12.0, bottom: 15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      fit: FlexFit.tight,
                      child: Row(
                        /*mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,*/
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3.0),
                            child: Text("2020-05-10 16:59:21",
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.0,
                                    color: Colors.grey),
                                overflow: TextOverflow.ellipsis),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3.0),
                            child: Text(
                              "Success",
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13.50,
                                  color: Colors.green),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              getDivider(),
            ],
          )),
    );
  }

  _cartItemInnerView2(BuildContext context) {
    return InkWell(
      onTap: () {
        //TODO
      },
      child: Container(
          //color: Colors.white,
          color: Theme.of(context).backgroundColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Padding(
                padding:
                    const EdgeInsets.only(top: 12.0, right: 12.0, left: 12.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Image.asset(
                        "assets/images/scratch_card_points.png",
                        height: 95.0,
                        width: 80.0,
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.tight,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 9.0, right: 9.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              "Management Information Systems (OU)",
                              /*maxLines: 1,*/
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: 2.0, bottom: 3.0),
                              child: Opacity(
                                opacity: 0.6,
                                child: Text('B.com III-VI (O.U)',
                                    maxLines: 1,
                                    style: TextStyle(
                                        color: Colors.black.withOpacity(0.6),
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3.0),
                              child: Text("\u20B9130",
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 17.0,
                                      color: Colors.red),
                                  overflow: TextOverflow.ellipsis),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 3.0),
                              child: Text(
                                "TXN_ORD_1462879698",
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.50,
                                    color: Colors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                    top: 5.0, left: 102.0, right: 12.0, bottom: 15.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      fit: FlexFit.tight,
                      child: Row(
                        /*mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,*/
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3.0),
                            child: Text("2020-05-10 16:59:21",
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.0,
                                    color: Colors.grey),
                                overflow: TextOverflow.ellipsis),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3.0),
                            child: Text(
                              "Pending",
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13.50,
                                  color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              getDivider(),
            ],
          )),
    );
  }

  Container getDivider() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
            /*bottom: middleWare.minimumPadding,*/
          ),
          child: middleWare.putDivider(1.5, Colors.grey));
    } catch (e) {
      print(e);
    }
    return null;
  }
}
