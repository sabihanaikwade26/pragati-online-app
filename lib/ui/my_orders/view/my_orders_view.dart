import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/my_orders/view/my_order_details_view.dart';
//import 'package:ulektz/ui/my_orders/model/my_orders_model.dart';
import 'package:ulektz/ui/my_orders/view_model/my_orders_view_model.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/order.dart';

import '../../base_widget.dart';
import 'package:ulektz/core/middleware.dart';

class MyOrdersView extends StatefulWidget {
  @override
  _MyOrdersViewState createState() => _MyOrdersViewState();
}

class _MyOrdersViewState extends State<MyOrdersView> {
  MiddleWare middleWare = MiddleWare();
  // MyOrdersViewModel myOrdersViewModel;
  wooComApiHandler wooComApihandler = wooComApiHandler();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios_outlined)),
        actions: <Widget>[
          Padding(
            padding:
                EdgeInsets.only(right: 10.0, bottom: 8.0, top: 8.0, left: 10.0),
            child: Material(
                shape: CircleBorder(),
                color: Theme.of(context).hoverColor,
                child: InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () {
                    try {
                      //print('order list lenth${wooComApihandler.getMyOrderList.length}');
                      if (wooComApihandler.getMyOrderList.isNotEmpty) {
                        showSearch(
                            context: context,
                            delegate: EBooksSearch(
                                wooComApihandler.getMyOrderList,
                                wooComApihandler,
                                middleWare));
                      }
                    } catch (e) {
                      print(e);
                    }
                  },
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
        title: Text("My Orders",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
      ),
      body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
          model: wooComApiHandler(),
          onModelReady: (model) async {
            await model.getCustomerOrders();
            return true;
          },
          builder: (context, model, child) {
            wooComApihandler = model;
            return Container(
              color: Theme.of(context).backgroundColor,
              child: model.state == ViewState.BUSY
                  ?  showShimmerLoader()
              // Container(
              //         child: Center(
              //           child: middleWare.circularProgressIndicator(
              //             "Loading,Please Wait...",
              //             middleWare.uiPacificBlueColor,
              //             middleWare.uiNordicColor,
              //           ),
              //         ),
              //       )
                  : model.getMyOrderList.isNotEmpty
                      ? Container(
                          color: Theme.of(context).backgroundColor,
                          height: double.infinity,
                          child: SingleChildScrollView(
                            child: Container(
                              child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: model.getMyOrderList.length,
                                  itemBuilder: (context, index) {
                                    return _orderItemView(
                                        model.getMyOrderList[index],
                                        middleWare,
                                        wooComApihandler,
                                        context);
                                  }),
                            ),
                          ))
                      : Center(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 26.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                /*Image.asset(
                                      'assets/images/cart_empty_icon.png',
                                      width: 163,
                                      height: 163,
                                    ),*/
                                Text(
                                  "MyOrders is empty",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black.withOpacity(0.45)),
                                )
                              ],
                            ),
                          ),
                        ),
            );
          }),
    );
  }
  showShimmerLoader(){
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10,top: 10),
      child: Shimmer.fromColors(
        child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context,index){
              return Column(
                children: [
                  Column(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                             width: 120.0,
                            height: 15,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(8),
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(
                            height: 8,
                          ),
                          Container(
                             width: 150.0,
                            height: 15,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(8),
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(
                            height: 8,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 100.0,
                                height: 15,
                                decoration: BoxDecoration(
                                  borderRadius:
                                  BorderRadius.circular(10),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 10,),
                              Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: Container(
                                  alignment: Alignment.topLeft,
                                  width: 20.0,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                    BorderRadius.only(bottomRight: Radius.elliptical(15,10),topRight: Radius.elliptical(15,10)),
                                    color: Colors.white,
                                  ),),
                              )
                            ],
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Container(
                            alignment: Alignment.topLeft,
                            width: 100.0,
                            height: 20,
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(5),
                              color: Colors.white,
                            ),

                          ),


                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 20,),
                  Divider(height: 1,thickness: 1,),
                  SizedBox(height: 20,)
                ],
              );
            }),

        enabled: true,
        baseColor: Colors.grey[300],
        highlightColor: Colors.grey[100],
      ),
    );
  }
}

