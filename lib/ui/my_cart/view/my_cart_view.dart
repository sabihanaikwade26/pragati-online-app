import 'dart:async';
import 'dart:ui';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';
import 'package:ulektz/wooComm_ApiHandler/getBook_Type/model/getBook_type_model.dart';
import 'package:ulektz/wooComm_ApiHandler/getCart-Items/model/getCartItems-model.dart'
    as cartModelClass;
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';

class MyCartView extends StatefulWidget {
  final bool isBackArrow;

  MyCartView({this.isBackArrow});

  @override
  _CartBookState createState() => _CartBookState();
}

class _CartBookState extends State<MyCartView> {
  var _bookCartListKey = GlobalKey<AnimatedListState>();
  //MyCartViewModel model;
  wooComApiHandler wooComApihandler = wooComApiHandler();
  ValueNotifier<String> totalCartItem = ValueNotifier('');
  DataConnectionStatus dataConnectionStatus;
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();
  MiddleWare middleWare = MiddleWare();
  //int totalPrice=0;

  @override
  void initState() {
    super.initState();
    wooComApihandler.customeGetMyCartItems();
    wooComApihandler.getbooktype();
    //wooComApihandler.MyCartList[index].totals.lineSubtotal;
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      key: scaffoldKey,
      ///      drawer: AppDrawer(),
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Colors.black,
          //change your color here
        ),
        leading: widget.isBackArrow
            ? InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back_ios_outlined, size: 25))
            : null,
        automaticallyImplyLeading: widget.isBackArrow,
        elevation: 1,
        backgroundColor: Colors.white,
        title: ValueListenableBuilder<String>(
            valueListenable: totalCartItem,
            builder: (context, value, child) {
              return Text(
                /* value.isNotEmpty
                    ? "Shopping Cart (${totalCartItem.value})"
                    :*/
                'Shopping Cart',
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
            child: InkWell(
              borderRadius: BorderRadius.circular(50),
              onTap: () async {
                try {
                  //  await wooComApihandler.customeGetMyCartItems().then(
                  // (value) =>
                  wooComApihandler.MyCartList.isNotEmpty
                      ? showSearch(
                          context: context,
                          delegate: MyCartSearch(
                              wooComApihandler.MyCartList,
                              wooComApihandler,
                              _bookCartListKey,
                              scaffoldKey,
                              dataConnectionStatus))
                      : print('empty');
                  //);
                } catch (e) {
                  print(e);
                }
              },
              splashColor: Colors.grey.withOpacity(0.5),
              child: Padding(
                padding: const EdgeInsets.all(9.0),
                child: Icon(
                  Icons.search,
                  size: 30,
                ),
              ),
            ),
          ),
        ],
      ),
      body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
          model: wooComApiHandler(),
          onModelReady: (model) async {
            //    await model.getCartListForCheckout();
            await model.getbooktype();
            await model.customeGetMyCartItems();
            totalCartItem.value = model.MyCartList.length.toString();
            return true;
          },
          builder: (context, model, child) {
            //this.model = model;
            return model.state == ViewState.IDLE
                ? model.MyCartList.isNotEmpty
                    ? Stack(
                        children: [
                          _cartBookView(model),
                          _cartCheckoutView(model),

                          // ListView.builder(
                          //   itemCount: model.MyCartList.length,
                          //     itemBuilder: (context,index){
                          //      return _cartCheckoutView(model,index);
                          //     }
                          // ),
                        ],
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 26.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Image.asset(
                                'assets/images/cart_empty_icon.png',
                                width: 163,
                                height: 163,
                              ),
                              Text(
                                "Your cart is empty",
                                style: TextStyle(
                                    fontSize: 17.6,
                                    fontWeight: FontWeight.w300,
                                    color: Colors.black.withOpacity(0.45)),
                              )
                            ],
                          ),
                        ),
                      )
                : showShimmerLoader();
          }),
    );
  }

  showShimmerLoader() {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10, top: 10),
      child: Shimmer.fromColors(
        child: ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) {
              return Column(
                children: [
                  Column(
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
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      // width: 150.0,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 8,
                                    ),
                                    Container(
                                      // width: 150.0,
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
                                      alignment: Alignment.topLeft,
                                      width: 100.0,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          width: 100.0,
                                          height: 25,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 20),
                                          child: Container(
                                            alignment: Alignment.topLeft,
                                            width: 30.0,
                                            height: 30,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  )
                ],
              );
            }),
        enabled: true,
        baseColor: Colors.grey[300],
        highlightColor: Colors.grey[100],
      ),
    );
  }

  _cartBookView(wooComApiHandler model) {
    String baseImagePath = PreferenceConst.awsPath;

    return Padding(
      padding: const EdgeInsets.only(top: 10.0, right: 10, left: 10),
      child: ListView(
        physics: ClampingScrollPhysics(),
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Container(
              height: 40,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.all(Radius.circular(5.0))),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text(" Total Cart Count : "),
                    Text(model.MyCartList.length.toString())
                  ],
                ),
              ),
            ),
          ),
          Container(
            color: Colors.white,
            //Color(0xffF1F2F6),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 68.0),
              child: AnimatedList(
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                key: _bookCartListKey,
                initialItemCount: model.MyCartList.length,
                itemBuilder: (context, index, animation) {
                  return _cartItemView(
                    model.MyCartList,
                    model,
                    index,
                    context,
                    scaffoldKey,
                    dataConnectionStatus,
                    animation: animation,
                    bookCartListKey: _bookCartListKey,
                    isFromSearch: false,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  _cartCheckoutView(wooComApiHandler model) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: 75,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.only(left: 4.0, right: 4.0),
          child: Column(
            children: [
              Divider(
                height: 0.0,
                thickness: 1.0,
                color: Colors.black38.withOpacity(0.2),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        Text(
                          '${model.MyCartList[0].prices.currencySymbol}' +
                              " ${(int.parse(model.totalPrice.toString()) / 100).toStringAsFixed(2)}",
                          //(totalPrice.toString()),
                          // '${model.MyCartList[0].prices.currencySymbol}'+
                          //   " ${int.parse(totalPrice)/100}",
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 23.0,
                              color: Colors.orange[700]),
                        ),
                        Text(
                          "Total Price",
                          style: TextStyle(
                              //fontWeight: FontWeight.w500,
                              fontSize: 13.0,
                              color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 10, top: 10),
                    child: Container(
                      width: CustomAppTheme.fullWidth(context) * 0.50,
                      height: 40,
                      child: CustomRaisedButton(
                        text: "Checkout",
                        textColor: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        buttonColor: Colors.orange[700],
                        onPressed: () {
                          Navigator.pushNamed(
                              context, RoutePaths.PaymentCheckout);
                          // if(model.getcartForCheckout.shippingAddress.state.isNotEmpty &&
                          //     model.getcartForCheckout.shippingAddress.city.isNotEmpty&&
                          //     model.getcartForCheckout.shippingAddress.country.isNotEmpty&&
                          //     model.getcartForCheckout.billingAddress.state.isNotEmpty &&
                          //     model.getcartForCheckout.billingAddress.city.isNotEmpty&&
                          //     model.getcartForCheckout.billingAddress.country.isNotEmpty){
                          //   Navigator.pushNamed(
                          //       context, RoutePaths.PaymentCheckout);
                          // }else{
                          //   showAlertDialog(context,"Checkout","Shipping and Billing Adddress is Empty",(){
                          //     Navigator.pushReplacementNamed(context, RoutePaths.Addresstype);
                          //   });
                          // }
                        },
                      ),
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  showAlertDialog(
      BuildContext context, String title, String strMsg, onClickEvent) {
    showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
            contentPadding: EdgeInsets.zero,
            //shape: BoxDecoration(),
            content: Container(
              height: 205,
              width: double.infinity,
              //color: Colors.grey,
              child: Column(
                //  Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 60,),
                children: [
                  Container(
                    height: 80,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      //  color: Colors.greenAccent,
                      image: DecorationImage(
                          image: AssetImage(
                            'assets/images/pragatiBanner.png',
                          ),
                          fit: BoxFit.fill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(title,
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),

                  //   Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 30,),

                  Padding(
                    padding: const EdgeInsets.only(left: 25, right: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        strMsg,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black54,
                          //  fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 18,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      //backgroundColor: buttoncolor,
                      side: BorderSide(width: 1, color: buttoncolor),
                      primary: buttoncolor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 30, left: 30),
                      child: Text('Go'),
                    ),
                    onPressed: onClickEvent,
                  )
                ],
              ),
            ));
      },
    );
    // set up the button
  }
}

showBottomSheetForConfirmDelete(
    List<cartModelClass.GetCartItemsModel> MyCartList,
    wooComApiHandler model,
    BuildContext context,
    int index,
    GlobalKey<AnimatedListState> bookCartListKey,
    bool isFromSearch,
    GlobalKey<ScaffoldState> scaffoldKey,
    DataConnectionStatus dataConnectionStatus) async {
  showModalBottomSheet<bool>(
    isScrollControlled: true,
    context: context,
    isDismissible: false,
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
    ),
    builder: (BuildContext context) {
      return StatefulBuilder(builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          //padding: MediaQuery.of(context).viewInsets,
          child: Container(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        "Confirm",
                        style: TextStyle(
                            fontSize: 21, fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      'Are you sure do you want to delete from cart?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20),
                    ),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Container(
                      width: double.infinity,
                      height: 45,
                      child: RaisedButton(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        color: buttoncolor,
                        child: Text(
                          "YES",
                          style: TextStyle(fontSize: 17.2, color: Colors.white),
                        ),
                        onPressed: () async {

                          // var status =
                          Navigator.pop(context);

                          await model.deletCartItem(model.MyCartList[index].key)
                              .then((value) {

                          _getRefresh(model, index);
                              });

                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Container(
                      width: double.infinity,
                      height: 45,
                      child: FlatButton(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        color: Theme.of(context).hoverColor,
                        child: Text(
                          "NO",
                          style:
                              TextStyle(fontSize: 17.2, color: Colors.black87),
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 4),
                ],
              ),
            ),
          ),
        );
      });
    },
  );
}


_cartItemView(
    List<cartModelClass.GetCartItemsModel> MyCartList,
    wooComApiHandler model,
    int index,
    BuildContext context,
    GlobalKey<ScaffoldState> scaffoldKey,
    DataConnectionStatus dataConnectionStatus,
    {Animation<double> animation,
    GlobalKey<AnimatedListState> bookCartListKey,
    bool isFromSearch}) {
  return isFromSearch
      ? _cartItemInnerView(MyCartList, model, index, context, isFromSearch,
          bookCartListKey, scaffoldKey, dataConnectionStatus)
      : SizeTransition(
          sizeFactor: animation ?? 1,
          child: _cartItemInnerView(MyCartList, model, index, context,
              isFromSearch, bookCartListKey, scaffoldKey, dataConnectionStatus),
        );
}

Widget _cartItemInnerView(
    List<cartModelClass.GetCartItemsModel> MyCartList,
    wooComApiHandler model,
    int index,
    BuildContext context,
    bool isFromSearch,
    GlobalKey<AnimatedListState> bookCartListKey,
    GlobalKey<ScaffoldState> scaffoldKey,
    DataConnectionStatus dataConnectionStatus) {
  //String cartPrice=model.MyCartList[index].totals.lineSubtotal;
  return StatefulBuilder(
      builder: (modalContext, modalSetState) => InkWell(
            onTap: () {

            },
            child: Card(
              elevation: 1,
              child: Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border:
                          Border.all(width: 0.5, color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(4)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 12.0, right: 12.0, left: 12.0, bottom: 12.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Container(
                                width: 80,
                                child: Hero(
                                  tag: MyCartList[index].id,
                                  child: MyCartList[index].images.isEmpty
                                      ? Image.asset(
                                          'assets/images/pragati_empty_book.png',
                                          fit: BoxFit.fill,
                                        )
                                      : Container(
                                          child: Image.network(
                                              MyCartList[index].images[0].src),
                                        )

                                  ,
                                ),
                              ),
                            ),
                            Flexible(
                              fit: FlexFit.tight,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    left: 10.0, right: 10.0),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      MyCartList[index].name,
                                      maxLines: 2,
                                      style: TextStyle(
                                          color: Colors.black.withOpacity(.80),
                                          fontSize: 16.0,
                                          fontWeight: FontWeight.w400),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 5),
                                      child: Text(
                                        model.bookTypeList[index].key ==
                                                MyCartList[index].key
                                            ? model
                                                .bookTypeList[index].displayType
                                            : getbooktypetocheckout(
                                                model.bookTypeList,
                                                MyCartList[index]),
                                        style: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 13.4,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.max,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text(
                                              '${MyCartList[index].prices.currencySymbol}' +
                                                  '${(int.parse(model.MyCartList[index].totals.lineSubtotal) / 100).toStringAsFixed(2)}',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 16.0,
                                                  color: Colors.orange[700]),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 5.0),
                                              child: Text(
                                                MyCartList[index]
                                                                .prices
                                                                .regularPrice ==
                                                            null ||
                                                        MyCartList[index]
                                                                .totals
                                                                .lineSubtotal ==
                                                            MyCartList[index]
                                                                .totals
                                                                .lineTotal
                                                    ? ''
                                                    : model.MyCartList[index]
                                                                .quantity ==
                                                            1
                                                        ? '${MyCartList[index].prices.currencySymbol}' +
                                                            "${int.parse(model.MyCartList[index].totals.lineSubtotal) / 100}"
                                                        : '',
                                                style: TextStyle(
                                                    decoration: TextDecoration
                                                        .lineThrough,
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 14.0,
                                                    color: Colors.black54
                                                        .withOpacity(0.4)),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          height: 35,
                                          width: 90,
                                          decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              InkWell(
                                                onTap: () async {
                                                  modalSetState(() {
                                                    model.MyCartList[index]
                                                                .quantity >
                                                            1
                                                        ? model
                                                            .MyCartList[index]
                                                            .quantity--
                                                        : model
                                                            .MyCartList[index]
                                                            .quantity;
                                                    model
                                                        .updateCartItem(
                                                            model
                                                                .MyCartList[
                                                                    index]
                                                                .key,
                                                            model
                                                                .MyCartList[
                                                                    index]
                                                                .id,
                                                            model
                                                                .MyCartList[
                                                                    index]
                                                                .quantity)
                                                        .then((value) async {
                                                      _getRefresh(model, index);
                                                      //   model.MyCartList.clear();
                                                      //  model.customeGetMyCartItems();
                                                    });
                                                  });
                                                },
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  height: double.infinity,
                                                  width: 25,
                                                  decoration: BoxDecoration(
                                                      color: Colors
                                                          .grey.shade300,
                                                      borderRadius:
                                                          BorderRadius.only(
                                                              topLeft: Radius
                                                                  .circular(10),
                                                              bottomLeft:
                                                                  Radius
                                                                      .circular(
                                                                          10))),
                                                  child: Text(
                                                    '-',
                                                    style: TextStyle(
                                                        fontSize: 25,
                                                        color: Colors.black),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Text(
                                                    model.MyCartList[index]
                                                        .quantity
                                                        .toString(),
                                                    style: TextStyle(
                                                        fontSize: 18,
                                                        color: Colors.black)),
                                              ),
                                              InkWell(
                                                onTap: () async {
                                                  modalSetState(() {
                                                    model.MyCartList[index]
                                                        .quantity++;
                                                    model
                                                        .updateCartItem(
                                                            model
                                                                .MyCartList[
                                                                    index]
                                                                .key,
                                                            model
                                                                .MyCartList[
                                                                    index]
                                                                .id,
                                                            model
                                                                .MyCartList[
                                                                    index]
                                                                .quantity)
                                                        .then((value) async {
                                                      _getRefresh(model, index);
                                                    });
                                                  });
                                                },
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  height: double.infinity,
                                                  width: 25,
                                                  decoration: BoxDecoration(
                                                      color: Colors
                                                          .grey.shade300,
                                                      borderRadius:
                                                          BorderRadius.only(
                                                              topRight: Radius
                                                                  .circular(10),
                                                              bottomRight:
                                                                  Radius
                                                                      .circular(
                                                                          10))),
                                                  child: Text(
                                                    '+',
                                                    style: TextStyle(
                                                        fontSize: 20,
                                                        color: Colors.black),
                                                  ),
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                        !isFromSearch
                                            ? InkWell(
                                                onTap: () async {
                                                  if (dataConnectionStatus ==
                                                      DataConnectionStatus
                                                          .connected) {
                                                    //  model.deletCartItem(model.MyCartList[index].key);
                                                    showBottomSheetForConfirmDelete(
                                                        model.MyCartList,
                                                        model,
                                                        context,
                                                        index,
                                                        bookCartListKey,
                                                        isFromSearch,
                                                        scaffoldKey,
                                                        dataConnectionStatus);
                                                  } else {
                                                    showOfflineSnackBarUsingScaffoldKey(
                                                        context, scaffoldKey);
                                                  }
                                                },
                                                child:
                                                    // !cartInfo[index]
                                                    //         .isLoadDeleteProcess
                                                    //     ?
                                                    Padding(
                                                  padding:
                                                      const EdgeInsets.all(2.0),
                                                  child: Icon(
                                                    Icons.delete,
                                                    color: Colors.black38
                                                        .withOpacity(0.4),
                                                  ),
                                                )

                                                )
                                            : SizedBox(
                                                width: 0,
                                              ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  )),
            ),
          ));
}

String getbooktypetocheckout(
    List<Datum> bookTypeList, cartModelClass.GetCartItemsModel myCartList) {
  int index = bookTypeList.indexWhere((f) => f.key == myCartList.key);
  String booktype = bookTypeList[index].displayType;
  return booktype;
}

validString(String imagePath) {
  try {
    if (imagePath == null)
      return "";
    else if (imagePath.trim().isEmpty)
      return "";
    else
      return imagePath.trim();
  } catch (e) {
    print(e);
  }
  return "";
}

_getRefresh(wooComApiHandler model, int index) async {
  return {
    model.MyCartList.clear(),
    model.customeGetMyCartItems(),
  };
  //);
}

///MyCartSearch
class MyCartSearch extends SearchDelegate<MyCartView> {
  StreamController _cartStreamController =
      StreamController<List<cartModelClass.GetCartItemsModel>>.broadcast();
  // MyCartSearch({Key key, @required this.homePageState}) : super(key: key);
  var _bookCartListKey = GlobalKey<AnimatedListState>();
  List<cartModelClass.GetCartItemsModel> cartList;
  wooComApiHandler model;
  DataConnectionStatus dataConnectionStatus;
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();

  MyCartSearch([
    this.cartList,
    this.model,
    this._bookCartListKey,
    this.scaffoldKey,
    this.dataConnectionStatus,
  ]) : super(
          searchFieldLabel: "Search",
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.search,
        ) {
    //setValueIntoKey();
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: AnimatedIcon(
        icon: AnimatedIcons.menu_close,
        progress: transitionAnimation,
      ),
      onPressed: () {
        close(context, null);
        _cartStreamController.close();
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
          StreamBuilder<List<cartModelClass.GetCartItemsModel>>(
            stream: _cartStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<cartModelClass.GetCartItemsModel> results = snapShot
                    .data
                    .where((cart) =>
                        cart.name.toLowerCase().contains(query.toLowerCase()))
                    .toList();
                return _skillList(
                  results,
                );
              } else {
                if (cartList.isNotEmpty) {
                  final List<cartModelClass.GetCartItemsModel> results =
                      cartList
                          .where((cart) => cart.name
                              .toLowerCase()
                              .contains(query.toLowerCase()))
                          .toList();
                  return _skillList(results);
                } else {
                  return Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      primaryColor: Colors.white,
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
          StreamBuilder<List<cartModelClass.GetCartItemsModel>>(
            stream: _cartStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<cartModelClass.GetCartItemsModel> results = snapShot
                    .data
                    .where((cart) =>
                        cart.name.toLowerCase().contains(query.toLowerCase()))
                    .toList();
                return _skillList(results);
              } else {
                if (cartList.isNotEmpty) {
                  final List<cartModelClass.GetCartItemsModel> results =
                      cartList
                          .where((cart) => cart.name
                              .toLowerCase()
                              .contains(query.toLowerCase()))
                          .toList();
                  return _skillList(results);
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

  _skillList(List<cartModelClass.GetCartItemsModel> results) {
    return ListView.builder(
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      itemCount: results.length,
      itemBuilder: (context, index) {
        return _cartItemView(
            results, model, index, context, scaffoldKey, dataConnectionStatus,
            isFromSearch: true);
      },
    );
  }
}
