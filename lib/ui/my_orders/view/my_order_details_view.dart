//import 'package:cached_network_image/cached_network_image.dart';
import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/my_orders/model/my_orders_detail_model.dart';
import 'package:ulektz/ui/my_orders/view_model/my_orders_view_model.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/customer.dart';
import 'package:woocommerce/models/order.dart';
import 'package:woocommerce/models/products.dart';
import '../../../core/utils/ael_utils.dart';
import '../../base_widget.dart';
import 'package:ulektz/core/middleware.dart';

class MyOrdersDetailView extends StatefulWidget {
  final MyOrderDetailsViewArguments arguments;

  MyOrdersDetailView({this.arguments});

  @override
  _MyOrdersDetailViewState createState() => _MyOrdersDetailViewState();
}

class _MyOrdersDetailViewState extends State<MyOrdersDetailView> {
  var html;
  String imagePrefixPath = '';
  MiddleWare middleWare = MiddleWare();
  WooCustomer customer;
  double totalPrice = 0;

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
    List itemid = [];
    return Scaffold(
      appBar: AppBar(
        title: Text(middleWare.validString(widget.arguments.orderID.toString()),
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
      ),
      body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
        model: wooComApiHandler(),
        onModelReady: (model) async {
          await model.listallorders(widget.arguments.orderID);
          await model.getcustomerbyid();
          customer = model.result;
          for (int i = 0; i < model.customerOrder.lineItems.length; i++) {
            totalPrice = totalPrice +
                double.parse(model.customerOrder.lineItems[i].subtotal);
            showLog('$totalPrice');
            await model.getProductImageById(
                productid: model.customerOrder.lineItems[i].productId);
          }

          /*for (int i = 0; i <= widget.arguments.lineiterms.length; i++) {
            // showLog('forloop${myOrderList.lineItems[i].productId}');
            await model.getProductImageById(
                productid: widget.arguments.lineiterms[i].productId);
          }*/
          showLog('imgsrc${model.productById.id}');
          // for(int i=0; i<model.customerOrder.lineItems.length;i++){
          //   var id=model.customerOrder.lineItems[i].id;
          //   //itemid.add(model.customerOrder.lineItems[i].id);
          //   model.getProductImageById(id);
          //   showLog('imagesrc lenth${model.imagesrc.length}');
          // }
          // showLog('imagesrc lenth${model.imagesrc.length}');
          return true;
        },
        builder: (context, model, child) {
          return Builder(builder: (context1) {
            return Container(
              color: Theme.of(context).backgroundColor,
              child: model.state == ViewState.BUSY
                  ? showShimmerLoader()

                  // Container(
                  //         child: Center(
                  //           child: middleWare.circularProgressIndicator(
                  //             "Loading,Please Wait...",
                  //             middleWare.uiPacificBlueColor,
                  //             middleWare.uiNordicColor,
                  //           ),
                  //         ),
                  //       )
                  : Container(
                      color: Colors.white,
                      //Theme.of(context).dividerColor,
                      height: double.infinity,
                      child: model.customerOrder != null
                          ? SingleChildScrollView(
                              child: Padding(
                                  padding: const EdgeInsets.only(
                                      top: 10.0, right: 10, left: 10),
                                  child: Container(
                                    child: Column(
                                      children: [
                                        model.customerOrder.lineItems.isNotEmpty
                                            ? Column(
                                                children: [
                                                  Container(
                                                    height: 120,
                                                    width: double.infinity,
                                                    decoration: BoxDecoration(
                                                        color:
                                                            Color(0xffFFF7F1),
                                                        border: Border.all(
                                                            color: buttoncolor,
                                                            width: 1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5)),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Text('Order:',
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                    color: Color(
                                                                        0xff404653))),
                                                            Text(
                                                                '${model.customerOrder.status}',
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 16,
                                                                  color: Color(
                                                                      0xff404653),
                                                                )),
                                                          ],
                                                        ),
                                                        SizedBox(
                                                          height: 30,
                                                        ),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceEvenly,
                                                          children: [
                                                            Text(
                                                                model.customerOrder.lineItems
                                                                            .length >
                                                                        1
                                                                    ? '(Total : ${model.customerOrder.lineItems.length} items)'
                                                                    : '(Total : ${model.customerOrder.lineItems.length} item)',
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        14,
                                                                    color: Color(
                                                                        0xff404653))),
                                                            Text(
                                                                'Date : ${model.customerOrder.dateCreated}',
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        14,
                                                                    color: Color(
                                                                        0xff404653))),
                                                          ],
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 10,
                                                  ),
                                                  ListView.builder(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const ClampingScrollPhysics(),
                                                      itemCount: model
                                                          .customerOrder
                                                          .lineItems
                                                          .length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return Column(
                                                          children: [
                                                            _bookInfoItemView(
                                                              model.customerOrder
                                                                      .lineItems[
                                                                  index],
                                                              model
                                                                  .customerOrder,
                                                              index,
                                                              model,
                                                            ),
                                                            SizedBox(
                                                              height: 10,
                                                            )
                                                          ],
                                                        );
                                                      }),
                                                ],
                                              )
                                            : Container(),
                                        middleWare.putSizedBoxHeight(10.00),
                                        Container(
                                          width: double.infinity,
                                          color: Colors.white,
                                          child: Padding(
                                            padding: const EdgeInsets.all(5.0),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                getLabel("Order Details"),
                                                middleWare
                                                    .putSizedBoxHeight(15.00),
                                                getLabelValue(
                                                    "subtotal:",
                                                    model.customerOrder.total
                                                            .isEmpty
                                                        ? ''
                                                        : model.customerOrder
                                                                    .currency
                                                                    .toLowerCase() ==
                                                                "inr"
                                                            ? "\u20B9 ${totalPrice.toString()}"
                                                            : totalPrice
                                                                .toString()),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 10, bottom: 10),
                                                  child: Divider(
                                                    height: 0.0,
                                                    thickness: 1.0,
                                                    color: Colors.grey
                                                        .withOpacity(0.2),
                                                  ),
                                                ),
                                                getLabelValue(
                                                    "Shipping:",
                                                    model
                                                            .customerOrder
                                                            .shippingTotal
                                                            .isEmpty
                                                        ? ''
                                                        : model.customerOrder
                                                                    .currency
                                                                    .toLowerCase() ==
                                                                "inr"
                                                            ? "\u20B9 ${middleWare.validString(model.customerOrder.shippingTotal)}"
                                                            : middleWare
                                                                .validString(model
                                                                    .customerOrder
                                                                    .shippingTotal)),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 10, bottom: 10),
                                                  child: Divider(
                                                    height: 0.0,
                                                    thickness: 1.0,
                                                    color: Colors.grey
                                                        .withOpacity(0.2),
                                                  ),
                                                ),
                                                model.customerOrder.discountTotal=="0.00"
                                                    ? SizedBox(
                                                  height: 0,
                                                  width: 0,
                                                ) :
                                                Column(
                                                  children: [
                                                    getLabelValue(
                                                        "Discount:",
                                                        model.customerOrder
                                                            .currency
                                                            .toLowerCase() ==
                                                            "inr"
                                                            ? " - \u20B9 ${middleWare.validString(model.customerOrder.discountTotal)}"
                                                            : middleWare.validString(model
                                                            .customerOrder
                                                            .discountTotal)),
                                                    Padding(
                                                      padding:
                                                      const EdgeInsets
                                                          .only(
                                                          top: 10,
                                                          bottom: 10),
                                                      child: Divider(
                                                        height: 0.0,
                                                        thickness: 1.0,
                                                        color: Colors.grey
                                                            .withOpacity(
                                                            0.2),
                                                      ),
                                                    ),
                                                  ],
                                                ) ,
                                                model.customerOrder.feeLines
                                                        .isNotEmpty
                                                    ? Container(
                                                  height: model.customerOrder.feeLines.length*65.toDouble(),
                                                      child: ListView.builder(
                                                  itemCount: model.customerOrder.feeLines.length,
                                                      itemBuilder: (BuildContext context, int index) {
                                                        return Column(
                                                          children: [
                                                            getLabelValue(
                                                                model.customerOrder.feeLines[index].name == "Cash on delivery"
                                                                    ? ""
                                                                    : model.customerOrder.feeLines[index].name,
                                                                model.customerOrder.feeLines[index].name == "Cash on delivery"
                                                                    ? ""
                                                                    : (model.customerOrder.currency.toLowerCase() == "inr"
                                                                    ? "\u20B9 ${middleWare.validString(model.customerOrder.feeLines[index].total)}"
                                                                    : middleWare.validString(model.customerOrder.feeLines[index].total))
                                                            ),

                                                            Padding(
                                                              padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  top: 10,
                                                                  bottom: 10),
                                                              child: Divider(
                                                                height: 0.0,
                                                                thickness: 1.0,
                                                                color: Colors.grey
                                                                    .withOpacity(
                                                                    0.2),
                                                              ),
                                                            ),
                                                          ],
                                                        );
                                                      }
                                                      ),
                                                    )
                                                    : SizedBox(
                                                        height: 0,
                                                        width: 0,
                                                      ),
                                                getLabelValue(
                                                    "Payment Method:",
                                                    model
                                                            .customerOrder
                                                            .paymentMethodTitle
                                                            .isEmpty
                                                        ? ''
                                                        : middleWare
                                                            .validString(model
                                                                .customerOrder
                                                                .paymentMethodTitle)),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 10, bottom: 10),
                                                  child: Divider(
                                                    height: 0.0,
                                                    thickness: 1.0,
                                                    color: Colors.grey
                                                        .withOpacity(0.2),
                                                  ),
                                                ),
                                                getLabelValue(
                                                    "Total Amount:",
                                                    model.customerOrder.total
                                                            .isEmpty
                                                        ? ''
                                                        : model.customerOrder
                                                                    .currency
                                                                    .toLowerCase() ==
                                                                "inr"
                                                            ? "\u20B9 ${middleWare.validString(model.customerOrder.total)}"
                                                            : middleWare
                                                                .validString(model
                                                                    .customerOrder
                                                                    .total)),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 10, bottom: 10),
                                                  child: Divider(
                                                    height: 0.0,
                                                    thickness: 1.0,
                                                    color: Colors.grey
                                                        .withOpacity(0.2),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        middleWare.putSizedBoxHeight(10.00),
                                        Align(
                                          alignment: Alignment.topLeft,
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(left: 5),
                                            child: Text(
                                              'Billing Address:',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  color: newButtonColor,
                                                  fontSize: 15),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Container(
                                          alignment: Alignment.topLeft,
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(left: 10),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${ model.customerOrder.billing.firstName}  ${model.customerOrder.billing.lastName}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  model.customerOrder.billing.email,
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  '${model.customerOrder.billing.address1} , ${model.customerOrder.billing.address2}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  '${model.customerOrder.billing.city} , ${model.customerOrder.billing.state}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  '${model.customerOrder.billing.country} , ${model.customerOrder.billing.postcode}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  model.customerOrder.billing.phone,
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        middleWare.putSizedBoxHeight(20.00),
                                        Align(
                                          alignment: Alignment.topLeft,
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(left: 5),
                                            child: Text(
                                              'Shipping Address:',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  color: newButtonColor,
                                                  fontSize: 15),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                        middleWare.putSizedBoxHeight(10.00),
                                        Container(
                                          width: double.infinity,
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(left: 10),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${model.customerOrder.shipping.firstName} ${model.customerOrder.shipping.lastName}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  '${model.customerOrder.shipping.address1} , ${model.customerOrder.shipping.address2}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                Text(
                                                  '${model.customerOrder.shipping.city} , ${model.customerOrder.shipping.state}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Text(
                                                  '${model.customerOrder.shipping.country} , ${model.customerOrder.shipping.postcode}',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        middleWare.putSizedBoxHeight(20.00),
                                      ],
                                    ),
                                  )),
                            )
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
                                      "MyOrders details is empty",
                                      style: TextStyle(
                                          fontSize: 17.6,
                                          fontWeight: FontWeight.w300,
                                          color:
                                              Colors.black.withOpacity(0.45)),
                                    )
                                  ],
                                ),
                              ),
                            ),
                    ),
            );
          });
        },
      ),
    );
  }

  ///orderItemView