_orderItemView(WooOrder myOrderList, MiddleWare middleWare,
    wooComApiHandler wooComApihandler, BuildContext context) {
  return Padding(
    padding: const EdgeInsets.only(
      top: 13,
      left: 12,
      right: 12,
    ),
    child: InkWell(
      onTap: () {
        try {
          Navigator.pushNamed(context, RoutePaths.MyOrderDetails,
              arguments:MyOrderDetailsViewArguments(
                  orderID: myOrderList.id,
                      //lineiterms: myOrderList.lineItems
              )
          );
        } catch (e) {
          print(e);
        }
      },
      child: Container(
        decoration: BoxDecoration(
            color: Color(0xff0000000D),
            // Theme.of(context).brightness == Brightness.light
            //     ? Color(0xffE5EFFA)
            //     : Colors.blue.withOpacity(0.25),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(width: 1, color: Color(0xffE5E5E5))),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: [
                      Text(
                        '${myOrderList.id}',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.black),
                      ),

                      Text(
                        myOrderList.lineItems.length == 1
                            ? '(${myOrderList.lineItems.length} item)'
                            : '(${myOrderList.lineItems.length} items)',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    '${myOrderList.dateCreated.toString()}',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    '${middleWare.validString(myOrderList.status.substring(0, 1).toUpperCase() + myOrderList.status.substring(1))}',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w500,
                      color:myOrderList.status.toLowerCase().contains("completed")?Colors.green:
                      myOrderList.status.toLowerCase().contains("cancelled")?Colors.red:
                      myOrderList.status.toLowerCase().contains("pending")?Colors.red:
                      myOrderList.status.toLowerCase().contains("processing")?Colors.blue:
                      Colors.red,
                      // middleWare
                      //         .validString(myOrderList.status.toString())
                      //         .contains("success")
                      //     ? Colors.green
                      //     : middleWare
                      //     .validString(myOrderList.status.toString())
                      //     .contains("cancelled")?Colors.red:
                      // middleWare
                      //     .validString(myOrderList.status.toString())
                      //     .contains("pending")?Colors.red:
                      // middleWare
                      //     .validString(myOrderList.status.toString())
                      //     .contains("processing")?Colors.blue:'',
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    '${myOrderList.currency} ${myOrderList.total}',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54),
                  ),
                ],
              ),
              InkWell(
                onTap: ()
                {
                  Navigator.pushNamed(context, RoutePaths.MyOrderDetails,
                  arguments:MyOrderDetailsViewArguments(
                    orderID: myOrderList.id
                  )
                  );
                },
                child: Column(
                  children: [
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.black87,
                      size: 22,
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    ),
  );
}

class EBooksSearch extends SearchDelegate<String> {
  StreamController _bookStreamController =
      StreamController<List<WooOrder>>.broadcast();

  List<WooOrder> orderList;

  wooComApiHandler wooComApihandler;
  MiddleWare middleWare;

  EBooksSearch([this.orderList, this.wooComApihandler, this.middleWare])
      : super(
          searchFieldLabel: "Search By Id",
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.search,
        );

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: AnimatedIcon(
        icon: AnimatedIcons.menu_close,
        //color: Colors.black,
        progress: transitionAnimation,
      ),
      onPressed: () {
        close(context, null);
        _bookStreamController.close();
      },
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [];
  }

  @override
  Widget buildResults(BuildContext context) {
    return Container(
      color: Theme.of(context).backgroundColor,
      child: ListView(
        children: <Widget>[
          Container(
            height: 10.0,
            color: Theme.of(context).dividerColor,
          ),
          StreamBuilder<List<WooOrder>>(
            stream: _bookStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<WooOrder> results = snapShot.data
                    .where((book) =>
                        book.id.toString().toLowerCase().contains(query))
                    .toList();
                return _myOrderSearchList(results, context);
              } else {
                if (orderList.isNotEmpty) {
                  final List<WooOrder> results = orderList
                      .where((book) =>
                          book.id.toString().toLowerCase().contains(query))
                      .toList();
                  return _myOrderSearchList(results, context);
                } else {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              }
            },
          )
        ],
      ),
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    //return Theme.of(context);
    return ThemeData(
      primaryColor: Theme.of(context).backgroundColor,
      textTheme: TextTheme(
        headline6: Theme.of(context).textTheme.headline6,
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container(
      color: Theme.of(context).backgroundColor,
      child: ListView(
        children: <Widget>[
          Container(
            height: 10.0,
            color: Theme.of(context).dividerColor,
          ),
          StreamBuilder<List<WooOrder>>(
            stream: _bookStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<WooOrder> results = snapShot.data
                    .where((book) =>
                        book.id.toString().toLowerCase().contains(query))
                    .toList();
                return _myOrderSearchList(results, context);
              } else {
                if (orderList.isNotEmpty) {
                  final List<WooOrder> results = orderList
                      .where((book) =>
                          book.id.toString().toLowerCase().contains(query))
                      .toList();
                  return _myOrderSearchList(results, context);
                } else {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              }
            },
          )
        ],
      ),
    );
  }

  _myOrderSearchList(List<WooOrder> myOrderList, BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: middleWare.minimumPadding,
        right: middleWare.minimumPadding,
        bottom: middleWare.minimumPadding,
      ),
      child: ListView.builder(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          itemCount: myOrderList.length,
          itemBuilder: (BuildContext context, int index) => _orderItemView(
              myOrderList[index], middleWare, wooComApihandler, context)),
    );
  }
}