/*  _orderItemView(WooOrder myOrderDetailsList) {
    return Container(
      child: Column(
        children: [
          myOrderDetailsList.lineItems.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  itemCount:  myOrderDetailsList.lineItems.length,
                  itemBuilder: (context, index) {
                    return _bookInfoItemView(myOrderDetailsList.lineItems[index],myOrderDetailsList,);
                  })
              : Container(),
          middleWare.putSizedBoxHeight(10.00),
          Container(
            width: double.infinity,
            color: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [

                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: getLabel("Order Details"),
                ),
                Divider(
                  height: 0.0,
                  thickness: 1.0,
                  color: Colors.grey.withOpacity(0.2),
                ),

                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: getLabelValue("Payment Status:", middleWare.validString(myOrderDetailsList.status)),
                ),
                Padding(
                  padding: const EdgeInsets.only(left : 14.0),
                  child: Divider(
                    height: 0.0,
                    thickness: 1.0,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: getLabelValue(
                      "Transaction ID:",
                      middleWare.validString(myOrderDetailsList.transactionId)),
                ),
                Padding(
                  padding: const EdgeInsets.only(left : 14.0),
                  child: Divider(
                    height: 0.0,
                    thickness: 1.0,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: getLabelValue(
                      "Order ID:",
                      middleWare.validString(myOrderDetailsList.id.toString())),
                ),
                Padding(
                  padding: const EdgeInsets.only(left : 14.0),
                  child: Divider(
                    height: 0.0,
                    thickness: 1.0,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: getLabelValue(
                      "Order Date:",
                      middleWare.validString(myOrderDetailsList.dateCompletedGmt)),
                ),
                Padding(
                  padding: const EdgeInsets.only(left : 14.0),
                  child: Divider(
                    height: 0.0,
                    thickness: 1.0,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: getLabelValue(
                      "Total Amount:",
                      middleWare.validString(myOrderDetailsList.lineItems[0].price)),
                ),
                Padding(
                  padding: const EdgeInsets.only(left : 14.0),
                  child: Divider(
                    height: 0.0,
                    thickness: 1.0,
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }*/

  _bookInfoItemView(LineItems lineItem, WooOrder customerOrder, int index,
      wooComApiHandler model) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(width: 0.5, color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Container(
                  height: MediaQuery.of(context).size.height * 0.18,
                  width: MediaQuery.of(context).size.width * 0.28,
                  child: model.imagesrc.isNotEmpty
                      ?
                  Image.network(
                          model.imagesrc[index],
                          //'http://pragati.ulektz.com/wp-content/uploads/2022/05/9780070260962.jpg',
                          fit: BoxFit.fill,
                        )
                      : Icon(
                          Icons.image,
                          size: 60,
                        ),
                ),
                middleWare.putSizedBoxWidth(6.0),
                Container(
                  //  height:  MediaQuery.of(context).size.height * 0.2,
                  width: MediaQuery.of(context).size.width * 0.57,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        middleWare.validString(lineItem.name),
                        style: middleWare.customTextStyle(
                            14.00, Colors.black87, "Roboto", true),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text('quantity: ${lineItem.quantity}',
                          style: middleWare.customTextStyle(
                              12.00, Colors.black87, "Roboto", true)),
                      SizedBox(
                        height: 10,
                      ),
                      Text(
                          '${customerOrder.currency}' +
                              ':  ' +
                              '${lineItem.total}',
                          style: middleWare.customTextStyle(
                              12.00, Colors.black87, "Roboto", true)),
                      /*lineItem.metaData.isNotEmpty
                          ? lineItem.metaData[0].value
                                  .toString()
                                  .contains('ebook')
                              ? ElevatedButton(
                                  child: Text('Read Book'),
                                )
                              : SizedBox(
                                  height: 0,
                                )
                          : SizedBox(
                              height: 0,
                            )*/
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container getLabel(String strTitle) {
    try {
      return Container(
        child: Row(
          children: [
            Text(strTitle,
                textAlign: TextAlign.left,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    color: Colors.black)),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getLabelValue(String strLabel, String strValue) {
    try {
      return Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strLabel,
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: newButtonColor,
                  fontSize: 15),
            ),
            middleWare.putSizedBoxHeight(6.00),
            Text(strValue,
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: middleWare.validString(strValue).contains("Success")
                        ? Colors.green
                        : middleWare.validString(strValue).contains("Failure")
                            ? Colors.red
                            : Colors.black,
                    fontSize: 16)),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  showShimmerLoader() {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10, top: 10),
      child: Shimmer.fromColors(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                // width: 150.0,
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              ListView(
                shrinkWrap: true,
                children: [
                  Row(
                      //crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Expanded(
                          flex: 35,
                          child: Container(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  // width: 150.0,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(flex: 5, child: SizedBox()),
                        Expanded(
                          flex: 60,
                          child: Container(
                            alignment: Alignment.topLeft,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  // width: 150.0,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                Container(
                                  width: 150.0,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                Container(
                                  width: 150.0,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ]),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                      //crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Expanded(
                          flex: 35,
                          child: Container(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  // width: 150.0,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(flex: 5, child: SizedBox()),
                        Expanded(
                          flex: 60,
                          child: Container(
                            alignment: Alignment.topLeft,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  // width: 150.0,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                Container(
                                  width: 150.0,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                Container(
                                  width: 150.0,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ]),
                ],
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                // alignment: Alignment,
                width: 120.0,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                // alignment: Alignment,
                width: 150,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 15,
              ),
              Container(
                // alignment: Alignment,
                width: 150,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                // alignment: Alignment,
                width: 120.0,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                // alignment: Alignment,
                width: 120.0,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                // alignment: Alignment,
                width: double.infinity,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
              ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
        enabled: true,
        baseColor: Colors.grey[300],
        highlightColor: Colors.grey[100],
      ),
    );
  }
}

class MyOrderDetailsViewArguments {
  //String paymentID;
  int orderID;
  //List<LineItems> lineiterms;

  MyOrderDetailsViewArguments(
      {
      //this.paymentID,
      this.orderID,
      //this.lineiterms
      });
}
