import 'dart:convert';
import 'dart:ui';
import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:crypto/crypto.dart';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/ui/payment/model/payment_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/WooOrderPayload/model/WooOrderPayload_Model.dart';
import 'package:ulektz/wooComm_ApiHandler/getBook_Type/model/getBook_type_model.dart';
import 'package:ulektz/wooComm_ApiHandler/getCart-Items/model/cartItemForCheckout-model.dart'
    as cartcheckout;
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import '../../../core/constants/shared_preference_const.dart';
import '../../../core/services/shared_preference_helper.dart';
import '../../base_widget.dart';
import '../../my_orders/view/my_order_details_view.dart';
import 'package:http/http.dart' as http;


class MyCheckoutView extends StatefulWidget {
  @override
  _CheckoutState createState() => _CheckoutState();
}

class _CheckoutState extends State<MyCheckoutView> {
  MiddleWare middleWare = MiddleWare();
  UlektzApis ulektzApis;
  List<TextEditingController> textEditingController = new List();
  bool walletApplyStatus = false;
  bool showWalletCheckBox = false;
  bool showcouponbox = false;
  wooComApiHandler model;
  AnimationController localAnimationController;
  bool couponErrorMessage = false;
  String couponErrorMsg = '';
  ScrollController scrollController = ScrollController();

  ///billing address
  final _couponFormkey = GlobalKey<FormState>();
  final _shippingFormkey = GlobalKey<FormState>();
  var _firstNameController = TextEditingController();
  var _lastNameController = TextEditingController();
  var _countryController = TextEditingController();
  var _streetController = TextEditingController();
  var _apartmentController = TextEditingController();
  var _townController = TextEditingController();
  var _stateController = TextEditingController();
  var _pinController = TextEditingController();
  var _orderNoteController = TextEditingController();
  var _couponController = TextEditingController();
  String countryValue = "";
  String stateValue = "";
  String cityValue = "";
  String address = "";
  int userid;
  bool isSelected = false;
  bool termsAndConditionNote = false;
  bool termAndCondition = false;
  List paymentType = [
    'credit card/Debit Card/NetBanking/Ipi/Mobile Wallets',
    'Cash on Delivery'
  ];
  //int value1=0;
  int paymentList = 0;
  bool expandContainer = false;
  bool codPrice = false;
  bool prePayDiscount = true;
  bool couponDiscount = false;
  String shippingType = '', currencySymbol = '';

  int prePay = 0;
  int shippingPrice = 0;
  List productId = [];
  List customerEmailId = [];
  String couponDescription = '';
  String couponCode;
  double couponAmount = 0.00;
  List couponMeta = [];
  String bookType = '';
  String getTypeOfBook = '';
  double ebookGST = 0.0, printGST = 0.0, bothGST = 0.0;

  ///razor pay
  Razorpay _razorpay;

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
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios_outlined)),
        titleSpacing: 2,
        title: Text(
          "Checkout",
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white),
        ),
      ),
      body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
          model: wooComApiHandler(),
          onModelReady: (model) async {
            await model.getgst();
            ebookGST =
                await PreferenceHelper.getDouble(PreferenceConst.ebookgst);
            showLog("ebookgst $ebookGST");
            printGST =
                await PreferenceHelper.getDouble(PreferenceConst.printgst);
            showLog("printGST $printGST");
            bothGST = await PreferenceHelper.getDouble(PreferenceConst.bothgst);
            showLog("bothGST $bothGST");
            await model.getCartListForCheckout();
            await model.getbooktype();
            for (int i = 0; i < model.bookTypeList.length; i++) {
              model.bookTypeList[i].type.contains("ebook")
                  ? setState(() {
                      bookType = "eBook";
                    })
                  : setState(() {
                      bookType = "print";
                    });
            }
            await model.getPaymentGateways(context);
            userid = await model.wooCommerce.fetchLoggedInUserId();
            showLog('userId $userid');
            _razorpay = Razorpay();
            _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
            _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
            _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
            _firstNameController.text =
                model.getcartForCheckout.shippingAddress.firstName;
            _lastNameController.text =
                model.getcartForCheckout.shippingAddress.lastName;
            _streetController.text =
                model.getcartForCheckout.shippingAddress.address1;
            _apartmentController.text =
                model.getcartForCheckout.shippingAddress.address2;
            _pinController.text =
                model.getcartForCheckout.shippingAddress.postcode;
            _countryController.text =
                model.getcartForCheckout.shippingAddress.country;
            _stateController.text =
                model.getcartForCheckout.shippingAddress.state;
            _townController.text =
                model.getcartForCheckout.shippingAddress.city;
            for (int i = 0;
                i < model.getcartForCheckout.shippingRates.length;
                i++) {
              for (int j = 0;
                  j <
                      model.getcartForCheckout.shippingRates[i].shippingRates
                          .length;
                  j++) {
                setState(() {
                  shippingType = model.getcartForCheckout.shippingRates[i]
                      .shippingRates[j].name;
                  currencySymbol = model.getcartForCheckout.shippingRates[i]
                      .shippingRates[j].currencySymbol;
                  shippingPrice = shippingPrice +
                      int.parse(model.getcartForCheckout.shippingRates[i]
                          .shippingRates[j].price);
                });
              }
            }
            for (int i = 0; i < model.getcartForCheckout.coupons.length; i++) {
              setState(() {
                prePay = prePay +
                    int.parse(model
                        .getcartForCheckout.coupons[i].totals.totalDiscount);
              });
            }
            return true;
          },
          builder: (context, model, child) {
            this.model = model;
            return Container(
              color: Theme.of(context).backgroundColor,
              child: model.state == ViewState.BUSY
                  ? showShimmerLoader()
                  : model.getcartForCheckout.items != null
                      ? Container(
                          color: Colors.white,
                          //Theme.of(context).dividerColor,
                          height: double.infinity,
                          child: model.getcartForCheckout.items.isNotEmpty
                              ? Column(
                                  children: <Widget>[
                                    Expanded(
                                      child: ListView(
                                        controller: scrollController,
                                        children: <Widget>[
                                          _checkoutListDetails(model),
                                          model.getcartForCheckout.coupons
                                                  .isEmpty
                                              ? _couponApplyView(model)
                                              : SizedBox(
                                                  height: 0,
                                                  width: 0,
                                                ),
                                          model.getcartForCheckout.shippingAddress.state.isNotEmpty &&
                                                  model
                                                      .getcartForCheckout
                                                      .shippingAddress
                                                      .city
                                                      .isNotEmpty &&
                                                  model
                                                      .getcartForCheckout
                                                      .shippingAddress
                                                      .country
                                                      .isNotEmpty &&
                                                  model
                                                      .getcartForCheckout
                                                      .billingAddress
                                                      .state
                                                      .isNotEmpty &&
                                                  model
                                                      .getcartForCheckout
                                                      .billingAddress
                                                      .city
                                                      .isNotEmpty &&
                                                  model
                                                      .getcartForCheckout
                                                      .billingAddress
                                                      .country
                                                      .isNotEmpty
                                              ? _billingAddress(model)
                                              : Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 25, bottom: 15),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceAround,
                                                    children: [
                                                      Text(
                                                          'Billing and Shipping Address is Empty',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500)),
                                                      InkWell(
                                                        onTap: () {
                                                          Navigator.pushNamed(
                                                              context,
                                                              RoutePaths
                                                                  .Addresstype);
                                                        },
                                                        child: Container(
                                                          alignment:
                                                              Alignment.center,
                                                          height: 30,
                                                          width: 50,
                                                          decoration: BoxDecoration(
                                                              color:
                                                                  buttoncolor,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          5)),
                                                          child: Text(
                                                            'GO',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white),
                                                          ),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          _pricedetails(
                                            model,
                                          ),
                                          SizedBox(
                                            height: 20,
                                          ),
                                          _paymentType(model),
                                          SizedBox(
                                            height: 20,
                                          ),
                                          _termAndCondition(),
                                          SizedBox(
                                            height: 20,
                                          ),
                                        ],
                                      ),
                                      //),
                                    ),
                                    _cartCheckoutView(model),
                                  ],
                                )
                              : Center(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 26.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Image.asset(
                                          'assets/images/cart_empty_icon.png',
                                          fit: BoxFit.fitHeight,
                                          height: 163,
                                        ),
                                        Text(
                                          "Your cart is empty",
                                          style: TextStyle(
                                              fontSize: 17.6,
                                              fontWeight: FontWeight.w300,
                                              color: Colors.black
                                                  .withOpacity(0.45)),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                        )
                      : Container(),
            );
          }),
    );
  }

  @override
  void dispose() {
    try {
      _firstNameController.dispose();
      _razorpay.clear();
      _lastNameController.dispose();
      _streetController.dispose();
      _apartmentController.dispose();
      _pinController.dispose();
      _countryController.dispose();
      _stateController.dispose();
      _townController.dispose();
      super.dispose();
      textEditingController.forEach((v) {
        v.dispose();
      });
    } catch (e) {}
  }

  _checkoutListDetails(wooComApiHandler model) {
    return Container(
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            alignment: FractionalOffset.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 15, top: 10, bottom: 10),
                  child: Text(
                    'Order Details',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListView.builder(
                      itemCount: model.getcartForCheckout.items.length,
                      shrinkWrap: true,
                      physics: ClampingScrollPhysics(),
                      itemBuilder: (BuildContext context, int index) {
                        textEditingController.add(new TextEditingController());
                        return Column(
                          children: [
                            itemView(
                                model, model.getcartForCheckout.items, index),
                            SizedBox(
                              height: 5,
                            ),
                          ],
                        );
                      },
                    ),

                    // SizedBox(
                    //   height: 30,
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _couponApplyView(wooComApiHandler model) {
    return Column(
      children: [
        SizedBox(
          height: 15,
        ),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Form(
                    key: _couponFormkey,
                    child: Container(
                      width: 130.00,
                      height: 39.5,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey,
                        ),
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(5),
                            bottomLeft: Radius.circular(5)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(
                            top: 8.0, bottom: 4.0, left: 10.0, right: 10.0),
                        child: TextFormField(
                          controller: _couponController,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 13.0,
                            color: Colors.black.withOpacity(0.9),
                          ),
                          // controller: textEditingController[generator],
                          decoration: InputDecoration(
                              hintText: "Coupon Code".toUpperCase(),
                              hintStyle: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 12.0,
                                color: Colors.black.withOpacity(0.5),
                              ),
                              border: InputBorder.none),
                          // validator: (value){
                          //   if (value.isEmpty) {
                          //           return 'Please enter the Mobile Number';
                          //         }
                          //   return null;
                          // },
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      try {
                        FocusScope.of(context).unfocus();
                        if (_couponController.text.isNotEmpty) {
                          model
                              .getCouponList(code: _couponController.text)
                              .then((value) async {
                            print('hlo');
                            if (model.couponList.isNotEmpty) {
                              print('hlo1');

                              ///expry date cheke
                              // if (model.couponList[0].status
                              //     .contains("publish")) {
                              //   print('hlo2');
                              //   productId.clear();
                              //   couponMeta.clear();
                              //   for (int i = 0;
                              //       i < model.getcartForCheckout.items.length;
                              //       i++) {
                              //     productId.add(
                              //         model.getcartForCheckout.items[i].id);
                              //   }

                                // for (int i = 0;
                                //     i < model.couponList[0].metaData.length;
                                //     i++) {
                                //   int authorIndex = model.couponList[i].metaData
                                //       .indexWhere((f) =>
                                //           f.key == "_wjecf_payment_methods");
                                //   if (authorIndex == -1) {
                                //     couponMeta.add("");
                                //     break;
                                //   } else {
                                //     String data = model.couponList[i]
                                //         .metaData[authorIndex].value
                                //         .toString();
                                //     String finaldata = data
                                //         .replaceAll("[", '')
                                //         .replaceAll("]", '');
                                //     couponMeta = finaldata.split(',');
                                //     print(
                                //         'couponMeta values ${couponMeta[0]} and ${couponMeta[1]}');
                                //     break;
                                //   }
                                // }

                                if (model.couponList[0].dateExpires != null) {
                                  final now = DateTime.now();
                                  DateTime now1 = DateTime.parse(
                                      model.couponList[0].dateExpires);
                                  bool isExpired = now1.isAfter(now);
                                  if (isExpired) {
                                    ///second level check
                                    print('level1 1');

                                    /// this cart iterm ids
                                    ///usage limit check
                                    if (model.couponList[0].usageLimit !=
                                        null) {
                                      print('level1 2');
                                      if (model.couponList[0].usageLimit >=
                                          model.couponList[0].usageCount) {
                                        print('level1 3');

                                        ///indivitual usage limit check
                                        if (model.couponList[0].individualUse) {
                                          print('level1 4');
                                          int userid = await model.wooCommerce
                                              .fetchLoggedInUserId();
                                          print('username$userid');
                                          print(
                                              'username${model.couponList[0].usedBy}');
                                          print(
                                              'usedby lenth${model.couponList[0].usedBy.length}');
                                          // identical(element, userid)
                                          final res = model.couponList[0].usedBy
                                                  .isNotEmpty
                                              ? model.couponList[0].usedBy
                                                  .map((element) =>
                                                      element.contains(
                                                              userid.toString())
                                                          ? 1
                                                          : 0)
                                                  .reduce((value, element) =>
                                                      value + element)
                                              : 0;
                                          print('res:$res');
                                          if (model.couponList[0]
                                                  .usageLimitPerUser >=
                                              res) {
                                            ///other conditions
                                            /// price limit ckek
                                            if (model.couponList[0]
                                                    .minimumAmount.isNotEmpty ||
                                                model.couponList[0]
                                                    .maximumAmount.isNotEmpty) {
                                              if (model.couponList[0]
                                                      .minimumAmount
                                                      .contains("0.00") &&
                                                  model.couponList[0]
                                                      .maximumAmount
                                                      .contains("0.00")) {
                                                if (model.couponList[0]
                                                    .productIds.isNotEmpty) {
                                                  if (model
                                                      .couponList[0].productIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    ///exclude product id check
                                                    if (model.couponList[0]
                                                        .excludeSaleItems) {
                                                      if (model.couponList[0]
                                                          .excludedProductIds
                                                          .any((item) =>
                                                              productId
                                                                  .contains(
                                                                      item))) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this copon not aplicable this coupon'),
                                                        );
                                                      } else {
                                                        ///email restriction check
                                                        if (model
                                                            .couponList[0]
                                                            .emailRestrictions
                                                            .isNotEmpty) {
                                                          if (model
                                                              .couponList[0]
                                                              .emailRestrictions
                                                              .contains(model
                                                                  .getcartForCheckout
                                                                  .billingAddress
                                                                  .email)) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'your email id not applicable  this coupon'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///product categories check
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .isNotEmpty) {
                                                              model
                                                                  .getProductCategoryName(
                                                                      productcategryId:
                                                                          productId)
                                                                  .then(
                                                                      (value) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .productCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  ///other contions
                                                                  /// product exclude categories check
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludeSaleItems) {
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .excludedProductCategories
                                                                        .any((item) => model
                                                                            .categoryName
                                                                            .contains(item))) {
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('this category type of books not appiled'),
                                                                      );
                                                                    } else {
                                                                      ///other contions
                                                                      ///all contion satisfied
                                                                      ///check discount type and reduce ammount
                                                                    }
                                                                  } else {
                                                                    ///other contions
                                                                  }
                                                                } else {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                }
                                                              });
                                                            } else {
                                                              ///other contions
                                                            }
                                                          }
                                                        } else {
                                                          ///other contions
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                print(
                                                                    'my cart product catergory is available so coupon valid');
                                                              } else {
                                                                print(
                                                                    'my cart product catergory inot available so coupon notvalid');
                                                              }
                                                            });
                                                          } else {
                                                            print(
                                                                'product category is empty');
                                                          }
                                                        }
                                                        print(
                                                            'exclude product are thre so coupon valid');
                                                      }
                                                    } else {
                                                      ///other conditions
                                                    }
                                                    // Lists have at least one common element
                                                  } else {
                                                    // Lists DON'T have any common element
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'product id is  not match so coupon not available'),
                                                    );
                                                  }
                                                } else {
                                                  print("coupon 1");
                                                  setState(() {
                                                    couponCode = model
                                                        .couponList[0].code;
                                                    couponDescription = model
                                                        .couponList[0]
                                                        .description;
                                                    if (model.couponList[0]
                                                        .discountType
                                                        .contains(
                                                            "fixed_cart")) {
                                                      couponAmount =
                                                          double.parse(model
                                                              .couponList[0]
                                                              .amount
                                                              .toString());
                                                      if (double.parse(model
                                                                  .getcartForCheckout
                                                                  .totals
                                                                  .totalItems
                                                                  .toString()) /
                                                              100 <
                                                          couponAmount) {
                                                        couponAmount =
                                                            double.parse(model
                                                                    .getcartForCheckout
                                                                    .totals
                                                                    .totalItems
                                                                    .toString()) /
                                                                100;
                                                      }
                                                    } else if (model
                                                        .couponList[0]
                                                        .discountType
                                                        .contains("percent")) {
                                                      couponAmount = ((int.parse(model
                                                                      .getcartForCheckout
                                                                      .totals
                                                                      .totalPrice) /
                                                                  100) /
                                                              100) *
                                                          double.parse(model
                                                              .couponList[0]
                                                              .amount);
                                                    } else {
                                                      couponAmount = (model
                                                              .getcartForCheckout
                                                              .items
                                                              .length *
                                                          double.parse(model
                                                              .couponList[0]
                                                              .amount));
                                                    }
                                                    couponDiscount = true;
                                                  });
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'coupon succesfully applied'),
                                                  );
                                                  productId.clear();

                                                  ///other conditions
                                                }
                                              } else {
                                                if (double.parse(model
                                                                .getcartForCheckout
                                                                .totals
                                                                .totalPrice) /
                                                            100 >=
                                                        double.parse(model
                                                            .couponList[0]
                                                            .minimumAmount) &&
                                                    double.parse(model
                                                                .getcartForCheckout
                                                                .totals
                                                                .totalPrice) /
                                                            100 <=
                                                        double.parse(model
                                                            .couponList[0]
                                                            .maximumAmount)) {
                                                  ///other conditions
                                                  /// product id check
                                                  print('level1 5');
                                                  if (model.couponList[0]
                                                      .productIds.isNotEmpty) {
                                                    if (model.couponList[0]
                                                        .productIds
                                                        .any((item) => productId
                                                            .contains(item))) {
                                                      ///exclude product id check
                                                      if (model.couponList[0]
                                                          .excludeSaleItems) {
                                                        if (model.couponList[0]
                                                            .excludedProductIds
                                                            .any((item) =>
                                                                productId
                                                                    .contains(
                                                                        item))) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'Sorry, this coupon is not applicable to selected products.'),
                                                          );
                                                        } else {
                                                          ///email restriction check
                                                          if (model
                                                              .couponList[0]
                                                              .emailRestrictions
                                                              .isNotEmpty) {
                                                            if (model
                                                                .couponList[0]
                                                                .emailRestrictions
                                                                .contains(model
                                                                    .getcartForCheckout
                                                                    .billingAddress
                                                                    .email)) {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'your email id not applicable  this coupon'),
                                                              );
                                                            } else {
                                                              ///other contions
                                                              ///product categories check
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .isNotEmpty) {
                                                                model
                                                                    .getProductCategoryName(
                                                                        productcategryId:
                                                                            productId)
                                                                    .then(
                                                                        (value) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .productCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    ///other contions
                                                                    /// product exclude categories check
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .excludeSaleItems) {
                                                                      if (model
                                                                          .couponList[
                                                                              0]
                                                                          .excludedProductCategories
                                                                          .any((item) => model
                                                                              .categoryName
                                                                              .contains(item))) {
                                                                        showSnackBar(
                                                                          context,
                                                                          content:
                                                                              Text('this category type of books not appiled'),
                                                                        );
                                                                      } else {
                                                                        ///other contions
                                                                        ///all contion satisfied
                                                                        ///check discount type and reduce ammount
                                                                      }
                                                                    } else {
                                                                      ///other contions
                                                                    }
                                                                  } else {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  }
                                                                });
                                                              } else {
                                                                ///other contions
                                                              }
                                                            }
                                                          } else {
                                                            ///other contions
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .isNotEmpty) {
                                                              model
                                                                  .getProductCategoryName(
                                                                      productcategryId:
                                                                          productId)
                                                                  .then(
                                                                      (value) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .productCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludeSaleItems) {
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .excludedProductCategories
                                                                        .any((item) => model
                                                                            .categoryName
                                                                            .contains(item))) {
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('this category type of books not appiled'),
                                                                      );
                                                                    } else {
                                                                      setState(
                                                                          () {
                                                                        print(
                                                                            "coupon 2");
                                                                        print(
                                                                            '${couponMeta.length}');
                                                                        couponCode = model
                                                                            .couponList[0]
                                                                            .code;
                                                                        couponDescription = model
                                                                            .couponList[0]
                                                                            .description;
                                                                        if (model
                                                                            .couponList[0]
                                                                            .discountType
                                                                            .contains("fixed_cart")) {
                                                                          couponAmount = double.parse(model
                                                                              .couponList[0]
                                                                              .amount
                                                                              .toString());
                                                                          if (double.parse(model.getcartForCheckout.totals.totalItems.toString()) / 100 <
                                                                              couponAmount) {
                                                                            couponAmount =
                                                                                double.parse(model.getcartForCheckout.totals.totalItems.toString()) / 100;
                                                                          }
                                                                        } else if (model
                                                                            .couponList[0]
                                                                            .discountType
                                                                            .contains("percent")) {
                                                                          couponAmount =
                                                                              ((int.parse(model.getcartForCheckout.totals.totalPrice) / 100) / 100) * double.parse(model.couponList[0].amount);
                                                                        } else {
                                                                          couponAmount =
                                                                              (model.getcartForCheckout.items.length * double.parse(model.couponList[0].amount));
                                                                        }
                                                                        couponDiscount =
                                                                            true;
                                                                      });
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('coupon succesfully applied'),
                                                                      );
                                                                      productId
                                                                          .clear();

                                                                      ///other contions
                                                                      ///all contion satisfied
                                                                      ///check discount type and reduce ammount
                                                                    }
                                                                  } else {
                                                                    ///other contions
                                                                  }
                                                                } else {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'Sorry, this coupon is not applicable to selected products categorie'),
                                                                  );
                                                                }
                                                              });
                                                            } else {
                                                              print(
                                                                  'product category is empty');
                                                            }
                                                          }
                                                        }
                                                      } else {
                                                        ///other conditions
                                                      }
                                                      // Lists have at least one common element
                                                    } else {
                                                      // Lists DON'T have any common element
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'product id is  not match so coupon not available'),
                                                      );
                                                    }
                                                  } else {
                                                    print('level1 6');

                                                    if (model.couponList[0]
                                                        .excludeSaleItems) {
                                                      if (model.couponList[0]
                                                          .excludedProductIds
                                                          .any((item) =>
                                                              productId
                                                                  .contains(
                                                                      item))) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this copon not aplicable this coupon'),
                                                        );
                                                      } else {
                                                        ///email restriction check
                                                        if (model
                                                            .couponList[0]
                                                            .emailRestrictions
                                                            .isNotEmpty) {
                                                          if (model
                                                              .couponList[0]
                                                              .emailRestrictions
                                                              .contains(model
                                                                  .getcartForCheckout
                                                                  .billingAddress
                                                                  .email)) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'your email id not applicable  this coupon'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///product categories check

                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .isNotEmpty) {
                                                              model
                                                                  .getProductCategoryName(
                                                                      productcategryId:
                                                                          productId)
                                                                  .then(
                                                                      (value) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .productCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  ///other contions
                                                                  /// product exclude categories check
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludeSaleItems) {
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .excludedProductCategories
                                                                        .any((item) => model
                                                                            .categoryName
                                                                            .contains(item))) {
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('this category type of books not appiled'),
                                                                      );
                                                                    } else {
                                                                      setState(
                                                                          () {
                                                                        print(
                                                                            "coupon 3");
                                                                        print(
                                                                            '${couponMeta.length}');
                                                                        couponCode = model
                                                                            .couponList[0]
                                                                            .code;
                                                                        couponDescription = model
                                                                            .couponList[0]
                                                                            .description;
                                                                        if (model
                                                                            .couponList[0]
                                                                            .discountType
                                                                            .contains("fixed_cart")) {
                                                                          couponAmount = double.parse(model
                                                                              .couponList[0]
                                                                              .amount
                                                                              .toString());
                                                                          if (double.parse(model.getcartForCheckout.totals.totalItems.toString()) / 100 <
                                                                              couponAmount) {
                                                                            couponAmount =
                                                                                double.parse(model.getcartForCheckout.totals.totalItems.toString()) / 100;
                                                                          }
                                                                        } else if (model
                                                                            .couponList[0]
                                                                            .discountType
                                                                            .contains("percent")) {
                                                                          couponAmount =
                                                                              ((int.parse(model.getcartForCheckout.totals.totalPrice) / 100) / 100) * double.parse(model.couponList[0].amount);
                                                                        } else {
                                                                          couponAmount =
                                                                              (model.getcartForCheckout.items.length * double.parse(model.couponList[0].amount));
                                                                        }
                                                                        couponDiscount =
                                                                            true;
                                                                      });
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('coupon succesfully applied'),
                                                                      );
                                                                      productId
                                                                          .clear();

                                                                      ///other contions
                                                                      ///all contion satisfied
                                                                      ///check discount type and reduce ammount
                                                                    }
                                                                  } else {
                                                                    ///other contions
                                                                  }
                                                                } else {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                }
                                                              });
                                                            } else {
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludeSaleItems) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludedProductCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                } else {
                                                                  print(
                                                                      "coupon 4");
                                                                  setState(() {
                                                                    //   couponMeta.forEach((item){
                                                                    //
                                                                    //     typedata.add(item);
                                                                    //     print('typedata:${typedata[0]}');
                                                                    // print('data:${item['razorpay']}');
                                                                    //   });

                                                                    couponCode = model
                                                                        .couponList[
                                                                            0]
                                                                        .code;
                                                                    couponDescription = model
                                                                        .couponList[
                                                                            0]
                                                                        .description;
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .discountType
                                                                        .contains(
                                                                            "fixed_cart")) {
                                                                      couponAmount = double.parse(model
                                                                          .couponList[
                                                                              0]
                                                                          .amount
                                                                          .toString());
                                                                      if (double.parse(model.getcartForCheckout.totals.totalItems.toString()) /
                                                                              100 <
                                                                          couponAmount) {
                                                                        couponAmount =
                                                                            double.parse(model.getcartForCheckout.totals.totalItems.toString()) /
                                                                                100;
                                                                      }
                                                                    } else if (model
                                                                        .couponList[
                                                                            0]
                                                                        .discountType
                                                                        .contains(
                                                                            "percent")) {
                                                                      couponAmount = ((int.parse(model.getcartForCheckout.totals.totalPrice) / 100) /
                                                                              100) *
                                                                          double.parse(model
                                                                              .couponList[0]
                                                                              .amount);
                                                                    } else {
                                                                      couponAmount = (model
                                                                              .getcartForCheckout
                                                                              .items
                                                                              .length *
                                                                          double.parse(model
                                                                              .couponList[0]
                                                                              .amount));
                                                                    }
                                                                    couponDiscount =
                                                                        true;
                                                                  });
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'coupon succesfully applied'),
                                                                  );
                                                                  productId
                                                                      .clear();

                                                                  ///other contions
                                                                  ///all contion satisfied
                                                                  ///check discount type and reduce ammount
                                                                }
                                                              } else {
                                                                print(
                                                                    "coupon 5");
                                                                setState(() {
                                                                  print(
                                                                      '${couponMeta.length}');
                                                                  couponCode = model
                                                                      .couponList[
                                                                          0]
                                                                      .code;
                                                                  couponDescription = model
                                                                      .couponList[
                                                                          0]
                                                                      .description;
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .discountType
                                                                      .contains(
                                                                          "fixed_cart")) {
                                                                    couponAmount = double.parse(model
                                                                        .couponList[
                                                                            0]
                                                                        .amount
                                                                        .toString());
                                                                    if (double.parse(model.getcartForCheckout.totals.totalItems.toString()) /
                                                                            100 <
                                                                        couponAmount) {
                                                                      couponAmount = double.parse(model
                                                                              .getcartForCheckout
                                                                              .totals
                                                                              .totalItems
                                                                              .toString()) /
                                                                          100;
                                                                    }
                                                                  } else if (model
                                                                      .couponList[
                                                                          0]
                                                                      .discountType
                                                                      .contains(
                                                                          "percent")) {
                                                                    couponAmount = ((int.parse(model.getcartForCheckout.totals.totalPrice) /
                                                                                100) /
                                                                            100) *
                                                                        double.parse(model
                                                                            .couponList[0]
                                                                            .amount);
                                                                  } else {
                                                                    couponAmount = (model
                                                                            .getcartForCheckout
                                                                            .items
                                                                            .length *
                                                                        double.parse(model
                                                                            .couponList[0]
                                                                            .amount));
                                                                  }
                                                                  couponDiscount =
                                                                      true;
                                                                });
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'coupon succesfully applied'),
                                                                );
                                                                productId
                                                                    .clear();

                                                                ///other contions
                                                              }

                                                              ///other contions
                                                            }
                                                          }
                                                        } else {
                                                          ///other contions
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludeSaleItems) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludedProductCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  } else {
                                                                    ///other contions
                                                                    ///all contion satisfied
                                                                    ///check discount type and reduce ammount
                                                                  }
                                                                } else {
                                                                  ///other contions
                                                                }
                                                              } else {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'my cart product catergory not available so coupon notvalid'),
                                                                );
                                                              }
                                                            });
                                                          } else {
                                                            if (model
                                                                .couponList[0]
                                                                .excludeSaleItems) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludedProductCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              } else {
                                                                print(
                                                                    'excludeSaleItems true');
                                                                setState(() {
                                                                  print(
                                                                      "coupon 6");
                                                                  couponCode = model
                                                                      .couponList[
                                                                          0]
                                                                      .code;
                                                                  couponDescription = model
                                                                      .couponList[
                                                                          0]
                                                                      .description;
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .discountType
                                                                      .contains(
                                                                          "fixed_cart")) {
                                                                    couponAmount = double.parse(model
                                                                        .couponList[
                                                                            0]
                                                                        .amount
                                                                        .toString());
                                                                    if (double.parse(model.getcartForCheckout.totals.totalItems.toString()) /
                                                                            100 <
                                                                        couponAmount) {
                                                                      couponAmount = double.parse(model
                                                                              .getcartForCheckout
                                                                              .totals
                                                                              .totalItems
                                                                              .toString()) /
                                                                          100;
                                                                    }
                                                                  } else if (model
                                                                      .couponList[
                                                                          0]
                                                                      .discountType
                                                                      .contains(
                                                                          "percent")) {
                                                                    couponAmount = ((int.parse(model.getcartForCheckout.totals.totalPrice) /
                                                                                100) /
                                                                            100) *
                                                                        double.parse(model
                                                                            .couponList[0]
                                                                            .amount);
                                                                  } else {
                                                                    couponAmount = (model
                                                                            .getcartForCheckout
                                                                            .items
                                                                            .length *
                                                                        double.parse(model
                                                                            .couponList[0]
                                                                            .amount));
                                                                  }
                                                                  couponDiscount =
                                                                      true;
                                                                });
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'coupon succesfully applied'),
                                                                );
                                                                productId
                                                                    .clear();

                                                                ///other contions
                                                                ///all contion satisfied
                                                                ///check discount type and reduce ammount
                                                              }
                                                            } else {
                                                              ///other contions
                                                            }
                                                          }
                                                        }
                                                      }
                                                    } else {
                                                      print('level1 7');
                                                      if (model
                                                          .couponList[0]
                                                          .emailRestrictions
                                                          .isNotEmpty) {
                                                        if (model.couponList[0]
                                                            .emailRestrictions
                                                            .contains(model
                                                                .getcartForCheckout
                                                                .billingAddress
                                                                .email)) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'your email id not applicable  this coupon'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///product categories check
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                ///other contions
                                                                /// product exclude categories check
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludeSaleItems) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludedProductCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  } else {
                                                                    ///other contions
                                                                    ///all contion satisfied
                                                                    ///check discount type and reduce ammount
                                                                  }
                                                                } else {
                                                                  ///other contions
                                                                }
                                                              } else {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              }
                                                            });
                                                          } else {
                                                            ///other contions
                                                          }
                                                        }
                                                      } else {
                                                        print('level1 8');

                                                        ///other contions
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludeSaleItems) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludedProductCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                } else {
                                                                  ///other contions
                                                                  ///all contion satisfied
                                                                  ///check discount type and reduce ammount
                                                                }
                                                              } else {
                                                                ///other contions
                                                              }
                                                            } else {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'my cart product catergory not available so coupon notvalid'),
                                                              );
                                                            }
                                                          });
                                                        } else {
                                                          print('level1 9');
                                                          if (model
                                                              .couponList[0]
                                                              .excludeSaleItems) {
                                                            if (model
                                                                .couponList[0]
                                                                .excludedProductCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            } else {
                                                              print(
                                                                  'excludeSaleItems true');
                                                              setState(() {
                                                                print(
                                                                    "coupon 7");
                                                                productId
                                                                    .clear();
                                                                couponCode = model
                                                                    .couponList[
                                                                        0]
                                                                    .code;
                                                                couponDescription = model
                                                                    .couponList[
                                                                        0]
                                                                    .description;
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .discountType
                                                                    .contains(
                                                                        "fixed_cart")) {
                                                                  couponAmount =
                                                                      double.parse(model
                                                                          .couponList[
                                                                              0]
                                                                          .amount
                                                                          .toString());
                                                                  if (double.parse(model
                                                                              .getcartForCheckout
                                                                              .totals
                                                                              .totalItems
                                                                              .toString()) /
                                                                          100 <
                                                                      couponAmount) {
                                                                    couponAmount = double.parse(model
                                                                            .getcartForCheckout
                                                                            .totals
                                                                            .totalItems
                                                                            .toString()) /
                                                                        100;
                                                                  }
                                                                } else if (model
                                                                    .couponList[
                                                                        0]
                                                                    .discountType
                                                                    .contains(
                                                                        "percent")) {
                                                                  couponAmount = ((int.parse(model.getcartForCheckout.totals.totalPrice) /
                                                                              100) /
                                                                          100) *
                                                                      double.parse(model
                                                                          .couponList[
                                                                              0]
                                                                          .amount);
                                                                } else {
                                                                  couponAmount = (model
                                                                          .getcartForCheckout
                                                                          .items
                                                                          .length *
                                                                      double.parse(model
                                                                          .couponList[
                                                                              0]
                                                                          .amount));
                                                                }
                                                                couponDiscount =
                                                                    true;
                                                              });
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'coupon succesfully applied'),
                                                              );
                                                              productId.clear();

                                                              ///other contions
                                                              ///all contion satisfied
                                                              ///check discount type and reduce ammount
                                                            }
                                                          } else {
                                                            print('level1 10');
                                                            print(
                                                                'excludeSaleItems true');
                                                            setState(() {
                                                              print("coupon 8");
                                                              productId.clear();
                                                              couponCode = model
                                                                  .couponList[0]
                                                                  .code;
                                                              couponDescription =
                                                                  model
                                                                      .couponList[
                                                                          0]
                                                                      .description;
                                                              if (model
                                                                  .couponList[0]
                                                                  .discountType
                                                                  .contains(
                                                                      "fixed_cart")) {
                                                                couponAmount = double
                                                                    .parse(model
                                                                        .couponList[
                                                                            0]
                                                                        .amount
                                                                        .toString());
                                                                if (double.parse(model
                                                                            .getcartForCheckout
                                                                            .totals
                                                                            .totalItems
                                                                            .toString()) /
                                                                        100 <
                                                                    couponAmount) {
                                                                  couponAmount = double.parse(model
                                                                          .getcartForCheckout
                                                                          .totals
                                                                          .totalItems
                                                                          .toString()) /
                                                                      100;
                                                                }
                                                              } else if (model
                                                                  .couponList[0]
                                                                  .discountType
                                                                  .contains(
                                                                      "percent")) {
                                                                couponAmount = ((int.parse(model.getcartForCheckout.totals.totalPrice) /
                                                                            100) /
                                                                        100) *
                                                                    double.parse(model
                                                                        .couponList[
                                                                            0]
                                                                        .amount);
                                                              } else {
                                                                couponAmount = (model
                                                                        .getcartForCheckout
                                                                        .items
                                                                        .length *
                                                                    double.parse(model
                                                                        .couponList[
                                                                            0]
                                                                        .amount));
                                                              }

                                                              couponDiscount =
                                                                  true;
                                                            });
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'coupon succesfully applied'),
                                                            );
                                                            productId.clear();

                                                            ///other contions
                                                            ///all contion satisfied
                                                            ///check discount type and reduce ammount
                                                            ///other contions
                                                          }
                                                        }
                                                      }

                                                      ///other conditions
                                                    }

                                                    ///other conditions
                                                  }
                                                } else {
                                                  showSnackBar(context,
                                                      content: Text(
                                                          ' this coupon is The minimum spend is${model.couponList[0].minimumAmount}'
                                                          'maximum spend is${model.couponList[0].maximumAmount}'));
                                                }
                                              }
                                            } else {
                                              ///other conditions
                                            }
                                          } else {
                                            showSnackBar(
                                              context,
                                              content: Text(
                                                  'Coupon usage limit has been reached.'),
                                            );
                                          }
                                        } else {
                                          ///other conditions
                                          if (model.couponList[0].minimumAmount
                                                  .isNotEmpty ||
                                              model.couponList[0].maximumAmount
                                                  .isNotEmpty) {
                                            if (model
                                                    .couponList[0].minimumAmount
                                                    .contains("0.00") &&
                                                model
                                                    .couponList[0].maximumAmount
                                                    .contains("0.00")) {
                                              if (model.couponList[0].productIds
                                                  .isNotEmpty) {
                                                if (model
                                                    .couponList[0].productIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  ///exclude product id check
                                                  if (model.couponList[0]
                                                      .excludeSaleItems) {
                                                    if (model.couponList[0]
                                                        .excludedProductIds
                                                        .any((item) => productId
                                                            .contains(item))) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this copon not aplicable this coupon'),
                                                      );
                                                    } else {
                                                      ///email restriction check
                                                      if (model
                                                          .couponList[0]
                                                          .emailRestrictions
                                                          .isNotEmpty) {
                                                        if (model.couponList[0]
                                                            .emailRestrictions
                                                            .contains(model
                                                                .getcartForCheckout
                                                                .billingAddress
                                                                .email)) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'your email id not applicable  this coupon'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///product categories check
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                ///other contions
                                                                /// product exclude categories check
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludeSaleItems) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludedProductCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  } else {
                                                                    ///other contions
                                                                    ///all contion satisfied
                                                                    ///check discount type and reduce ammount
                                                                  }
                                                                } else {
                                                                  ///other contions
                                                                }
                                                              } else {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              }
                                                            });
                                                          } else {
                                                            ///other contions
                                                          }
                                                        }
                                                      } else {
                                                        ///other contions
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              print(
                                                                  'my cart product catergory is available so coupon valid');
                                                            } else {
                                                              print(
                                                                  'my cart product catergory inot available so coupon notvalid');
                                                            }
                                                          });
                                                        } else {
                                                          print(
                                                              'product category is empty');
                                                        }
                                                      }
                                                      print(
                                                          'exclude product are thre so coupon valid');
                                                    }
                                                  } else {
                                                    ///other conditions
                                                  }
                                                  // Lists have at least one common element
                                                } else {
                                                  // Lists DON'T have any common element
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'product id is  not match so coupon not available'),
                                                  );
                                                }
                                              } else {
                                                setState(() {
                                                  print("coupon 9");
                                                  couponCode =
                                                      model.couponList[0].code;
                                                  couponDescription = model
                                                      .couponList[0]
                                                      .description;

                                                  if (model.couponList[0]
                                                      .discountType
                                                      .contains("fixed_cart")) {
                                                    couponAmount = double.parse(
                                                        model.couponList[0]
                                                            .amount
                                                            .toString());
                                                    if (double.parse(model
                                                                .getcartForCheckout
                                                                .totals
                                                                .totalItems
                                                                .toString()) /
                                                            100 <
                                                        couponAmount) {
                                                      couponAmount =
                                                          double.parse(model
                                                                  .getcartForCheckout
                                                                  .totals
                                                                  .totalItems
                                                                  .toString()) /
                                                              100;
                                                    }
                                                  } else if (model.couponList[0]
                                                      .discountType
                                                      .contains("percent")) {
                                                    couponAmount = ((int.parse(model
                                                                    .getcartForCheckout
                                                                    .totals
                                                                    .totalPrice) /
                                                                100) /
                                                            100) *
                                                        double.parse(model
                                                            .couponList[0]
                                                            .amount);
                                                  } else {
                                                    couponAmount = (model
                                                            .getcartForCheckout
                                                            .items
                                                            .length *
                                                        double.parse(model
                                                            .couponList[0]
                                                            .amount));
                                                  }
                                                  couponDiscount = true;
                                                });
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'coupon succesfully applied'),
                                                );
                                                productId.clear();

                                                ///other conditions
                                              }
                                            } else {
                                              if (double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalPrice) /
                                                          100 >=
                                                      double.parse(model
                                                          .couponList[0]
                                                          .minimumAmount) &&
                                                  double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalPrice) /
                                                          100 <=
                                                      double.parse(model
                                                          .couponList[0]
                                                          .maximumAmount)) {
                                                ///other conditions
                                                /// product id check
                                                if (model.couponList[0]
                                                    .productIds.isNotEmpty) {
                                                  if (model
                                                      .couponList[0].productIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    ///exclude product id check
                                                    if (model.couponList[0]
                                                        .excludeSaleItems) {
                                                      if (model.couponList[0]
                                                          .excludedProductIds
                                                          .any((item) =>
                                                              productId
                                                                  .contains(
                                                                      item))) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this copon not aplicable this coupon'),
                                                        );
                                                      } else {
                                                        ///email restriction check
                                                        if (model
                                                            .couponList[0]
                                                            .emailRestrictions
                                                            .isNotEmpty) {
                                                          if (model
                                                              .couponList[0]
                                                              .emailRestrictions
                                                              .contains(model
                                                                  .getcartForCheckout
                                                                  .billingAddress
                                                                  .email)) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'your email id not applicable  this coupon'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///product categories check
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .isNotEmpty) {
                                                              model
                                                                  .getProductCategoryName(
                                                                      productcategryId:
                                                                          productId)
                                                                  .then(
                                                                      (value) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .productCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  ///other contions
                                                                  /// product exclude categories check
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludeSaleItems) {
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .excludedProductCategories
                                                                        .any((item) => model
                                                                            .categoryName
                                                                            .contains(item))) {
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('this category type of books not appiled'),
                                                                      );
                                                                    } else {
                                                                      ///other contions
                                                                      ///all contion satisfied
                                                                      ///check discount type and reduce ammount
                                                                    }
                                                                  } else {
                                                                    ///other contions
                                                                  }
                                                                } else {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                }
                                                              });
                                                            } else {
                                                              ///other contions
                                                            }
                                                          }
                                                        } else {
                                                          ///other contions
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                print(
                                                                    'my cart product catergory is available so coupon valid');
                                                              } else {
                                                                print(
                                                                    'my cart product catergory inot available so coupon notvalid');
                                                              }
                                                            });
                                                          } else {
                                                            print(
                                                                'product category is empty');
                                                          }
                                                        }
                                                        print(
                                                            'exclude product are thre so coupon valid');
                                                      }
                                                    } else {
                                                      ///other conditions
                                                    }
                                                    // Lists have at least one common element
                                                  } else {
                                                    // Lists DON'T have any common element
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'product id is  not match so coupon not available'),
                                                    );
                                                  }
                                                } else {
                                                  ///other conditions
                                                }
                                              } else {
                                                showSnackBar(context,
                                                    content: Text(
                                                        'coupon amount ${model.couponList[0].minimumAmount}'
                                                        'between${model.couponList[0].maximumAmount}'));
                                              }
                                            }
                                          } else {
                                            ///other conditions
                                            if (model.couponList[0].productIds
                                                .isNotEmpty) {
                                              if (model.couponList[0].productIds
                                                  .any((item) => productId
                                                      .contains(item))) {
                                                ///exclude product id check
                                                if (model.couponList[0]
                                                    .excludeSaleItems) {
                                                  if (model.couponList[0]
                                                      .excludedProductIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'this copon not aplicable this coupon'),
                                                    );
                                                  } else {
                                                    ///email restriction check
                                                    if (model
                                                        .couponList[0]
                                                        .emailRestrictions
                                                        .isNotEmpty) {
                                                      if (model.couponList[0]
                                                          .emailRestrictions
                                                          .contains(model
                                                              .getcartForCheckout
                                                              .billingAddress
                                                              .email)) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'your email id not applicable  this coupon'),
                                                        );
                                                      } else {
                                                        ///other contions
                                                        ///product categories check
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              ///other contions
                                                              /// product exclude categories check
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludeSaleItems) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludedProductCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                } else {
                                                                  ///other contions
                                                                  ///all contion satisfied
                                                                  ///check discount type and reduce ammount
                                                                }
                                                              } else {
                                                                ///other contions
                                                              }
                                                            } else {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            }
                                                          });
                                                        } else {
                                                          ///other contions
                                                        }
                                                      }
                                                    } else {
                                                      ///other contions
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            print(
                                                                'my cart product catergory is available so coupon valid');
                                                          } else {
                                                            print(
                                                                'my cart product catergory inot available so coupon notvalid');
                                                          }
                                                        });
                                                      } else {
                                                        print(
                                                            'product category is empty');
                                                      }
                                                    }
                                                    print(
                                                        'exclude product are thre so coupon valid');
                                                  }
                                                } else {
                                                  ///other conditions
                                                }
                                                // Lists have at least one common element
                                              } else {
                                                // Lists DON'T have any common element
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'product id is  not match so coupon not available'),
                                                );
                                              }
                                            } else {
                                              ///other conditions
                                              if (model.couponList[0]
                                                  .excludeSaleItems) {
                                                if (model.couponList[0]
                                                    .excludedProductIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'this copon not aplicable this coupon'),
                                                  );
                                                } else {
                                                  ///email restriction check
                                                  if (model
                                                      .couponList[0]
                                                      .emailRestrictions
                                                      .isNotEmpty) {
                                                    if (model.couponList[0]
                                                        .emailRestrictions
                                                        .contains(model
                                                            .getcartForCheckout
                                                            .billingAddress
                                                            .email)) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'your email id not applicable  this coupon'),
                                                      );
                                                    } else {
                                                      ///other contions
                                                      ///product categories check
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            ///other contions
                                                            /// product exclude categories check
                                                            if (model
                                                                .couponList[0]
                                                                .excludeSaleItems) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludedProductCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              } else {
                                                                ///other contions
                                                                ///all contion satisfied
                                                                ///check discount type and reduce ammount
                                                              }
                                                            } else {
                                                              ///other contions
                                                            }
                                                          } else {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'this category type of books not appiled'),
                                                            );
                                                          }
                                                        });
                                                      } else {
                                                        ///other contions
                                                        if (model.couponList[0]
                                                            .excludeSaleItems) {
                                                          if (model
                                                              .couponList[0]
                                                              .excludedProductCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'this category type of books not appiled'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///all contion satisfied
                                                            ///check discount type and reduce ammount
                                                            print(
                                                                'satisfied given condition');
                                                          }
                                                        } else {
                                                          ///other contions
                                                        }
                                                      }
                                                    }
                                                  } else {
                                                    ///other contions
                                                    if (model
                                                        .couponList[0]
                                                        .productCategories
                                                        .isNotEmpty) {
                                                      model
                                                          .getProductCategoryName(
                                                              productcategryId:
                                                                  productId)
                                                          .then((value) {
                                                        if (model.couponList[0]
                                                            .productCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          print(
                                                              'my cart product catergory is available so coupon valid');
                                                        } else {
                                                          print(
                                                              'my cart product catergory inot available so coupon notvalid');
                                                        }
                                                      });
                                                    } else {
                                                      print(
                                                          'product category is empty');
                                                    }
                                                  }
                                                  print(
                                                      'exclude product are thre so coupon valid');
                                                }
                                              } else {
                                                ///other conditions
                                              }
                                            }
                                          }
                                        }
                                      } else {
                                        showSnackBar(
                                          context,
                                          content: Text('coupon Limit expried'),
                                        );
                                      }
                                    } else {
                                      ///other conditions
                                      print('level 2');
                                      if (model.couponList[0].individualUse) {
                                        int userid = await model.wooCommerce
                                            .fetchLoggedInUserId();
                                        int res = model.couponList[0].usedBy
                                            .map((element) =>
                                                element == userid ? 1 : 0)
                                            .reduce((value, element) =>
                                                value + element);
                                        //model.couponList[0].usedBy.toSet().toList();
                                        if (model.couponList[0]
                                                .usageLimitPerUser >=
                                            res) {
                                          ///other conditions
                                          /// price limit ckek
                                          if (model.couponList[0].minimumAmount
                                                  .isNotEmpty ||
                                              model.couponList[0].maximumAmount
                                                  .isNotEmpty) {
                                            if (model
                                                    .couponList[0].minimumAmount
                                                    .contains("0.00") &&
                                                model
                                                    .couponList[0].maximumAmount
                                                    .contains("0.00")) {
                                              if (model.couponList[0].productIds
                                                  .isNotEmpty) {
                                                if (model
                                                    .couponList[0].productIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  ///exclude product id check
                                                  if (model.couponList[0]
                                                      .excludeSaleItems) {
                                                    if (model.couponList[0]
                                                        .excludedProductIds
                                                        .any((item) => productId
                                                            .contains(item))) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this copon not aplicable this coupon'),
                                                      );
                                                    } else {
                                                      ///email restriction check
                                                      if (model
                                                          .couponList[0]
                                                          .emailRestrictions
                                                          .isNotEmpty) {
                                                        if (model.couponList[0]
                                                            .emailRestrictions
                                                            .contains(model
                                                                .getcartForCheckout
                                                                .billingAddress
                                                                .email)) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'your email id not applicable  this coupon'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///product categories check
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                ///other contions
                                                                /// product exclude categories check
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludeSaleItems) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludedProductCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  } else {
                                                                    ///other contions
                                                                    ///all contion satisfied
                                                                    ///check discount type and reduce ammount
                                                                  }
                                                                } else {
                                                                  ///other contions
                                                                }
                                                              } else {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              }
                                                            });
                                                          } else {
                                                            ///other contions
                                                          }
                                                        }
                                                      } else {
                                                        ///other contions
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              print(
                                                                  'my cart product catergory is available so coupon valid');
                                                            } else {
                                                              print(
                                                                  'my cart product catergory inot available so coupon notvalid');
                                                            }
                                                          });
                                                        } else {
                                                          print(
                                                              'product category is empty');
                                                        }
                                                      }
                                                      print(
                                                          'exclude product are thre so coupon valid');
                                                    }
                                                  } else {
                                                    ///other conditions
                                                  }
                                                  // Lists have at least one common element
                                                } else {
                                                  // Lists DON'T have any common element
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'product id is  not match so coupon not available'),
                                                  );
                                                }
                                              } else {
                                                setState(() {
                                                  print("coupon 10");
                                                  couponCode =
                                                      model.couponList[0].code;
                                                  couponDescription = model
                                                      .couponList[0]
                                                      .description;
                                                  if (model.couponList[0]
                                                      .discountType
                                                      .contains("fixed_cart")) {
                                                    couponAmount = double.parse(
                                                        model.couponList[0]
                                                            .amount
                                                            .toString());
                                                    if (double.parse(model
                                                                .getcartForCheckout
                                                                .totals
                                                                .totalItems
                                                                .toString()) /
                                                            100 <
                                                        couponAmount) {
                                                      couponAmount =
                                                          double.parse(model
                                                                  .getcartForCheckout
                                                                  .totals
                                                                  .totalItems
                                                                  .toString()) /
                                                              100;
                                                    }
                                                  } else if (model.couponList[0]
                                                      .discountType
                                                      .contains("percent")) {
                                                    couponAmount = ((int.parse(model
                                                                    .getcartForCheckout
                                                                    .totals
                                                                    .totalPrice) /
                                                                100) /
                                                            100) *
                                                        double.parse(model
                                                            .couponList[0]
                                                            .amount);
                                                  } else {
                                                    couponAmount = (model
                                                            .getcartForCheckout
                                                            .items
                                                            .length *
                                                        double.parse(model
                                                            .couponList[0]
                                                            .amount));
                                                  }
                                                  couponDiscount = true;
                                                });
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'coupon succesfully applied'),
                                                );
                                                productId.clear();

                                                ///other conditions
                                              }
                                            } else {
                                              if (double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalPrice) /
                                                          100 >=
                                                      double.parse(model
                                                          .couponList[0]
                                                          .minimumAmount) &&
                                                  double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalPrice) /
                                                          100 <=
                                                      double.parse(model
                                                          .couponList[0]
                                                          .maximumAmount)) {
                                                ///other conditions
                                                /// product id check
                                                if (model.couponList[0]
                                                    .productIds.isNotEmpty) {
                                                  if (model
                                                      .couponList[0].productIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    ///exclude product id check
                                                    if (model.couponList[0]
                                                        .excludeSaleItems) {
                                                      if (model.couponList[0]
                                                          .excludedProductIds
                                                          .any((item) =>
                                                              productId
                                                                  .contains(
                                                                      item))) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this copon not aplicable this coupon'),
                                                        );
                                                      } else {
                                                        ///email restriction check
                                                        if (model
                                                            .couponList[0]
                                                            .emailRestrictions
                                                            .isNotEmpty) {
                                                          if (model
                                                              .couponList[0]
                                                              .emailRestrictions
                                                              .contains(model
                                                                  .getcartForCheckout
                                                                  .billingAddress
                                                                  .email)) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'your email id not applicable  this coupon'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///product categories check
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .isNotEmpty) {
                                                              model
                                                                  .getProductCategoryName(
                                                                      productcategryId:
                                                                          productId)
                                                                  .then(
                                                                      (value) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .productCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  ///other contions
                                                                  /// product exclude categories check
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludeSaleItems) {
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .excludedProductCategories
                                                                        .any((item) => model
                                                                            .categoryName
                                                                            .contains(item))) {
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('this category type of books not appiled'),
                                                                      );
                                                                    } else {
                                                                      ///other contions
                                                                      ///all contion satisfied
                                                                      ///check discount type and reduce ammount
                                                                    }
                                                                  } else {
                                                                    ///other contions
                                                                  }
                                                                } else {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                }
                                                              });
                                                            } else {
                                                              ///other contions
                                                            }
                                                          }
                                                        } else {
                                                          ///other contions
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                print(
                                                                    'my cart product catergory is available so coupon valid');
                                                              } else {
                                                                print(
                                                                    'my cart product catergory inot available so coupon notvalid');
                                                              }
                                                            });
                                                          } else {
                                                            print(
                                                                'product category is empty');
                                                          }
                                                        }
                                                        print(
                                                            'exclude product are thre so coupon valid');
                                                      }
                                                    } else {
                                                      ///other conditions
                                                    }
                                                    // Lists have at least one common element
                                                  } else {
                                                    // Lists DON'T have any common element
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'product id is  not match so coupon not available'),
                                                    );
                                                  }
                                                } else {
                                                  ///other conditions
                                                }
                                              } else {
                                                showSnackBar(context,
                                                    content: Text(
                                                        'coupon amount ${model.couponList[0].minimumAmount}'
                                                        'between${model.couponList[0].maximumAmount}'));
                                              }
                                            }
                                          } else {
                                            ///other conditions
                                          }
                                        } else {
                                          showSnackBar(
                                            context,
                                            content:
                                                Text('user limit is completed'),
                                          );
                                        }
                                      } else {
                                        ///other conditions
                                        print('level 3');
                                        if (int.parse(model.couponList[0]
                                                    .minimumAmount) ==
                                                0 ||
                                            int.parse(model.couponList[0]
                                                    .maximumAmount) ==
                                                0) {
                                          if (double.parse(model
                                                          .getcartForCheckout
                                                          .totals
                                                          .totalPrice) /
                                                      100 >=
                                                  double.parse(model
                                                      .couponList[0]
                                                      .minimumAmount) &&
                                              double.parse(model
                                                          .getcartForCheckout
                                                          .totals
                                                          .totalPrice) /
                                                      100 <=
                                                  double.parse(model
                                                      .couponList[0]
                                                      .maximumAmount)) {
                                            ///other conditions
                                            /// product id check
                                            if (model.couponList[0].productIds
                                                .isNotEmpty) {
                                              if (model.couponList[0].productIds
                                                  .any((item) => productId
                                                      .contains(item))) {
                                                ///exclude product id check
                                                if (model.couponList[0]
                                                    .excludeSaleItems) {
                                                  if (model.couponList[0]
                                                      .excludedProductIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'this copon not aplicable this coupon'),
                                                    );
                                                  } else {
                                                    ///email restriction check
                                                    if (model
                                                        .couponList[0]
                                                        .emailRestrictions
                                                        .isNotEmpty) {
                                                      if (model.couponList[0]
                                                          .emailRestrictions
                                                          .contains(model
                                                              .getcartForCheckout
                                                              .billingAddress
                                                              .email)) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'your email id not applicable  this coupon'),
                                                        );
                                                      } else {
                                                        ///other contions
                                                        ///product categories check
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              ///other contions
                                                              /// product exclude categories check
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludeSaleItems) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludedProductCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                } else {
                                                                  ///other contions
                                                                  ///all contion satisfied
                                                                  ///check discount type and reduce ammount
                                                                }
                                                              } else {
                                                                ///other contions
                                                              }
                                                            } else {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            }
                                                          });
                                                        } else {
                                                          ///other contions
                                                        }
                                                      }
                                                    } else {
                                                      ///other contions
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            print(
                                                                'my cart product catergory is available so coupon valid');
                                                          } else {
                                                            print(
                                                                'my cart product catergory inot available so coupon notvalid');
                                                          }
                                                        });
                                                      } else {
                                                        print(
                                                            'product category is empty');
                                                      }
                                                    }
                                                    print(
                                                        'exclude product are thre so coupon valid');
                                                  }
                                                } else {
                                                  ///other conditions
                                                }
                                                // Lists have at least one common element
                                              } else {
                                                // Lists DON'T have any common element
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'product id is  not match so coupon not available'),
                                                );
                                              }
                                            } else {
                                              ///other conditions
                                            }
                                          } else {
                                            showSnackBar(context,
                                                content: Text(
                                                    'coupon amount ${model.couponList[0].minimumAmount}'
                                                    'between${model.couponList[0].maximumAmount}'));
                                          }
                                        } else {
                                          print('level 4');

                                          ///other conditions
                                          if (model.couponList[0].productIds
                                              .isNotEmpty) {
                                            if (model.couponList[0].productIds
                                                .any((item) =>
                                                    productId.contains(item))) {
                                              ///exclude product id check
                                              if (model.couponList[0]
                                                  .excludeSaleItems) {
                                                if (model.couponList[0]
                                                    .excludedProductIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'this copon not aplicable this coupon'),
                                                  );
                                                } else {
                                                  ///email restriction check
                                                  if (model
                                                      .couponList[0]
                                                      .emailRestrictions
                                                      .isNotEmpty) {
                                                    if (model.couponList[0]
                                                        .emailRestrictions
                                                        .contains(model
                                                            .getcartForCheckout
                                                            .billingAddress
                                                            .email)) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'your email id not applicable  this coupon'),
                                                      );
                                                    } else {
                                                      ///other contions
                                                      ///product categories check
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            ///other contions
                                                            /// product exclude categories check
                                                            if (model
                                                                .couponList[0]
                                                                .excludeSaleItems) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludedProductCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              } else {
                                                                ///other contions
                                                                ///all contion satisfied
                                                                ///check discount type and reduce ammount
                                                              }
                                                            } else {
                                                              ///other contions
                                                            }
                                                          } else {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'this category type of books not appiled'),
                                                            );
                                                          }
                                                        });
                                                      } else {
                                                        ///other contions
                                                      }
                                                    }
                                                  } else {
                                                    ///other contions
                                                    if (model
                                                        .couponList[0]
                                                        .productCategories
                                                        .isNotEmpty) {
                                                      model
                                                          .getProductCategoryName(
                                                              productcategryId:
                                                                  productId)
                                                          .then((value) {
                                                        if (model.couponList[0]
                                                            .productCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          print(
                                                              'my cart product catergory is available so coupon valid');
                                                        } else {
                                                          print(
                                                              'my cart product catergory inot available so coupon notvalid');
                                                        }
                                                      });
                                                    } else {
                                                      print(
                                                          'product category is empty');
                                                    }
                                                  }
                                                  print(
                                                      'exclude product are thre so coupon valid');
                                                }
                                              } else {
                                                ///other conditions
                                              }
                                              // Lists have at least one common element
                                            } else {
                                              // Lists DON'T have any common element
                                              showSnackBar(
                                                context,
                                                content: Text(
                                                    'product id is  not match so coupon not available'),
                                              );
                                            }
                                          } else {
                                            print('level 5');

                                            ///other conditions
                                            if (model.couponList[0]
                                                .excludeSaleItems) {
                                              if (model.couponList[0]
                                                  .excludedProductIds
                                                  .any((item) => productId
                                                      .contains(item))) {
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'this copon not aplicable this coupon'),
                                                );
                                              } else {
                                                ///email restriction check
                                                if (model
                                                    .couponList[0]
                                                    .emailRestrictions
                                                    .isNotEmpty) {
                                                  if (model.couponList[0]
                                                      .emailRestrictions
                                                      .contains(model
                                                          .getcartForCheckout
                                                          .billingAddress
                                                          .email)) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'your email id not applicable  this coupon'),
                                                    );
                                                  } else {
                                                    ///other contions
                                                    ///product categories check
                                                    if (model
                                                        .couponList[0]
                                                        .productCategories
                                                        .isNotEmpty) {
                                                      model
                                                          .getProductCategoryName(
                                                              productcategryId:
                                                                  productId)
                                                          .then((value) {
                                                        if (model.couponList[0]
                                                            .productCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          ///other contions
                                                          /// product exclude categories check
                                                          if (model
                                                              .couponList[0]
                                                              .excludeSaleItems) {
                                                            if (model
                                                                .couponList[0]
                                                                .excludedProductCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            } else {
                                                              ///other contions
                                                              ///all contion satisfied
                                                              ///check discount type and reduce ammount
                                                            }
                                                          } else {
                                                            ///other contions
                                                          }
                                                        } else {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'this category type of books not appiled'),
                                                          );
                                                        }
                                                      });
                                                    } else {
                                                      ///other contions
                                                      if (model.couponList[0]
                                                          .excludeSaleItems) {
                                                        if (model.couponList[0]
                                                            .excludedProductCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'this category type of books not appiled'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///all contion satisfied
                                                          ///check discount type and reduce ammount
                                                          print(
                                                              'satisfied given condition');
                                                        }
                                                      } else {
                                                        ///other contions
                                                      }
                                                    }
                                                  }
                                                } else {
                                                  ///other contions
                                                  if (model
                                                      .couponList[0]
                                                      .productCategories
                                                      .isNotEmpty) {
                                                    model
                                                        .getProductCategoryName(
                                                            productcategryId:
                                                                productId)
                                                        .then((value) {
                                                      if (model.couponList[0]
                                                          .productCategories
                                                          .any((item) => model
                                                              .categoryName
                                                              .contains(
                                                                  item))) {
                                                        print(
                                                            'my cart product catergory is available so coupon valid');
                                                      } else {
                                                        print(
                                                            'my cart product catergory inot available so coupon notvalid');
                                                      }
                                                    });
                                                  } else {
                                                    print(
                                                        'product category is empty');
                                                  }
                                                }
                                                print(
                                                    'exclude product are thre so coupon valid');
                                              }
                                            } else {
                                              print('level 6');
                                              if (model
                                                  .couponList[0]
                                                  .emailRestrictions
                                                  .isNotEmpty) {
                                                if (model.couponList[0]
                                                    .emailRestrictions
                                                    .contains(model
                                                        .getcartForCheckout
                                                        .billingAddress
                                                        .email)) {
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'your email id not applicable  this coupon'),
                                                  );
                                                } else {
                                                  ///other contions
                                                  ///product categories check
                                                  if (model
                                                      .couponList[0]
                                                      .productCategories
                                                      .isNotEmpty) {
                                                    model
                                                        .getProductCategoryName(
                                                            productcategryId:
                                                                productId)
                                                        .then((value) {
                                                      if (model.couponList[0]
                                                          .productCategories
                                                          .any((item) => model
                                                              .categoryName
                                                              .contains(
                                                                  item))) {
                                                        ///other contions
                                                        /// product exclude categories check
                                                        if (model.couponList[0]
                                                            .excludeSaleItems) {
                                                          if (model
                                                              .couponList[0]
                                                              .excludedProductCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'this category type of books not appiled'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///all contion satisfied
                                                            ///check discount type and reduce ammount
                                                          }
                                                        } else {
                                                          ///other contions
                                                        }
                                                      } else {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this category type of books not appiled'),
                                                        );
                                                      }
                                                    });
                                                  } else {
                                                    ///other contions
                                                    if (model.couponList[0]
                                                        .excludeSaleItems) {
                                                      if (model.couponList[0]
                                                          .excludedProductCategories
                                                          .any((item) => model
                                                              .categoryName
                                                              .contains(
                                                                  item))) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this category type of books not appiled'),
                                                        );
                                                      } else {
                                                        ///other contions
                                                        ///all contion satisfied
                                                        ///check discount type and reduce ammount
                                                        print(
                                                            'satisfied given condition');
                                                      }
                                                    } else {
                                                      ///other contions
                                                    }
                                                  }
                                                }
                                              } else {
                                                print('level 7');

                                                ///other contions
                                                if (model
                                                    .couponList[0]
                                                    .productCategories
                                                    .isNotEmpty) {
                                                  model
                                                      .getProductCategoryName(
                                                          productcategryId:
                                                              productId)
                                                      .then((value) {
                                                    if (model.couponList[0]
                                                        .productCategories
                                                        .any((item) => model
                                                            .categoryName
                                                            .contains(item))) {
                                                      print('level 8');
                                                      if (model.couponList[0]
                                                          .excludeSaleItems) {
                                                        if (model.couponList[0]
                                                            .excludedProductCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'this category type of books not appiled'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///all contion satisfied
                                                          ///check discount type and reduce ammount
                                                        }
                                                      } else {
                                                        print("coupon 11");
                                                        setState(() {
                                                          couponCode = model
                                                              .couponList[0]
                                                              .code;
                                                          couponDescription =
                                                              model
                                                                  .couponList[0]
                                                                  .description;
                                                          if (model
                                                              .couponList[0]
                                                              .discountType
                                                              .contains(
                                                                  "fixed_cart")) {
                                                            couponAmount = double
                                                                .parse(model
                                                                    .couponList[
                                                                        0]
                                                                    .amount
                                                                    .toString());
                                                            if (double.parse(model
                                                                        .getcartForCheckout
                                                                        .totals
                                                                        .totalItems
                                                                        .toString()) /
                                                                    100 <
                                                                couponAmount) {
                                                              couponAmount = double.parse(model
                                                                      .getcartForCheckout
                                                                      .totals
                                                                      .totalItems
                                                                      .toString()) /
                                                                  100;
                                                            }
                                                          } else if (model
                                                              .couponList[0]
                                                              .discountType
                                                              .contains(
                                                                  "percent")) {
                                                            couponAmount = ((int.parse(model
                                                                            .getcartForCheckout
                                                                            .totals
                                                                            .totalPrice) /
                                                                        100) /
                                                                    100) *
                                                                double.parse(model
                                                                    .couponList[
                                                                        0]
                                                                    .amount);
                                                          } else {
                                                            couponAmount = (model
                                                                    .getcartForCheckout
                                                                    .items
                                                                    .length *
                                                                double.parse(model
                                                                    .couponList[
                                                                        0]
                                                                    .amount));
                                                          }
                                                          couponDiscount = true;
                                                        });
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'coupon succesfully applied'),
                                                        );
                                                        productId.clear();

                                                        ///other contions
                                                        ///all contion satisfied
                                                        ///check discount type and reduce ammount
                                                      }
                                                    } else {
                                                      couponDiscount = false;
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'Sorry, this coupon is not applicable to selected products.'),
                                                      );
                                                    }
                                                  });
                                                } else {
                                                  print('level 8');
                                                  if (model.couponList[0]
                                                      .excludeSaleItems) {
                                                    if (model.couponList[0]
                                                        .excludedProductCategories
                                                        .any((item) => model
                                                            .categoryName
                                                            .contains(item))) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this category type of books not appiled'),
                                                      );
                                                    } else {
                                                      ///other contions
                                                      ///all contion satisfied
                                                      ///check discount type and reduce ammount
                                                    }
                                                  } else {
                                                    print('level 9');
                                                    //print('${(1500/100)*5}');
                                                    setState(() {
                                                      print("coupon 12");
                                                      print('hlo$couponMeta');
                                                      couponCode = model
                                                          .couponList[0].code;
                                                      couponDescription = model
                                                          .couponList[0]
                                                          .description;
                                                      if (model.couponList[0]
                                                          .discountType
                                                          .contains(
                                                              "fixed_cart")) {
                                                        couponAmount =
                                                            double.parse(model
                                                                .couponList[0]
                                                                .amount
                                                                .toString());
                                                        if (double.parse(model
                                                                    .getcartForCheckout
                                                                    .totals
                                                                    .totalItems
                                                                    .toString()) /
                                                                100 <
                                                            couponAmount) {
                                                          couponAmount =
                                                              double.parse(model
                                                                      .getcartForCheckout
                                                                      .totals
                                                                      .totalItems
                                                                      .toString()) /
                                                                  100;
                                                        }
                                                      } else if (model
                                                          .couponList[0]
                                                          .discountType
                                                          .contains(
                                                              "percent")) {
                                                        couponAmount = ((int.parse(model
                                                                        .getcartForCheckout
                                                                        .totals
                                                                        .totalPrice) /
                                                                    100) /
                                                                100) *
                                                            double.parse(model
                                                                .couponList[0]
                                                                .amount);
                                                      } else {
                                                        couponAmount = (model
                                                                .getcartForCheckout
                                                                .items
                                                                .length *
                                                            double.parse(model
                                                                .couponList[0]
                                                                .amount));
                                                      }
                                                      couponDiscount = true;
                                                    });
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'coupon succesfully applied'),
                                                    );
                                                    productId.clear();

                                                    ///other contions
                                                    ///all contion satisfied
                                                    ///check discount type and reduce ammount
                                                  }
                                                }
                                              }
                                            }
                                          }
                                        }
                                      }
                                    }
                                  } else {
                                    showSnackBar(
                                      context,
                                      content: Text('coupon date expried'),
                                    );
                                  }
                                } else {
                                  print('level 1');
                                  if (model.couponList[0].usageLimit != null) {
                                    if (model.couponList[0].usageLimit >=
                                        model.couponList[0].usageCount) {
                                      ///indivitual usage limit check
                                      if (model.couponList[0].individualUse) {
                                        int userid = await model.wooCommerce
                                            .fetchLoggedInUserId();
                                        int res = model.couponList[0].usedBy
                                            .map((element) =>
                                                element == userid ? 1 : 0)
                                            .reduce((value, element) =>
                                                value + element);
                                        //model.couponList[0].usedBy.toSet().toList();
                                        if (model.couponList[0]
                                                .usageLimitPerUser >=
                                            res) {
                                          ///other conditions
                                          /// price limit ckek
                                          if (model.couponList[0].minimumAmount
                                                  .isNotEmpty ||
                                              model.couponList[0].maximumAmount
                                                  .isNotEmpty) {
                                            if (model
                                                    .couponList[0].minimumAmount
                                                    .contains("0.00") &&
                                                model
                                                    .couponList[0].maximumAmount
                                                    .contains("0.00")) {
                                              if (model.couponList[0].productIds
                                                  .isNotEmpty) {
                                                if (model
                                                    .couponList[0].productIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  ///exclude product id check
                                                  if (model.couponList[0]
                                                      .excludeSaleItems) {
                                                    if (model.couponList[0]
                                                        .excludedProductIds
                                                        .any((item) => productId
                                                            .contains(item))) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this copon not aplicable this coupon'),
                                                      );
                                                    } else {
                                                      ///email restriction check
                                                      if (model
                                                          .couponList[0]
                                                          .emailRestrictions
                                                          .isNotEmpty) {
                                                        if (model.couponList[0]
                                                            .emailRestrictions
                                                            .contains(model
                                                                .getcartForCheckout
                                                                .billingAddress
                                                                .email)) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'your email id not applicable  this coupon'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///product categories check
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                ///other contions
                                                                /// product exclude categories check
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludeSaleItems) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludedProductCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  } else {
                                                                    ///other contions
                                                                    ///all contion satisfied
                                                                    ///check discount type and reduce ammount
                                                                  }
                                                                } else {
                                                                  ///other contions
                                                                }
                                                              } else {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              }
                                                            });
                                                          } else {
                                                            ///other contions
                                                          }
                                                        }
                                                      } else {
                                                        ///other contions
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              print(
                                                                  'my cart product catergory is available so coupon valid');
                                                            } else {
                                                              print(
                                                                  'my cart product catergory inot available so coupon notvalid');
                                                            }
                                                          });
                                                        } else {
                                                          print(
                                                              'product category is empty');
                                                        }
                                                      }
                                                      print(
                                                          'exclude product are thre so coupon valid');
                                                    }
                                                  } else {
                                                    ///other conditions
                                                  }
                                                  // Lists have at least one common element
                                                } else {
                                                  // Lists DON'T have any common element
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'product id is  not match so coupon not available'),
                                                  );
                                                }
                                              } else {
                                                setState(() {
                                                  print("coupon 13");
                                                  couponCode =
                                                      model.couponList[0].code;
                                                  couponDescription = model
                                                      .couponList[0]
                                                      .description;
                                                  if (model.couponList[0]
                                                      .discountType
                                                      .contains("fixed_cart")) {
                                                    couponAmount = double.parse(
                                                        model.couponList[0]
                                                            .amount
                                                            .toString());
                                                    if (double.parse(model
                                                                .getcartForCheckout
                                                                .totals
                                                                .totalItems
                                                                .toString()) /
                                                            100 <
                                                        couponAmount) {
                                                      couponAmount =
                                                          double.parse(model
                                                                  .getcartForCheckout
                                                                  .totals
                                                                  .totalItems
                                                                  .toString()) /
                                                              100;
                                                    }
                                                  } else if (model.couponList[0]
                                                      .discountType
                                                      .contains("percent")) {
                                                    couponAmount = ((int.parse(model
                                                                    .getcartForCheckout
                                                                    .totals
                                                                    .totalPrice) /
                                                                100) /
                                                            100) *
                                                        double.parse(model
                                                            .couponList[0]
                                                            .amount);
                                                  } else {
                                                    couponAmount = (model
                                                            .getcartForCheckout
                                                            .items
                                                            .length *
                                                        double.parse(model
                                                            .couponList[0]
                                                            .amount));
                                                  }
                                                  couponDiscount = true;
                                                });
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'coupon succesfully applied'),
                                                );
                                                productId.clear();

                                                ///other conditions
                                              }
                                            } else {
                                              if (double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalPrice) /
                                                          100 >=
                                                      double.parse(model
                                                          .couponList[0]
                                                          .minimumAmount) &&
                                                  double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalPrice) /
                                                          100 <=
                                                      double.parse(model
                                                          .couponList[0]
                                                          .maximumAmount)) {
                                                ///other conditions
                                                /// product id check
                                                if (model.couponList[0]
                                                    .productIds.isNotEmpty) {
                                                  if (model
                                                      .couponList[0].productIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    ///exclude product id check
                                                    if (model.couponList[0]
                                                        .excludeSaleItems) {
                                                      if (model.couponList[0]
                                                          .excludedProductIds
                                                          .any((item) =>
                                                              productId
                                                                  .contains(
                                                                      item))) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this copon not aplicable this coupon'),
                                                        );
                                                      } else {
                                                        ///email restriction check
                                                        if (model
                                                            .couponList[0]
                                                            .emailRestrictions
                                                            .isNotEmpty) {
                                                          if (model
                                                              .couponList[0]
                                                              .emailRestrictions
                                                              .contains(model
                                                                  .getcartForCheckout
                                                                  .billingAddress
                                                                  .email)) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'your email id not applicable  this coupon'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///product categories check
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .isNotEmpty) {
                                                              model
                                                                  .getProductCategoryName(
                                                                      productcategryId:
                                                                          productId)
                                                                  .then(
                                                                      (value) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .productCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  ///other contions
                                                                  /// product exclude categories check
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludeSaleItems) {
                                                                    if (model
                                                                        .couponList[
                                                                            0]
                                                                        .excludedProductCategories
                                                                        .any((item) => model
                                                                            .categoryName
                                                                            .contains(item))) {
                                                                      showSnackBar(
                                                                        context,
                                                                        content:
                                                                            Text('this category type of books not appiled'),
                                                                      );
                                                                    } else {
                                                                      ///other contions
                                                                      ///all contion satisfied
                                                                      ///check discount type and reduce ammount
                                                                    }
                                                                  } else {
                                                                    ///other contions
                                                                  }
                                                                } else {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                }
                                                              });
                                                            } else {
                                                              ///other contions
                                                            }
                                                          }
                                                        } else {
                                                          ///other contions
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                print(
                                                                    'my cart product catergory is available so coupon valid');
                                                              } else {
                                                                print(
                                                                    'my cart product catergory inot available so coupon notvalid');
                                                              }
                                                            });
                                                          } else {
                                                            print(
                                                                'product category is empty');
                                                          }
                                                        }
                                                        print(
                                                            'exclude product are thre so coupon valid');
                                                      }
                                                    } else {
                                                      ///other conditions
                                                    }
                                                    // Lists have at least one common element
                                                  } else {
                                                    // Lists DON'T have any common element
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'product id is  not match so coupon not available'),
                                                    );
                                                  }
                                                } else {
                                                  ///other conditions
                                                }
                                              } else {
                                                showSnackBar(context,
                                                    content: Text(
                                                        'coupon amount ${model.couponList[0].minimumAmount}'
                                                        'between${model.couponList[0].maximumAmount}'));
                                              }
                                            }
                                          } else {
                                            ///other conditions
                                          }
                                        } else {
                                          showSnackBar(
                                            context,
                                            content:
                                                Text('user limit is completed'),
                                          );
                                        }
                                      } else {
                                        ///other conditions
                                        if (model.couponList[0].minimumAmount
                                                .isNotEmpty ||
                                            model.couponList[0].maximumAmount
                                                .isNotEmpty) {
                                          if (model.couponList[0].minimumAmount
                                                  .contains("0.00") &&
                                              model.couponList[0].maximumAmount
                                                  .contains("0.00")) {
                                            if (model.couponList[0].productIds
                                                .isNotEmpty) {
                                              if (model.couponList[0].productIds
                                                  .any((item) => productId
                                                      .contains(item))) {
                                                ///exclude product id check
                                                if (model.couponList[0]
                                                    .excludeSaleItems) {
                                                  if (model.couponList[0]
                                                      .excludedProductIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'this copon not aplicable this coupon'),
                                                    );
                                                  } else {
                                                    ///email restriction check
                                                    if (model
                                                        .couponList[0]
                                                        .emailRestrictions
                                                        .isNotEmpty) {
                                                      if (model.couponList[0]
                                                          .emailRestrictions
                                                          .contains(model
                                                              .getcartForCheckout
                                                              .billingAddress
                                                              .email)) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'your email id not applicable  this coupon'),
                                                        );
                                                      } else {
                                                        ///other contions
                                                        ///product categories check
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              ///other contions
                                                              /// product exclude categories check
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludeSaleItems) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludedProductCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                } else {
                                                                  ///other contions
                                                                  ///all contion satisfied
                                                                  ///check discount type and reduce ammount
                                                                }
                                                              } else {
                                                                ///other contions
                                                              }
                                                            } else {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            }
                                                          });
                                                        } else {
                                                          ///other contions
                                                        }
                                                      }
                                                    } else {
                                                      ///other contions
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            print(
                                                                'my cart product catergory is available so coupon valid');
                                                          } else {
                                                            print(
                                                                'my cart product catergory inot available so coupon notvalid');
                                                          }
                                                        });
                                                      } else {
                                                        print(
                                                            'product category is empty');
                                                      }
                                                    }
                                                    print(
                                                        'exclude product are thre so coupon valid');
                                                  }
                                                } else {
                                                  ///other conditions
                                                }
                                                // Lists have at least one common element
                                              } else {
                                                // Lists DON'T have any common element
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'product id is  not match so coupon not available'),
                                                );
                                              }
                                            } else {
                                              setState(() {
                                                print("coupon 14");
                                                couponCode =
                                                    model.couponList[0].code;
                                                couponDescription = model
                                                    .couponList[0].description;
                                                if (model
                                                    .couponList[0].discountType
                                                    .contains("fixed_cart")) {
                                                  couponAmount = double.parse(
                                                      model.couponList[0].amount
                                                          .toString());
                                                  if (double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalItems
                                                              .toString()) /
                                                          100 <
                                                      couponAmount) {
                                                    couponAmount = double.parse(
                                                            model
                                                                .getcartForCheckout
                                                                .totals
                                                                .totalItems
                                                                .toString()) /
                                                        100;
                                                  }
                                                } else if (model
                                                    .couponList[0].discountType
                                                    .contains("percent")) {
                                                  couponAmount = ((int.parse(model
                                                                  .getcartForCheckout
                                                                  .totals
                                                                  .totalPrice) /
                                                              100) /
                                                          100) *
                                                      double.parse(model
                                                          .couponList[0]
                                                          .amount);
                                                } else {
                                                  couponAmount = (model
                                                          .getcartForCheckout
                                                          .items
                                                          .length *
                                                      double.parse(model
                                                          .couponList[0]
                                                          .amount));
                                                }
                                                couponDiscount = true;
                                              });
                                              showSnackBar(
                                                context,
                                                content: Text(
                                                    'coupon succesfully applied'),
                                              );
                                              productId.clear();

                                              ///other conditions
                                            }
                                          } else {
                                            if (double.parse(model
                                                            .getcartForCheckout
                                                            .totals
                                                            .totalPrice) /
                                                        100 >=
                                                    double.parse(model
                                                        .couponList[0]
                                                        .minimumAmount) &&
                                                double.parse(model
                                                            .getcartForCheckout
                                                            .totals
                                                            .totalPrice) /
                                                        100 <=
                                                    double.parse(model
                                                        .couponList[0]
                                                        .maximumAmount)) {
                                              ///other conditions
                                              /// product id check
                                              if (model.couponList[0].productIds
                                                  .isNotEmpty) {
                                                if (model
                                                    .couponList[0].productIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  ///exclude product id check
                                                  if (model.couponList[0]
                                                      .excludeSaleItems) {
                                                    if (model.couponList[0]
                                                        .excludedProductIds
                                                        .any((item) => productId
                                                            .contains(item))) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this copon not aplicable this coupon'),
                                                      );
                                                    } else {
                                                      ///email restriction check
                                                      if (model
                                                          .couponList[0]
                                                          .emailRestrictions
                                                          .isNotEmpty) {
                                                        if (model.couponList[0]
                                                            .emailRestrictions
                                                            .contains(model
                                                                .getcartForCheckout
                                                                .billingAddress
                                                                .email)) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'your email id not applicable  this coupon'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///product categories check
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                ///other contions
                                                                /// product exclude categories check
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludeSaleItems) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludedProductCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  } else {
                                                                    ///other contions
                                                                    ///all contion satisfied
                                                                    ///check discount type and reduce ammount
                                                                  }
                                                                } else {
                                                                  ///other contions
                                                                }
                                                              } else {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              }
                                                            });
                                                          } else {
                                                            ///other contions
                                                          }
                                                        }
                                                      } else {
                                                        ///other contions
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              print(
                                                                  'my cart product catergory is available so coupon valid');
                                                            } else {
                                                              print(
                                                                  'my cart product catergory inot available so coupon notvalid');
                                                            }
                                                          });
                                                        } else {
                                                          print(
                                                              'product category is empty');
                                                        }
                                                      }
                                                      print(
                                                          'exclude product are thre so coupon valid');
                                                    }
                                                  } else {
                                                    ///other conditions
                                                  }
                                                  // Lists have at least one common element
                                                } else {
                                                  // Lists DON'T have any common element
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'product id is  not match so coupon not available'),
                                                  );
                                                }
                                              } else {
                                                ///other conditions
                                              }
                                            } else {
                                              showSnackBar(context,
                                                  content: Text(
                                                      'coupon amount ${model.couponList[0].minimumAmount}'
                                                      'between${model.couponList[0].maximumAmount}'));
                                            }
                                          }
                                        } else {
                                          ///other conditions
                                          if (model.couponList[0].productIds
                                              .isNotEmpty) {
                                            if (model.couponList[0].productIds
                                                .any((item) =>
                                                    productId.contains(item))) {
                                              ///exclude product id check
                                              if (model.couponList[0]
                                                  .excludeSaleItems) {
                                                if (model.couponList[0]
                                                    .excludedProductIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'this copon not aplicable this coupon'),
                                                  );
                                                } else {
                                                  ///email restriction check
                                                  if (model
                                                      .couponList[0]
                                                      .emailRestrictions
                                                      .isNotEmpty) {
                                                    if (model.couponList[0]
                                                        .emailRestrictions
                                                        .contains(model
                                                            .getcartForCheckout
                                                            .billingAddress
                                                            .email)) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'your email id not applicable  this coupon'),
                                                      );
                                                    } else {
                                                      ///other contions
                                                      ///product categories check
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            ///other contions
                                                            /// product exclude categories check
                                                            if (model
                                                                .couponList[0]
                                                                .excludeSaleItems) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludedProductCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              } else {
                                                                ///other contions
                                                                ///all contion satisfied
                                                                ///check discount type and reduce ammount
                                                              }
                                                            } else {
                                                              ///other contions
                                                            }
                                                          } else {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'this category type of books not appiled'),
                                                            );
                                                          }
                                                        });
                                                      } else {
                                                        ///other contions
                                                      }
                                                    }
                                                  } else {
                                                    ///other contions
                                                    if (model
                                                        .couponList[0]
                                                        .productCategories
                                                        .isNotEmpty) {
                                                      model
                                                          .getProductCategoryName(
                                                              productcategryId:
                                                                  productId)
                                                          .then((value) {
                                                        if (model.couponList[0]
                                                            .productCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          print(
                                                              'my cart product catergory is available so coupon valid');
                                                        } else {
                                                          print(
                                                              'my cart product catergory inot available so coupon notvalid');
                                                        }
                                                      });
                                                    } else {
                                                      print(
                                                          'product category is empty');
                                                    }
                                                  }
                                                  print(
                                                      'exclude product are thre so coupon valid');
                                                }
                                              } else {
                                                ///other conditions
                                              }
                                              // Lists have at least one common element
                                            } else {
                                              // Lists DON'T have any common element
                                              showSnackBar(
                                                context,
                                                content: Text(
                                                    'product id is  not match so coupon not available'),
                                              );
                                            }
                                          } else {
                                            ///other conditions
                                            if (model.couponList[0]
                                                .excludeSaleItems) {
                                              if (model.couponList[0]
                                                  .excludedProductIds
                                                  .any((item) => productId
                                                      .contains(item))) {
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'this copon not aplicable this coupon'),
                                                );
                                              } else {
                                                ///email restriction check
                                                if (model
                                                    .couponList[0]
                                                    .emailRestrictions
                                                    .isNotEmpty) {
                                                  if (model.couponList[0]
                                                      .emailRestrictions
                                                      .contains(model
                                                          .getcartForCheckout
                                                          .billingAddress
                                                          .email)) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'your email id not applicable  this coupon'),
                                                    );
                                                  } else {
                                                    ///other contions
                                                    ///product categories check
                                                    if (model
                                                        .couponList[0]
                                                        .productCategories
                                                        .isNotEmpty) {
                                                      model
                                                          .getProductCategoryName(
                                                              productcategryId:
                                                                  productId)
                                                          .then((value) {
                                                        if (model.couponList[0]
                                                            .productCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          ///other contions
                                                          /// product exclude categories check
                                                          if (model
                                                              .couponList[0]
                                                              .excludeSaleItems) {
                                                            if (model
                                                                .couponList[0]
                                                                .excludedProductCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            } else {
                                                              ///other contions
                                                              ///all contion satisfied
                                                              ///check discount type and reduce ammount
                                                            }
                                                          } else {
                                                            ///other contions
                                                          }
                                                        } else {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'this category type of books not appiled'),
                                                          );
                                                        }
                                                      });
                                                    } else {
                                                      ///other contions
                                                      if (model.couponList[0]
                                                          .excludeSaleItems) {
                                                        if (model.couponList[0]
                                                            .excludedProductCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'this category type of books not appiled'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///all contion satisfied
                                                          ///check discount type and reduce ammount
                                                          print(
                                                              'satisfied given condition');
                                                        }
                                                      } else {
                                                        ///other contions
                                                      }
                                                    }
                                                  }
                                                } else {
                                                  ///other contions
                                                  if (model
                                                      .couponList[0]
                                                      .productCategories
                                                      .isNotEmpty) {
                                                    model
                                                        .getProductCategoryName(
                                                            productcategryId:
                                                                productId)
                                                        .then((value) {
                                                      if (model.couponList[0]
                                                          .productCategories
                                                          .any((item) => model
                                                              .categoryName
                                                              .contains(
                                                                  item))) {
                                                        print(
                                                            'my cart product catergory is available so coupon valid');
                                                      } else {
                                                        print(
                                                            'my cart product catergory inot available so coupon notvalid');
                                                      }
                                                    });
                                                  } else {
                                                    print(
                                                        'product category is empty');
                                                  }
                                                }
                                                print(
                                                    'exclude product are thre so coupon valid');
                                              }
                                            } else {
                                              ///other conditions
                                            }
                                          }
                                        }
                                      }
                                    } else {
                                      showSnackBar(
                                        context,
                                        content: Text('coupon Limit expried'),
                                      );
                                    }
                                  } else {
                                    ///other conditions
                                    print('level 2');
                                    if (model.couponList[0].individualUse) {
                                      int userid = await model.wooCommerce
                                          .fetchLoggedInUserId();
                                      int res = model.couponList[0].usedBy
                                          .map((element) =>
                                              element == userid ? 1 : 0)
                                          .reduce((value, element) =>
                                              value + element);
                                      //model.couponList[0].usedBy.toSet().toList();
                                      if (model.couponList[0]
                                              .usageLimitPerUser >=
                                          res) {
                                        ///other conditions
                                        /// price limit ckek
                                        if (model.couponList[0].minimumAmount
                                                .isNotEmpty ||
                                            model.couponList[0].maximumAmount
                                                .isNotEmpty) {
                                          if (model.couponList[0].minimumAmount
                                                  .contains("0.00") &&
                                              model.couponList[0].maximumAmount
                                                  .contains("0.00")) {
                                            if (model.couponList[0].productIds
                                                .isNotEmpty) {
                                              if (model.couponList[0].productIds
                                                  .any((item) => productId
                                                      .contains(item))) {
                                                ///exclude product id check
                                                if (model.couponList[0]
                                                    .excludeSaleItems) {
                                                  if (model.couponList[0]
                                                      .excludedProductIds
                                                      .any((item) => productId
                                                          .contains(item))) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'this copon not aplicable this coupon'),
                                                    );
                                                  } else {
                                                    ///email restriction check
                                                    if (model
                                                        .couponList[0]
                                                        .emailRestrictions
                                                        .isNotEmpty) {
                                                      if (model.couponList[0]
                                                          .emailRestrictions
                                                          .contains(model
                                                              .getcartForCheckout
                                                              .billingAddress
                                                              .email)) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'your email id not applicable  this coupon'),
                                                        );
                                                      } else {
                                                        ///other contions
                                                        ///product categories check
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              ///other contions
                                                              /// product exclude categories check
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludeSaleItems) {
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludedProductCategories
                                                                    .any((item) => model
                                                                        .categoryName
                                                                        .contains(
                                                                            item))) {
                                                                  showSnackBar(
                                                                    context,
                                                                    content: Text(
                                                                        'this category type of books not appiled'),
                                                                  );
                                                                } else {
                                                                  ///other contions
                                                                  ///all contion satisfied
                                                                  ///check discount type and reduce ammount
                                                                }
                                                              } else {
                                                                ///other contions
                                                              }
                                                            } else {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            }
                                                          });
                                                        } else {
                                                          ///other contions
                                                        }
                                                      }
                                                    } else {
                                                      ///other contions
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            print(
                                                                'my cart product catergory is available so coupon valid');
                                                          } else {
                                                            print(
                                                                'my cart product catergory inot available so coupon notvalid');
                                                          }
                                                        });
                                                      } else {
                                                        print(
                                                            'product category is empty');
                                                      }
                                                    }
                                                    print(
                                                        'exclude product are thre so coupon valid');
                                                  }
                                                } else {
                                                  ///other conditions
                                                }
                                                // Lists have at least one common element
                                              } else {
                                                // Lists DON'T have any common element
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'product id is  not match so coupon not available'),
                                                );
                                              }
                                            } else {
                                              setState(() {
                                                print("coupon 15");
                                                couponCode =
                                                    model.couponList[0].code;
                                                couponDescription = model
                                                    .couponList[0].description;
                                                if (model
                                                    .couponList[0].discountType
                                                    .contains("fixed_cart")) {
                                                  couponAmount = double.parse(
                                                      model.couponList[0].amount
                                                          .toString());
                                                  if (double.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalItems
                                                              .toString()) /
                                                          100 <
                                                      couponAmount) {
                                                    couponAmount = double.parse(
                                                            model
                                                                .getcartForCheckout
                                                                .totals
                                                                .totalItems
                                                                .toString()) /
                                                        100;
                                                  }
                                                } else if (model
                                                    .couponList[0].discountType
                                                    .contains("percent")) {
                                                  couponAmount = ((int.parse(model
                                                                  .getcartForCheckout
                                                                  .totals
                                                                  .totalPrice) /
                                                              100) /
                                                          100) *
                                                      double.parse(model
                                                          .couponList[0]
                                                          .amount);
                                                } else {
                                                  couponAmount = (model
                                                          .getcartForCheckout
                                                          .items
                                                          .length *
                                                      double.parse(model
                                                          .couponList[0]
                                                          .amount));
                                                }
                                                couponDiscount = true;
                                              });
                                              showSnackBar(
                                                context,
                                                content: Text(
                                                    'coupon succesfully applied'),
                                              );
                                              productId.clear();

                                              ///other conditions
                                            }
                                          } else {
                                            if (double.parse(model
                                                            .getcartForCheckout
                                                            .totals
                                                            .totalPrice) /
                                                        100 >=
                                                    double.parse(model
                                                        .couponList[0]
                                                        .minimumAmount) &&
                                                double.parse(model
                                                            .getcartForCheckout
                                                            .totals
                                                            .totalPrice) /
                                                        100 <=
                                                    double.parse(model
                                                        .couponList[0]
                                                        .maximumAmount)) {
                                              ///other conditions
                                              /// product id check
                                              if (model.couponList[0].productIds
                                                  .isNotEmpty) {
                                                if (model
                                                    .couponList[0].productIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  ///exclude product id check
                                                  if (model.couponList[0]
                                                      .excludeSaleItems) {
                                                    if (model.couponList[0]
                                                        .excludedProductIds
                                                        .any((item) => productId
                                                            .contains(item))) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this copon not aplicable this coupon'),
                                                      );
                                                    } else {
                                                      ///email restriction check
                                                      if (model
                                                          .couponList[0]
                                                          .emailRestrictions
                                                          .isNotEmpty) {
                                                        if (model.couponList[0]
                                                            .emailRestrictions
                                                            .contains(model
                                                                .getcartForCheckout
                                                                .billingAddress
                                                                .email)) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'your email id not applicable  this coupon'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///product categories check
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .isNotEmpty) {
                                                            model
                                                                .getProductCategoryName(
                                                                    productcategryId:
                                                                        productId)
                                                                .then((value) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .productCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                ///other contions
                                                                /// product exclude categories check
                                                                if (model
                                                                    .couponList[
                                                                        0]
                                                                    .excludeSaleItems) {
                                                                  if (model
                                                                      .couponList[
                                                                          0]
                                                                      .excludedProductCategories
                                                                      .any((item) => model
                                                                          .categoryName
                                                                          .contains(
                                                                              item))) {
                                                                    showSnackBar(
                                                                      context,
                                                                      content: Text(
                                                                          'this category type of books not appiled'),
                                                                    );
                                                                  } else {
                                                                    ///other contions
                                                                    ///all contion satisfied
                                                                    ///check discount type and reduce ammount
                                                                  }
                                                                } else {
                                                                  ///other contions
                                                                }
                                                              } else {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              }
                                                            });
                                                          } else {
                                                            ///other contions
                                                          }
                                                        }
                                                      } else {
                                                        ///other contions
                                                        if (model
                                                            .couponList[0]
                                                            .productCategories
                                                            .isNotEmpty) {
                                                          model
                                                              .getProductCategoryName(
                                                                  productcategryId:
                                                                      productId)
                                                              .then((value) {
                                                            if (model
                                                                .couponList[0]
                                                                .productCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              print(
                                                                  'my cart product catergory is available so coupon valid');
                                                            } else {
                                                              print(
                                                                  'my cart product catergory inot available so coupon notvalid');
                                                            }
                                                          });
                                                        } else {
                                                          print(
                                                              'product category is empty');
                                                        }
                                                      }
                                                      print(
                                                          'exclude product are thre so coupon valid');
                                                    }
                                                  } else {
                                                    ///other conditions
                                                  }
                                                  // Lists have at least one common element
                                                } else {
                                                  // Lists DON'T have any common element
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'product id is  not match so coupon not available'),
                                                  );
                                                }
                                              } else {
                                                ///other conditions
                                              }
                                            } else {
                                              showSnackBar(context,
                                                  content: Text(
                                                      'coupon amount ${model.couponList[0].minimumAmount}'
                                                      'between${model.couponList[0].maximumAmount}'));
                                            }
                                          }
                                        } else {
                                          ///other conditions
                                        }
                                      } else {
                                        showSnackBar(
                                          context,
                                          content:
                                              Text('user limit is completed'),
                                        );
                                      }
                                    } else {
                                      ///other conditions
                                      print('level 3');
                                      if (int.parse(model.couponList[0]
                                                  .minimumAmount) ==
                                              0 ||
                                          int.parse(model.couponList[0]
                                                  .maximumAmount) ==
                                              0) {
                                        if (double.parse(model
                                                        .getcartForCheckout
                                                        .totals
                                                        .totalPrice) /
                                                    100 >=
                                                double.parse(model.couponList[0]
                                                    .minimumAmount) &&
                                            double.parse(model
                                                        .getcartForCheckout
                                                        .totals
                                                        .totalPrice) /
                                                    100 <=
                                                double.parse(model.couponList[0]
                                                    .maximumAmount)) {
                                          ///other conditions
                                          /// product id check
                                          if (model.couponList[0].productIds
                                              .isNotEmpty) {
                                            if (model.couponList[0].productIds
                                                .any((item) =>
                                                    productId.contains(item))) {
                                              ///exclude product id check
                                              if (model.couponList[0]
                                                  .excludeSaleItems) {
                                                if (model.couponList[0]
                                                    .excludedProductIds
                                                    .any((item) => productId
                                                        .contains(item))) {
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'this copon not aplicable this coupon'),
                                                  );
                                                } else {
                                                  ///email restriction check
                                                  if (model
                                                      .couponList[0]
                                                      .emailRestrictions
                                                      .isNotEmpty) {
                                                    if (model.couponList[0]
                                                        .emailRestrictions
                                                        .contains(model
                                                            .getcartForCheckout
                                                            .billingAddress
                                                            .email)) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'your email id not applicable  this coupon'),
                                                      );
                                                    } else {
                                                      ///other contions
                                                      ///product categories check
                                                      if (model
                                                          .couponList[0]
                                                          .productCategories
                                                          .isNotEmpty) {
                                                        model
                                                            .getProductCategoryName(
                                                                productcategryId:
                                                                    productId)
                                                            .then((value) {
                                                          if (model
                                                              .couponList[0]
                                                              .productCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            ///other contions
                                                            /// product exclude categories check
                                                            if (model
                                                                .couponList[0]
                                                                .excludeSaleItems) {
                                                              if (model
                                                                  .couponList[0]
                                                                  .excludedProductCategories
                                                                  .any((item) => model
                                                                      .categoryName
                                                                      .contains(
                                                                          item))) {
                                                                showSnackBar(
                                                                  context,
                                                                  content: Text(
                                                                      'this category type of books not appiled'),
                                                                );
                                                              } else {
                                                                ///other contions
                                                                ///all contion satisfied
                                                                ///check discount type and reduce ammount
                                                              }
                                                            } else {
                                                              ///other contions
                                                            }
                                                          } else {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'this category type of books not appiled'),
                                                            );
                                                          }
                                                        });
                                                      } else {
                                                        ///other contions
                                                      }
                                                    }
                                                  } else {
                                                    ///other contions
                                                    if (model
                                                        .couponList[0]
                                                        .productCategories
                                                        .isNotEmpty) {
                                                      model
                                                          .getProductCategoryName(
                                                              productcategryId:
                                                                  productId)
                                                          .then((value) {
                                                        if (model.couponList[0]
                                                            .productCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          print(
                                                              'my cart product catergory is available so coupon valid');
                                                        } else {
                                                          print(
                                                              'my cart product catergory inot available so coupon notvalid');
                                                        }
                                                      });
                                                    } else {
                                                      print(
                                                          'product category is empty');
                                                    }
                                                  }
                                                  print(
                                                      'exclude product are thre so coupon valid');
                                                }
                                              } else {
                                                ///other conditions
                                              }
                                              // Lists have at least one common element
                                            } else {
                                              // Lists DON'T have any common element
                                              showSnackBar(
                                                context,
                                                content: Text(
                                                    'product id is  not match so coupon not available'),
                                              );
                                            }
                                          } else {
                                            ///other conditions
                                          }
                                        } else {
                                          showSnackBar(context,
                                              content: Text(
                                                  'coupon amount ${model.couponList[0].minimumAmount}'
                                                  'between${model.couponList[0].maximumAmount}'));
                                        }
                                      } else {
                                        print('level 4');

                                        ///other conditions
                                        if (model.couponList[0].productIds
                                            .isNotEmpty) {
                                          if (model.couponList[0].productIds
                                              .any((item) =>
                                                  productId.contains(item))) {
                                            ///exclude product id check
                                            if (model.couponList[0]
                                                .excludeSaleItems) {
                                              if (model.couponList[0]
                                                  .excludedProductIds
                                                  .any((item) => productId
                                                      .contains(item))) {
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'this copon not aplicable this coupon'),
                                                );
                                              } else {
                                                ///email restriction check
                                                if (model
                                                    .couponList[0]
                                                    .emailRestrictions
                                                    .isNotEmpty) {
                                                  if (model.couponList[0]
                                                      .emailRestrictions
                                                      .contains(model
                                                          .getcartForCheckout
                                                          .billingAddress
                                                          .email)) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'your email id not applicable  this coupon'),
                                                    );
                                                  } else {
                                                    ///other contions
                                                    ///product categories check
                                                    if (model
                                                        .couponList[0]
                                                        .productCategories
                                                        .isNotEmpty) {
                                                      model
                                                          .getProductCategoryName(
                                                              productcategryId:
                                                                  productId)
                                                          .then((value) {
                                                        if (model.couponList[0]
                                                            .productCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          ///other contions
                                                          /// product exclude categories check
                                                          if (model
                                                              .couponList[0]
                                                              .excludeSaleItems) {
                                                            if (model
                                                                .couponList[0]
                                                                .excludedProductCategories
                                                                .any((item) => model
                                                                    .categoryName
                                                                    .contains(
                                                                        item))) {
                                                              showSnackBar(
                                                                context,
                                                                content: Text(
                                                                    'this category type of books not appiled'),
                                                              );
                                                            } else {
                                                              ///other contions
                                                              ///all contion satisfied
                                                              ///check discount type and reduce ammount
                                                            }
                                                          } else {
                                                            ///other contions
                                                          }
                                                        } else {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'this category type of books not appiled'),
                                                          );
                                                        }
                                                      });
                                                    } else {
                                                      ///other contions
                                                    }
                                                  }
                                                } else {
                                                  ///other contions
                                                  if (model
                                                      .couponList[0]
                                                      .productCategories
                                                      .isNotEmpty) {
                                                    model
                                                        .getProductCategoryName(
                                                            productcategryId:
                                                                productId)
                                                        .then((value) {
                                                      if (model.couponList[0]
                                                          .productCategories
                                                          .any((item) => model
                                                              .categoryName
                                                              .contains(
                                                                  item))) {
                                                        print(
                                                            'my cart product catergory is available so coupon valid');
                                                      } else {
                                                        print(
                                                            'my cart product catergory inot available so coupon notvalid');
                                                      }
                                                    });
                                                  } else {
                                                    print(
                                                        'product category is empty');
                                                  }
                                                }
                                                print(
                                                    'exclude product are thre so coupon valid');
                                              }
                                            } else {
                                              ///other conditions
                                            }
                                            // Lists have at least one common element
                                          } else {
                                            // Lists DON'T have any common element
                                            showSnackBar(
                                              context,
                                              content: Text(
                                                  'product id is  not match so coupon not available'),
                                            );
                                          }
                                        } else {
                                          print('level 5');

                                          ///other conditions
                                          if (model
                                              .couponList[0].excludeSaleItems) {
                                            if (model.couponList[0]
                                                .excludedProductIds
                                                .any((item) =>
                                                    productId.contains(item))) {
                                              showSnackBar(
                                                context,
                                                content: Text(
                                                    'this copon not aplicable this coupon'),
                                              );
                                            } else {
                                              ///email restriction check
                                              if (model
                                                  .couponList[0]
                                                  .emailRestrictions
                                                  .isNotEmpty) {
                                                if (model.couponList[0]
                                                    .emailRestrictions
                                                    .contains(model
                                                        .getcartForCheckout
                                                        .billingAddress
                                                        .email)) {
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'your email id not applicable  this coupon'),
                                                  );
                                                } else {
                                                  ///other contions
                                                  ///product categories check
                                                  if (model
                                                      .couponList[0]
                                                      .productCategories
                                                      .isNotEmpty) {
                                                    model
                                                        .getProductCategoryName(
                                                            productcategryId:
                                                                productId)
                                                        .then((value) {
                                                      if (model.couponList[0]
                                                          .productCategories
                                                          .any((item) => model
                                                              .categoryName
                                                              .contains(
                                                                  item))) {
                                                        ///other contions
                                                        /// product exclude categories check
                                                        if (model.couponList[0]
                                                            .excludeSaleItems) {
                                                          if (model
                                                              .couponList[0]
                                                              .excludedProductCategories
                                                              .any((item) => model
                                                                  .categoryName
                                                                  .contains(
                                                                      item))) {
                                                            showSnackBar(
                                                              context,
                                                              content: Text(
                                                                  'this category type of books not appiled'),
                                                            );
                                                          } else {
                                                            ///other contions
                                                            ///all contion satisfied
                                                            ///check discount type and reduce ammount
                                                          }
                                                        } else {
                                                          ///other contions
                                                        }
                                                      } else {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this category type of books not appiled'),
                                                        );
                                                      }
                                                    });
                                                  } else {
                                                    ///other contions
                                                    if (model.couponList[0]
                                                        .excludeSaleItems) {
                                                      if (model.couponList[0]
                                                          .excludedProductCategories
                                                          .any((item) => model
                                                              .categoryName
                                                              .contains(
                                                                  item))) {
                                                        showSnackBar(
                                                          context,
                                                          content: Text(
                                                              'this category type of books not appiled'),
                                                        );
                                                      } else {
                                                        ///other contions
                                                        ///all contion satisfied
                                                        ///check discount type and reduce ammount
                                                        print(
                                                            'satisfied given condition');
                                                      }
                                                    } else {
                                                      ///other contions
                                                    }
                                                  }
                                                }
                                              } else {
                                                ///other contions
                                                if (model
                                                    .couponList[0]
                                                    .productCategories
                                                    .isNotEmpty) {
                                                  model
                                                      .getProductCategoryName(
                                                          productcategryId:
                                                              productId)
                                                      .then((value) {
                                                    if (model.couponList[0]
                                                        .productCategories
                                                        .any((item) => model
                                                            .categoryName
                                                            .contains(item))) {
                                                      print(
                                                          'my cart product catergory is available so coupon valid');
                                                    } else {
                                                      print(
                                                          'my cart product catergory inot available so coupon notvalid');
                                                    }
                                                  });
                                                } else {
                                                  print(
                                                      'product category is empty');
                                                }
                                              }
                                              print(
                                                  'exclude product are thre so coupon valid');
                                            }
                                          } else {
                                            print('level 6');
                                            if (model.couponList[0]
                                                .emailRestrictions.isNotEmpty) {
                                              if (model.couponList[0]
                                                  .emailRestrictions
                                                  .contains(model
                                                      .getcartForCheckout
                                                      .billingAddress
                                                      .email)) {
                                                showSnackBar(
                                                  context,
                                                  content: Text(
                                                      'your email id not applicable  this coupon'),
                                                );
                                              } else {
                                                ///other contions
                                                ///product categories check
                                                if (model
                                                    .couponList[0]
                                                    .productCategories
                                                    .isNotEmpty) {
                                                  model
                                                      .getProductCategoryName(
                                                          productcategryId:
                                                              productId)
                                                      .then((value) {
                                                    if (model.couponList[0]
                                                        .productCategories
                                                        .any((item) => model
                                                            .categoryName
                                                            .contains(item))) {
                                                      ///other contions
                                                      /// product exclude categories check
                                                      if (model.couponList[0]
                                                          .excludeSaleItems) {
                                                        if (model.couponList[0]
                                                            .excludedProductCategories
                                                            .any((item) => model
                                                                .categoryName
                                                                .contains(
                                                                    item))) {
                                                          showSnackBar(
                                                            context,
                                                            content: Text(
                                                                'this category type of books not appiled'),
                                                          );
                                                        } else {
                                                          ///other contions
                                                          ///all contion satisfied
                                                          ///check discount type and reduce ammount
                                                        }
                                                      } else {
                                                        ///other contions
                                                      }
                                                    } else {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this category type of books not appiled'),
                                                      );
                                                    }
                                                  });
                                                } else {
                                                  ///other contions
                                                  if (model.couponList[0]
                                                      .excludeSaleItems) {
                                                    if (model.couponList[0]
                                                        .excludedProductCategories
                                                        .any((item) => model
                                                            .categoryName
                                                            .contains(item))) {
                                                      showSnackBar(
                                                        context,
                                                        content: Text(
                                                            'this category type of books not appiled'),
                                                      );
                                                    } else {
                                                      ///other contions
                                                      ///all contion satisfied
                                                      ///check discount type and reduce ammount
                                                      print(
                                                          'satisfied given condition');
                                                    }
                                                  } else {
                                                    ///other contions
                                                  }
                                                }
                                              }
                                            } else {
                                              print('level 7');

                                              ///other contions
                                              if (model
                                                  .couponList[0]
                                                  .productCategories
                                                  .isNotEmpty) {
                                                model
                                                    .getProductCategoryName(
                                                        productcategryId:
                                                            productId)
                                                    .then((value) {
                                                  if (model.couponList[0]
                                                      .productCategories
                                                      .any((item) => model
                                                          .categoryName
                                                          .contains(item))) {
                                                    print(
                                                        'my cart product catergory is available so coupon valid');
                                                  } else {
                                                    print(
                                                        'my cart product catergory inot available so coupon notvalid');
                                                  }
                                                });
                                              } else {
                                                print('level 8');
                                                if (model.couponList[0]
                                                    .excludeSaleItems) {
                                                  if (model.couponList[0]
                                                      .excludedProductCategories
                                                      .any((item) => model
                                                          .categoryName
                                                          .contains(item))) {
                                                    showSnackBar(
                                                      context,
                                                      content: Text(
                                                          'this category type of books not appiled'),
                                                    );
                                                  } else {
                                                    ///other contions
                                                    ///all contion satisfied
                                                    ///check discount type and reduce ammount
                                                  }
                                                } else {
                                                  print('level5 9');

                                                  setState(() {
                                                    print("coupon 16");
                                                    couponCode = model
                                                        .couponList[0].code;
                                                    couponDescription = model
                                                        .couponList[0]
                                                        .description;
                                                    if (model.couponList[0]
                                                        .discountType
                                                        .contains(
                                                            "fixed_cart")) {
                                                      couponAmount =
                                                          double.parse(model
                                                              .couponList[0]
                                                              .amount
                                                              .toString());
                                                      if (double.parse(model
                                                                  .getcartForCheckout
                                                                  .totals
                                                                  .totalItems
                                                                  .toString()) /
                                                              100 <
                                                          couponAmount) {
                                                        couponAmount =
                                                            double.parse(model
                                                                    .getcartForCheckout
                                                                    .totals
                                                                    .totalItems
                                                                    .toString()) /
                                                                100;
                                                      }
                                                    } else if (model
                                                        .couponList[0]
                                                        .discountType
                                                        .contains("percent")) {
                                                      couponAmount = ((int.parse(model
                                                                      .getcartForCheckout
                                                                      .totals
                                                                      .totalPrice) /
                                                                  100) /
                                                              100) *
                                                          double.parse(model
                                                              .couponList[0]
                                                              .amount);
                                                    } else {
                                                      couponAmount = (model
                                                              .getcartForCheckout
                                                              .items
                                                              .length *
                                                          double.parse(model
                                                              .couponList[0]
                                                              .amount));
                                                    }
                                                    couponDiscount = true;
                                                  });
                                                  showSnackBar(
                                                    context,
                                                    content: Text(
                                                        'coupon succesfully applied'),
                                                  );
                                                  productId.clear();

                                                  ///other contions
                                                  ///all contion satisfied
                                                  ///check discount type and reduce ammount
                                                }
                                              }
                                            }
                                          }
                                        }
                                      }
                                    }
                                  }
                                }
                              } else {
                                showSnackBar(
                                  context,
                                  content: Text('Coupon not published'),
                                );
                              }
                            // } else if (model.couponList.isEmpty) {
                            //   showSnackBar(
                            //     context,
                            //     content: Text('Invalid Coupon'),
                            //   );
                            // }
                          });
                        } else {
                          showSnackBar(
                            context,
                            content: Text('enter coupon code'),
                          );
                        }
                      } catch (e) {
                        print(e);
                      }
                    },
                    child: Container(
                      width: 70,
                      decoration: BoxDecoration(
                          color: buttoncolor,
                          borderRadius: BorderRadius.only(
                              topRight: Radius.circular(20),
                              bottomRight: Radius.circular(20)),
                          shape: BoxShape.rectangle,
                          border: Border.all(
                            color: Colors.grey,
                            width: 1,
                          )),
                      padding: EdgeInsets.only(
                        left: middleWare.minimumPadding * 2.5,
                        right: middleWare.minimumPadding * 2.5,
                      ),
                      height: 40,
                      child: Center(
                          child:
                              //!cartList[generator]
                              // .isLoadCouponCodeProcess
                              // ?
                              Text(
                        'Apply',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13.0,
                          color: Colors.white,
                          //color: Colors.black54.withOpacity(0.4),
                        ),
                      )
                          // : Container(
                          //     width: 15,
                          //     height: 15,
                          //     child:
                          //         CircularProgressIndicator(
                          //       strokeWidth: 1.7,
                          //       valueColor:
                          //           new AlwaysStoppedAnimation<
                          //                   Color>(
                          //               Colors.white),
                          //     ),
                          //   ),
                          ),
                    ),
                  ),
                ],
              ),
              Visibility(
                  visible: couponErrorMessage, child: Text('$couponErrorMsg')),
            ],
          ),
        ),
        SizedBox(
          height: 5,
        ),
      ],
    );
  }

  _billingAddress(wooComApiHandler model) {
    return
        //  model.getcartForCheckout.shippingAddress.address2.isNotEmpty && model.getcartForCheckout.billingAddress.phone.isNotEmpty?

        Padding(
      padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Billing Address',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey[400], width: 1),
                    shape: BoxShape.rectangle),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${model.getcartForCheckout.billingAddress.firstName}' +
                            "  " +
                            '${model.getcartForCheckout.billingAddress.lastName}',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        model.getcartForCheckout.billingAddress.email,
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        '${model.getcartForCheckout.billingAddress.address1},' +
                            " " +
                            '${model.getcartForCheckout.billingAddress.address2}',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        '${model.getcartForCheckout.billingAddress.city},' +
                            "  " +
                            '${model.getcartForCheckout.billingAddress.state}',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        model.getcartForCheckout.billingAddress.country,
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        model.getcartForCheckout.billingAddress.postcode,
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        model.getcartForCheckout.billingAddress.phone,
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 10,
          ),
          Row(
            children: [
              Checkbox(
                  checkColor: Colors.white,
                  //  fillColor: Colors.red,
                  value: isSelected,
                  onChanged: (bool value) {
                    setState(() {
                      isSelected = value;
                    });
                  }),
              Text('Ship to a different address?')
            ],
          ),
          SizedBox(
            height: 5,
          ),
          Visibility(
            visible: isSelected,
            child: Form(
                key: _shippingFormkey,
                child: ListView(
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  physics: ClampingScrollPhysics(),
                  children: [
                    TextFormField(
                      // initialValue: "first name",
                      //autovalidateMode: AutovalidateMode.always,
                      keyboardType: TextInputType.text,
                      controller: _firstNameController,
                      decoration:
                          CustomAppTheme.bottomlinedecoration('First name *'),
                      validator: (String value) {
                        if (value.toString().trim().isEmpty) {
                          return "Please enter user name";
                        } else if (value.toString().trim().length < 3) {
                          return "Name must be of atleast 3 characters";
                        }
                        return null;
                      },
                    ),
                    TextFormField(
                      //autovalidateMode: AutovalidateMode.always,
                      controller: _lastNameController,
                      keyboardType: TextInputType.text,
                      decoration: CustomAppTheme.bottomlinedecoration(
                        'Last name *',
                      ),
                      validator: (String value) {
                        if (value.toString().trim().isEmpty) {
                          return "please enter a last name";
                        } else {
                          return null;
                        }
                      },
                    ),
                    TextFormField(
                      //autovalidateMode: AutovalidateMode.always,
                      controller: _streetController,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.only(
                            top: 15, bottom: 15, left: 8, right: 8),
                        labelText: 'Street Address *',
                      ),
                      validator: (String value) {
                        if (value.trim().isEmpty) {
                          return "please enter street address";
                        } else {
                          return null;
                        }
                      },
                    ),
                    TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _apartmentController,
                      decoration: CustomAppTheme.bottomlinedecoration(
                          'Apartment,suite,unit,etc *'),
                      validator: (String value) {
                        if (value.trim().isEmpty) {
                          return "please enter apartment";
                        } else {
                          return null;
                        }
                      },
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    CountryStateCityPicker(
                      country: _countryController,
                      state: _stateController,
                      city: _townController,
                      textFieldInputBorder: UnderlineInputBorder(),
                    ),
                    TextFormField(
                      //autovalidateMode: AutovalidateMode.always,
                      keyboardType: TextInputType.number,
                      controller: _pinController,
                      decoration: CustomAppTheme.bottomlinedecoration('PIN *'),
                      validator: (String value) {
                        if (value.trim().isEmpty) {
                          return "please  enter pin";
                        } else {
                          return null;
                        }
                      },
                    ),
                    SizedBox(
                      height: 20,
                    ),
                  ],
                )),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              'Order notes(optional)',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Container(
            // alignment: Alignment.center,
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey, width: 1)),
            child: Padding(
              padding: const EdgeInsets.only(right: 10, left: 10),
              child: TextField(
                controller: _orderNoteController,
                textAlign: TextAlign.start,
                minLines: 2,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText:
                        'Notes about your order, eg,special notes for delivery',
                    hintStyle: TextStyle(fontSize: 15)),
              ),
            ),
          )
        ],
      ),
    );
    // :Text('address empty');
  }

  itemView(wooComApiHandler model,
      List<cartcheckout.WoocartForCkeckoutModelItem> myCartList, int index) {
    return Card(
      elevation: 2,
      child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 0.5, color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 100,
                      //  height: 120,
                      child: myCartList[index].images.isNotEmpty
                          ? Image.network(
                              validString(myCartList[index].images[0].src),
                              fit: BoxFit.fill,
                            )
                          : Image.asset(
                              'assets/images/pragati_empty_book.png',
                              fit: BoxFit.fill,
                            ),
                    ),
                    Flexible(
                        fit: FlexFit.tight,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 5.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 5.0, top: 5),
                                child: Text(
                                  myCartList[index].name,
                                  maxLines: 2,
                                  style: TextStyle(
                                      color: Colors.black.withOpacity(.80),
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 5.0, top: 5),
                                child: Text(
                                  getbooktypetocheckout(model.bookTypeList,
                                      myCartList[index], index),
                                  style: TextStyle(
                                      color: Colors.black54.withOpacity(0.4),
                                      fontSize: 13.4,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 5.0, top: 5),
                                child: Text(
                                  'Quantity: ${myCartList[index].quantity.toString()}',
                                  style: TextStyle(
                                      color: Colors.black54.withOpacity(0.4),
                                      fontSize: 15.4,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 5.0, top: 5),
                                child: Text(
                                  '${myCartList[index].totals.currencySymbol}' +
                                      '${(int.parse(myCartList[index].totals.lineSubtotal) / 100).toStringAsFixed(2)}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16.0,
                                      color: Colors.orange[700]),
                                ),
                              ),

                              ///changes salesprice and regular price
                              /*  Row(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  middleWare.validString(myCartList[index]
                                                  .prices.salePrice
                                                  .toString()) ==
                                              '0.0' &&
                                      myCartList[index]
                                                  .totals.lineSubtotal
                                                  .toString() ==
                                              '0.0'
                                      ? getItemPriceFree(middleWare)
                                      : Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: <Widget>[
                                            Padding(
                                                padding: EdgeInsets.only(
                                                    top: 5, bottom: 5),
                                                child: Text(
                                                    middleWare
                                                            .validString(myCartList[index]
                                                                .prices.price
                                                                .toString())
                                                            .trim()
                                                            .isNotEmpty
                                                        ? "${middleWare.strRupeeCurrency}${middleWare.validString(myCartList[index].prices.salePrice.toString())}"
                                                        : "",
                                                    style: TextStyle(
                                                        fontSize: 16.0,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: buttoncolor))),
                                            Padding(
                                              padding: EdgeInsets.only(
                                                  top: 5, bottom: 5, left: 15),
                                              child: Opacity(
                                                opacity: 0.5,
                                                child: Text(
                                                    middleWare
                                                            .validString(myCartList[index]
                                                                .prices.price
                                                                .toString())
                                                            .trim()
                                                            .isNotEmpty
                                                        ? "${middleWare.strRupeeCurrency}${middleWare.validString(myCartList[index].totals.lineSubtotal.toString())}"
                                                        : "",
                                                    style: TextStyle(
                                                        decoration: TextDecoration
                                                            .lineThrough,
                                                        fontSize: 14.0,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              ),
                                            ),
                                          ],
                                        ),
                                ],
                              ),*/
                              middleWare.putSizedBoxHeight(5.00),

                              ///gst price
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Opacity(
                                    opacity: 0.5,
                                    child: Text(
                                      getTypeOfBook.contains('Both') &&
                                              bothGST != 0
                                          ? "GST: "
                                          : getTypeOfBook
                                                      .contains('Paperback') &&
                                                  printGST != 0
                                              ? "GST: "
                                              : getTypeOfBook
                                                          .contains('eBook') &&
                                                      ebookGST != 0
                                                  ? "GST: "
                                                  : "",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13.0,
                                        //color: Colors.black54.withOpacity(0.4),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: middleWare.minimumPadding * 0.1),
                                    child: Text(
                                        //"\u20B9" +
                                        getTypeOfBook.contains('Both') &&
                                                bothGST != 0
                                            ? "\u20B9 ${calculateGST(myCartList[index].totals.lineSubtotal, bothGST).toStringAsFixed(2)}($bothGST%)"
                                            : getTypeOfBook.contains(
                                                        'Paperback') &&
                                                    printGST != 0
                                                ? "\u20B9${calculateGST(myCartList[index].totals.lineSubtotal, printGST).toStringAsFixed(2)}($printGST%)"
                                                : getTypeOfBook.contains(
                                                            'eBook') &&
                                                        ebookGST != 0
                                                    ? "\u20B9${calculateGST(myCartList[index].totals.lineSubtotal, ebookGST).toStringAsFixed(2)}($ebookGST%)"
                                                    : "",
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 12.0,
                                            color: Colors.black)
                                        //color: Colors.black54.withOpacity(0.4),
                                        ),
                                  ),
                                  SizedBox(
                                    width: 2,
                                  ),
                                  Opacity(
                                    opacity: 0.5,
                                    child: Text(
                                      getTypeOfBook.contains('Both') &&
                                              bothGST != 0
                                          ? "Net Price:"
                                          : getTypeOfBook
                                                      .contains('Paperback') &&
                                                  printGST != 0
                                              ? "Net Price:"
                                              : getTypeOfBook
                                                          .contains('eBook') &&
                                                      ebookGST != 0
                                                  ? "Net Price:"
                                                  : "",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13.0,
                                        //color: Colors.black54.withOpacity(0.4),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: middleWare.minimumPadding * 0.5),
                                    child: Text(
                                      getTypeOfBook.contains('Both') &&
                                              bothGST != 0
                                          ? "\u20B9${(((int.parse(myCartList[index].totals.lineSubtotal) / 100) * bothGST / 100) + (int.parse(myCartList[index].totals.lineSubtotal) / 100)).toStringAsFixed(2)}"
                                          : getTypeOfBook
                                                      .contains('Paperback') &&
                                                  printGST != 0
                                              ? "\u20B9${(((int.parse(myCartList[index].totals.lineSubtotal) / 100) * printGST / 100) + (int.parse(myCartList[index].totals.lineSubtotal) / 100)).toStringAsFixed(2)}"
                                              : getTypeOfBook
                                                          .contains('eBook') &&
                                                      ebookGST != 0
                                                  ? "\u20B9${(((int.parse(myCartList[index].totals.lineSubtotal) / 100) * ebookGST / 100) + (int.parse(myCartList[index].totals.lineSubtotal) / 100)).toStringAsFixed(2)}"
                                                  : "",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12.0,
                                          color: Colors.black
                                          //color: Colors.black54.withOpacity(0.4),
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 5,
                              )

                              /// cupon apply
                              // middleWare.putSizedBoxHeight(10.00),
                              // //cartList[generator].showCoupon
                              //  //   ?
                              // middleWare
                              //             .validString(''
                              //                // cartList[generator].couponId
                              //            )
                              //             .trim()
                              //             .isEmpty
                              //         ? Row(
                              //             mainAxisSize: MainAxisSize.max,
                              //             mainAxisAlignment:
                              //                 MainAxisAlignment.start,
                              //             crossAxisAlignment:
                              //                 CrossAxisAlignment.start,
                              //             children: [
                              //               Container(
                              //                 width: 130.00,
                              //                 height: 39.5,
                              //                 decoration: BoxDecoration(
                              //                   border: Border.all(
                              //                     color: Colors.grey,
                              //                   ),
                              //                   borderRadius:
                              //                       BorderRadius.only(topLeft: Radius.circular(5),bottomLeft:Radius.circular(5)),
                              //                 ),
                              //                 child: Padding(
                              //                   padding: const EdgeInsets.only(
                              //                       top: 8.0,
                              //                       bottom: 4.0,
                              //                       left: 10.0,
                              //                       right: 10.0),
                              //                   child: TextFormField(
                              //                     style: TextStyle(
                              //                       fontWeight: FontWeight.w500,
                              //                       fontSize: 13.0,
                              //                       color: Colors.black
                              //                           .withOpacity(0.9),
                              //                     ),
                              //                    // controller: textEditingController[generator],
                              //                     decoration: InputDecoration(
                              //                         hintText: "Coupon Code"
                              //                             .toUpperCase(),
                              //                         hintStyle: TextStyle(
                              //                           fontWeight:
                              //                               FontWeight.w500,
                              //                           fontSize: 12.0,
                              //                           color: Colors.black
                              //                               .withOpacity(0.5),
                              //                         ),
                              //                         border: InputBorder.none),
                              //                   ),
                              //                 ),
                              //               ),
                              //               InkWell(
                              //                 onTap: () async {
                              //                   try {
                              //                     // middleWare
                              //                     //     .hideKeyBoard(context);
                              //                     // String strText = textEditingController[generator].text.trim();
                              //                     // if (strText.isNotEmpty) {
                              //                     //   String type = "0";
                              //                     //   String strType =
                              //                     //       middleWare.validString(
                              //                     //           cartList[generator]
                              //                     //               .type);
                              //                     //   if (strType
                              //                     //       .toLowerCase()
                              //                     //       .contains("book")) {
                              //                     //     type = "1";
                              //                     //   } else if (strType
                              //                     //       .toLowerCase()
                              //                     //       .contains("skill")) {
                              //                     //     type = "2";
                              //                     //   }
                              //                     //   if (!cartList[generator]
                              //                     //       .isLoadCouponCodeProcess) {
                              //                     //     cartList[generator]
                              //                     //             .isLoadCouponCodeProcess =
                              //                     //         true;
                              //                     //     setState(() {});
                              //                     //     var status =
                              //                     //         await model.applyCoupon(
                              //                     //             strText,
                              //                     //             cartList[generator]
                              //                     //                 .id,
                              //                     //             type,
                              //                     //             cartList[generator]
                              //                     //                 .publisherId);
                              //                     //     if (status
                              //                     //         .toLowerCase()
                              //                     //         .contains("success")) {
                              //                     //       try {
                              //                     //         textEditingController[
                              //                     //                 generator]
                              //                     //             .clear();
                              //                     //         showBottomSheetForAlertEnterCoupon(
                              //                     //             context, status);
                              //                     //         model.getMyCart();
                              //                     //       } catch (e) {
                              //                     //         print(e);
                              //                     //       }
                              //                     //     } else {
                              //                     //       cartList[generator]
                              //                     //               .isLoadCouponCodeProcess =
                              //                     //           false;
                              //                     //       setState(() {});
                              //                     //       showBottomSheetForAlertEnterCoupon(
                              //                     //           context, status);
                              //                     //     }
                              //                     //   }
                              //                     // } else {
                              //                     //   showBottomSheetForAlertEnterCoupon(
                              //                     //       context,
                              //                     //       "Please enter the coupon code and apply.");
                              //                     // }
                              //                   } catch (e) {
                              //                     print(e);
                              //                   }
                              //                 },
                              //                 child: Container(
                              //                   width: 60,
                              //                   decoration: BoxDecoration(
                              //                       color: Colors.grey,
                              //                       borderRadius:
                              //                           BorderRadius.only(
                              //                               topRight:
                              //                                   Radius.circular(
                              //                                       20),
                              //                               bottomRight:
                              //                                   Radius.circular(
                              //                                       20)),
                              //                       shape: BoxShape.rectangle,
                              //                       border: Border.all(
                              //                         color: Colors.grey,
                              //                         width: 1,
                              //                       )),
                              //                   padding: EdgeInsets.only(
                              //                     left:
                              //                         middleWare.minimumPadding *
                              //                             2.5,
                              //                     right:
                              //                         middleWare.minimumPadding *
                              //                             2.5,
                              //                   ),
                              //                   height: 40,
                              //                   child: Center(
                              //                     child:
                              //                     //!cartList[generator]
                              //                            // .isLoadCouponCodeProcess
                              //                        // ?
                              //                     Text(
                              //                             'Apply',
                              //                             style: TextStyle(
                              //                               fontWeight:
                              //                                   FontWeight.w500,
                              //                               fontSize: 13.0,
                              //                               color: Colors.white,
                              //                               //color: Colors.black54.withOpacity(0.4),
                              //                             ),
                              //                           )
                              //                         // : Container(
                              //                         //     width: 15,
                              //                         //     height: 15,
                              //                         //     child:
                              //                         //         CircularProgressIndicator(
                              //                         //       strokeWidth: 1.7,
                              //                         //       valueColor:
                              //                         //           new AlwaysStoppedAnimation<
                              //                         //                   Color>(
                              //                         //               Colors.white),
                              //                         //     ),
                              //                         //   ),
                              //                   ),
                              //                 ),
                              //               ),
                              //             ],
                              //           )
                              //         : Container(
                              //             color: Colors.black12,
                              //             child: Padding(
                              //               padding: const EdgeInsets.only(
                              //                   top: 0.0,
                              //                   bottom: 0.0,
                              //                   left: 12.0,
                              //                   right: 0.0),
                              //               child: Row(
                              //                 mainAxisSize: MainAxisSize.min,
                              //                 children: [
                              //                   Text('',
                              //                   //  "${middleWare.validString(cartList[generator].couponApplied)}",
                              //                     style: TextStyle(
                              //                         fontWeight: FontWeight.w600,
                              //                         fontSize: 14.00),
                              //                   ),
                              //                   InkWell(
                              //                     onTap: () async {
                              //                       try {
                              //                         // if (!cartList[generator]
                              //                         //     .isLoadCouponCodeProcess) {
                              //                         //   cartList[generator]
                              //                         //           .isLoadCouponCodeProcess =
                              //                         //       true;
                              //                         //   setState(() {});
                              //                         //   var status = await model
                              //                         //       .removeCoupon(middleWare
                              //                         //           .validString(cartList[
                              //                         //                   generator]
                              //                         //               .couponId));
                              //                         //   if (status
                              //                         //       .toLowerCase()
                              //                         //       .contains(
                              //                         //           "success")) {
                              //                         //     try {
                              //                         //       /*cartList[generator]
                              //                         //               .isLoadCouponCodeProcess =
                              //                         //           false;*/
                              //                         //       showAlertDialog(
                              //                         //           context, status);
                              //                         //       model.getMyCart();
                              //                         //     } catch (e) {
                              //                         //       print(e);
                              //                         //     }
                              //                         //   } else {
                              //                         //     cartList[generator]
                              //                         //             .isLoadCouponCodeProcess =
                              //                         //         false;
                              //                         //     setState(() {});
                              //                         //     showAlertDialog(
                              //                         //         context, status);
                              //                         //   }
                              //                         // }
                              //                       } catch (e) {
                              //                         print(e);
                              //                       }
                              //                     },
                              //                     child: Padding(
                              //                         padding: EdgeInsets.only(
                              //                           top: middleWare
                              //                                   .minimumPadding *
                              //                               2,
                              //                           left: middleWare
                              //                                   .minimumPadding *
                              //                               3,
                              //                           right: middleWare
                              //                                   .minimumPadding *
                              //                               2,
                              //                           bottom: middleWare
                              //                                   .minimumPadding *
                              //                               2,
                              //                         ),
                              //                         child:
                              //                         //!cartList[generator]
                              //                           //      .isLoadCouponCodeProcess
                              //                            // ?
                              //                         Icon(
                              //                                 Icons.close_sharp,
                              //                                 size: 22)
                              //                             // : Container(
                              //                             //     width: 15,
                              //                             //     height: 15,
                              //                             //     child:
                              //                             //         CircularProgressIndicator(
                              //                             //       strokeWidth: 1.7,
                              //                             //       valueColor:
                              //                             //           new AlwaysStoppedAnimation<
                              //                             //                   Color>(
                              //                             //               Colors
                              //                             //                   .black),
                              //                             //     ),
                              //                             //   )
                              //                          ),
                              //                   )
                              //                 ],
                              //               ),
                              //             ),
                              //           )
                              // : Container(),
                            ],
                          ),
                        )),
                  ],
                ),
              ],
            ),
          )),
    );
  }

  double calculateGST(String lineSubtotal, double gstvalue) {
    var gst = ((int.parse(lineSubtotal) / 100) * gstvalue / 100);
    print("gst value $gst ${gst.toStringAsFixed(2)}");
    return gst;
  }

  String getbooktypetocheckout(List<Datum> bookTypeList,
      cartcheckout.WoocartForCkeckoutModelItem myCartList, int index1) {
    if (bookTypeList[index1].key == myCartList.key) {
      getTypeOfBook = bookTypeList[index1].displayType;
    } else {
      int index = bookTypeList.indexWhere((f) => f.key == myCartList.key);
      getTypeOfBook = bookTypeList[index].displayType;
    }
    return getTypeOfBook;
  }

  _pricedetails(
    wooComApiHandler model,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(left: 15, top: 10),
              child: Text(
                'Price Details',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(right: 20.0, top: 10.0, left: 20),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 5.0),
                    child: Text("Total Price : ",
                        style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w400,
                            color: Colors.black54)),
                  ),
                  Text(
                    '${model.getcartForCheckout.totals.currencySymbol}' +
                        " ${(int.parse(model.getcartForCheckout.totals.totalItems.toString()) / 100).toStringAsFixed(2)}",
                    //(totalPrice.toString()),
                    // '${model.MyCartList[0].prices.currencySymbol}'+
                    //   " ${int.parse(totalPrice)/100}",
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.0,
                        color: Colors.grey),
                  ),
                ],
              ),
            ),
            model.getcartForCheckout.shippingRates.isNotEmpty
                ? Padding(
                    padding:
                        const EdgeInsets.only(right: 20.0, top: 5.0, left: 20),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(right: 5.0),
                          child: Text("Shipping :",
                              style: TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black54)),
                        ),
                        model.getcartForCheckout.shippingRates.length > 0
                            ? Text(
                                model.getcartForCheckout.shippingRates[0]
                                        .shippingRates.isNotEmpty
                                    ? shippingPrice == 0
                                        ? '$shippingType'
                                        : '$shippingType:  ' +
                                            '$currencySymbol' +
                                            '${(int.parse(shippingPrice.toString()) / 100).toStringAsFixed(2)}'
                                    : '-',
                                style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey))
                            : Flexible(
                                child: Text(
                                    "There Are No Shipping Options Available. Please Ensure That Your Address Has Been Entered Correctly, Or Contact Us If You Need Any Help.",
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey)),
                              )
                      ],
                    ),
                  )
                : SizedBox(
                    height: 0,
                    width: 0,
                  ),
            model.getcartForCheckout.fees.length > 0
                ? Padding(
                    padding:
                        const EdgeInsets.only(right: 20.0, top: 10.0, left: 20),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      // crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(right: 5.0),
                          child: Text("GST :",
                              style: TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black54)),
                        ),
                        Text(
                            '$currencySymbol' +
                                '${(int.parse(getGSTValue(model.getcartForCheckout.fees)) / 100).toDouble().toStringAsFixed(2)}',
                            style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey))
                      ],
                    ),
                  )
                : SizedBox(
                    height: 0,
                    width: 0,
                  ),
            Visibility(
              visible: codPrice,
              child: Padding(
                padding: const EdgeInsets.only(right: 20.0, top: 8.0, left: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  // crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 5.0),
                      child: Text("Cash on Delivery :",
                          style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w400,
                              color: Colors.black54)),
                    ),
                    Text('${middleWare.strRupeeCurrency}30.00',
                        style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey))
                  ],
                ),
              ),
            ),
            Visibility(
              visible: couponDiscount,
              child: Padding(
                padding:
                    const EdgeInsets.only(right: 20.0, top: 10.0, left: 20),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Padding(
                        padding: const EdgeInsets.only(right: 5.0),
                        child: couponDescription != ''
                            ? Text('$couponDescription',
                                style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black54))
                            : Text('Coupon Discount :',
                                style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black54))),
                    Text(
                      '-$couponAmount',
                      //  '-${int.parse(prePay)/100}',
                      //'- ${model.getcartForCheckout.coupons[0].totals.currencyPrefix}'+"${int.parse(model.getcartForCheckout.coupons[0].totals.totalDiscount.toString())/100}",
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15.0,
                          color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            ///changes coupon list text
            model.getcartForCheckout.coupons.isNotEmpty
                ? Visibility(
                    visible: prePayDiscount,
                    child: Padding(
                      padding: const EdgeInsets.only(
                          right: 20.0, top: 10.0, left: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(right: 5.0),
                            child: Text("Coupon Discount :",
                                style: TextStyle(
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black54)),
                          ),
                          Text(
                            '-${(int.parse(prePay.toString()) / 100).toStringAsFixed(2)}',
                            //  '-${int.parse(prePay)/100}',
                            //'- ${model.getcartForCheckout.coupons[0].totals.currencyPrefix}'+"${int.parse(model.getcartForCheckout.coupons[0].totals.totalDiscount.toString())/100}",
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.0,
                                color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                : SizedBox(
                    height: 0,
                    width: 0,
                  ),

            ///GST PRICE DETAILS
            /*  Padding(
                  padding: const EdgeInsets.only(right: 20.0, top: 5.0,left: 20),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   // crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(right: 5.0),
                        child: Text("GST(%) : ",
                            style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w400,
                                color: Colors.black54)),
                      ),
                      Text('',
                        //  model.checkoutApiModel.output.result.totalgst
                            //  .toString(),
                          style: TextStyle(
                              fontSize: 17.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.black))
                    ],
                  ),
                ),*/
            ((int.parse(model.getcartForCheckout.totals.totalPrice.toString()) /
                                        100 +
                                    30 -
                                    couponAmount)
                                .ceil() -
                            (int.parse(model
                                        .getcartForCheckout.totals.totalPrice
                                        .toString()) /
                                    100 +
                                30 -
                                couponAmount))
                        .toDouble() >
                    0
                ? Visibility(
                    visible: codPrice,
                    child: Padding(
                      padding: const EdgeInsets.only(
                          right: 20.0, top: 8.0, left: 20),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        // crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(right: 5.0),
                            child: Text("Rounding Off :",
                                style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black54)),
                          ),
                          Text(
                              '${middleWare.strRupeeCurrency}'
                              '${((int.parse(model.getcartForCheckout.totals.totalPrice.toString()) / 100 + 20 - couponAmount).ceil() - (int.parse(model.getcartForCheckout.totals.totalPrice.toString()) / 100 + 20 - couponAmount)).toDouble().toStringAsFixed(2)}',
                              style: TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey))
                        ],
                      ),
                    ),
                  )
                : SizedBox(),
            Padding(
              padding: const EdgeInsets.only(
                  right: 20.0, top: 10.0, bottom: 10.0, left: 20),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 5.0),
                    child: Text("Total Payment : ",
                        style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w400,
                            color: Colors.black54)),
                  ),
                  Text(
                      codPrice == true
                          ? '${model.getcartForCheckout.totals.currencySymbol}' +
                              ""
                                  " ${(int.parse(model.getcartForCheckout.totals.totalPrice.toString()) / 100 + 30 - couponAmount).ceil().toDouble().toStringAsFixed(2)}"
                          : '${model.getcartForCheckout.totals.currencySymbol}' +
                              ""
                                  " ${(int.parse(model.getcartForCheckout.totals.totalPrice.toString()) / 100 - couponAmount).toDouble().toStringAsFixed(2)}",
                      //model.checkoutApiModel.output.result.netAmount
                      //  .toString(),
                      style: TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.orange[700])),
                ],
              ),
            ),
          ],
        ),
        // Divider(
        //   height: 5,
        //   color: Colors.grey,
        // )
      ],
    );
  }

  String getGSTValue(List<cartcheckout.Fee> fees) {
    int index = fees.indexWhere((f) => f.name.toUpperCase() == "GST");
    String gst = fees[index].totals.total;
    return gst;
  }

  _paymentType(
    wooComApiHandler model,
  ) {
    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          itemCount: model.wooPaymentGateway.length,
          itemBuilder: (context, index) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: paymentList == index ? 90 : 55,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      border: Border.all(
                          width: 0.5,
                          color: paymentList == index
                              ? Colors.orange
                              : Colors.grey),
                      borderRadius: BorderRadius.circular(5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: Form(
                          child: RadioListTile(
                            toggleable: false,
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            value: index,
                            groupValue: paymentList,
                            selectedTileColor: Colors.greenAccent,
                            onChanged: (ind1) {
                              setState(() {
                                // Update payment list selection
                                paymentList = ind1;

                                // Check for Razorpay payment method
                                if (model.wooPaymentGateway[ind1].id
                                        .toLowerCase() ==
                                    "razorpay") {
                                  prePayDiscount = true;
                                  codPrice = false;

                                  // Here, set any additional logic or flags for Razorpay
                                  print("Razorpay selected");
                                } else if (model.wooPaymentGateway[ind1].id
                                        .toLowerCase() ==
                                    "cod") {
                                  // Handle COD selection
                                  codPrice = true;
                                  prePayDiscount = false;
                                } else if (model.wooPaymentGateway[ind1].id
                                        .toLowerCase() ==
                                    "phonepe") {
                                  // Handle PhonePe selection
                                  prePayDiscount = false;
                                  codPrice = false;
                                  print("PhonePe selected");
                                }
                              });
                            },
                            activeColor: buttoncolor,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      model.wooPaymentGateway[index].title,
                                      style: TextStyle(
                                        color: Color(0xff545454),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      paymentList == index
                          ? Padding(
                              padding: const EdgeInsets.only(left: 15, right: 5),
                              child: Center(
                                child: Column(
                                  children: [
                                    Text(
                                      model.wooPaymentGateway[index]
                                                  .description !=
                                              null
                                          ? '${model.wooPaymentGateway[index].description}'
                                          : "${model.wooPaymentGateway[index].methodDescription}",
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black.withOpacity(0.7),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            )
                          : SizedBox(
                              height: 0,
                              width: 0,
                            ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
              ],
            );
          },
        ),
      ],
    );
  }


  _cartCheckoutView(
    wooComApiHandler model,
  ) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        // height: showWalletCheckBox ? 212 : 155,
        width: MediaQuery.of(context).size.width,
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Divider(
              height: 1,
              color: Colors.grey,
              thickness: 1.0,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 20),
                  child: Column(
                    children: [
                      Text(
                          codPrice == true
                              ? '${model.getcartForCheckout.totals.currencySymbol}' +
                                  ""
                                      " ${(int.parse(model.getcartForCheckout.totals.totalPrice.toString()) / 100 + 30 - couponAmount).ceil().toDouble().toStringAsFixed(2)}"
                              : '${model.getcartForCheckout.totals.currencySymbol}' +
                                  ""
                                      " ${(int.parse(model.getcartForCheckout.totals.totalPrice.toString()) / 100 - couponAmount).toDouble().toStringAsFixed(2)}",
                          //model.checkoutApiModel.output.result.netAmount
                          //  .toString(),
                          style: TextStyle(
                              fontSize: 20.0,
                              fontWeight: FontWeight.w800,
                              color: buttoncolor)),
                      Padding(
                        padding: const EdgeInsets.only(right: 5.0),
                        child: Text("Total Payment",
                            style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w400,
                                color: Colors.black)),
                      ),
                    ],
                  ),
                ),
                Container(
                  //  width: MediaQuery.of(context).size.width,
                  height: 50,

                  child: CustomButtonWithProgress(
                    buttonColor: buttoncolor,
                    text: 'Proceed to Pay',
                    isShowProgress: model.state == ViewState.PROCESS,
                    borderRadius: 5,
                    onPressed: () async {
                      print("choose phonepay option ");
                      try {
                        if (model.getcartForCheckout.shippingAddress.state
                                    .isNotEmpty &&
                                model.getcartForCheckout.shippingAddress.city
                                    .isNotEmpty &&
                                model.getcartForCheckout.shippingAddress.country
                                    .isNotEmpty &&
                                model.getcartForCheckout.billingAddress.state
                                    .isNotEmpty &&
                                model.getcartForCheckout.billingAddress.city
                                    .isNotEmpty &&
                                model.getcartForCheckout.billingAddress.country
                                    .isNotEmpty
                            // termAndCondition==true
                            ) {
                          if (model.state == ViewState.IDLE) {
                            if (model.getcartForCheckout.items.isNotEmpty) {
                              if (termAndCondition == true) {
                                if (isSelected) {
                                  if (_shippingFormkey.currentState
                                      .validate()) {
                                    await model.wooCreateOrder(
                                      context: context,
                                      payment_method: model
                                          .wooPaymentGateway[paymentList].id,
                                      roundoff: model
                                                  .wooPaymentGateway[
                                                      paymentList]
                                                  .id
                                                  .toLowerCase() ==
                                              "cod"
                                          ? ((int.parse(model.getcartForCheckout
                                                                  .totals.totalPrice
                                                                  .toString()) /
                                                              100 +
                                                          30 -
                                                          couponAmount)
                                                      .ceil() -
                                                  (int.parse(model
                                                              .getcartForCheckout
                                                              .totals
                                                              .totalPrice
                                                              .toString()) /
                                                          100 +
                                                      30 -
                                                      couponAmount))
                                              .toDouble()
                                          : 0.0,
                                      Gstprice:
                                          model.getcartForCheckout.fees.length >
                                                  0
                                              ? (int.parse(getGSTValue(model
                                                          .getcartForCheckout
                                                          .fees)) /
                                                      100)
                                                  .toString()
                                              : "",
                                      // value1==0?"credit card/Debit Card/NetBanking/Ipi/Mobile Wallets":"cod",
                                      payment_method_title: model
                                          .wooPaymentGateway[paymentList].title,
                                      //value1==0?"Direct Bank Transfer":"Cash on Delivery (COD)",
                                      //  set_paid: false,
                                      //currencySymbol:model.getcartForCheckout.totals.currencySymbol,
                                      customer_note: _orderNoteController.text,
                                      shippingrates: model.getcartForCheckout
                                          .shippingRates[0].shippingRates,
                                      first_name: _firstNameController.text,
                                      last_name: _lastNameController.text,
                                      state: _stateController.text,
                                      postcode: _pinController.text,
                                      country: _countryController.text,
                                      city: _townController.text,
                                      address_1: _streetController.text,
                                      address_2: _apartmentController.text,
                                      items: model.getcartForCheckout.items,
                                      bookTypeList: model.bookTypeList,
                                      bookType: bookType,
                                      couponCode: model.getcartForCheckout
                                              .coupons.isEmpty
                                          ? couponCode
                                          : model.getcartForCheckout.coupons[0]
                                              .code,
                                      // status: "processing",
                                      // feeLineTitle:value1==0?"Direct Bank Transfer":"Cash on Delivery (COD)",
                                      billingAddress:
                                          WooOrderPayloadBillingModel(
                                        firstName: model.getcartForCheckout
                                            .billingAddress.firstName,
                                        lastName: model.getcartForCheckout
                                            .billingAddress.lastName,
                                        state: model.getcartForCheckout
                                            .billingAddress.state,
                                        postcode: model.getcartForCheckout
                                            .billingAddress.postcode,
                                        email: model.getcartForCheckout
                                            .billingAddress.email,
                                        country: model.getcartForCheckout
                                            .billingAddress.country,
                                        city: model.getcartForCheckout
                                            .billingAddress.city,
                                        phone: model.getcartForCheckout
                                            .billingAddress.phone,
                                        address1: model.getcartForCheckout
                                            .billingAddress.address1,
                                        address2: model.getcartForCheckout
                                            .billingAddress.address2,
                                      ),
                                    );
                                    if (model.wooCreateOrderModel.success ==
                                        1) {
                                      if (model.wooCreateOrderModel.data
                                              .orderId !=
                                          null) {
                                        print(
                                            "pay name ${model.wooPaymentGateway[paymentList].id.toLowerCase()}");
                                        if (model.wooPaymentGateway[paymentList]
                                                .id
                                                .toLowerCase() ==
                                            "razorpay") {
                                          openCheckout(
                                              totalPrice: int.parse(model
                                                  .getcartForCheckout
                                                  .totals
                                                  .totalPrice
                                                  .toString()),
                                              //       orderKey:model.wooOrder.id ,
                                              razorPayorderid: model
                                                  .wooCreateOrderModel
                                                  .data
                                                  .razorpayOrderId,
                                              username: model.getcartForCheckout
                                                  .billingAddress.firstName,
                                              customerEmail: model
                                                  .getcartForCheckout
                                                  .billingAddress
                                                  .email,
                                              customerNumber: model
                                                  .getcartForCheckout
                                                  .billingAddress
                                                  .phone,
                                              purchesDescription:
                                                  "Order ${model.wooCreateOrderModel.data.orderId}");
                                          //  model.wooCreateOrderModel.data.type.contains('COD')
                                        } else if (model
                                                .wooPaymentGateway[paymentList]
                                                .id
                                                .toLowerCase() ==
                                            "cod") {
                                          /*Navigator.pushReplacementNamed(
                                              context, RoutePaths.Home);*/
                                          Navigator.pushReplacementNamed(
                                              context,
                                              RoutePaths.MyOrderDetails,
                                              arguments:
                                                  MyOrderDetailsViewArguments(
                                                orderID: model
                                                    .wooCreateOrderModel
                                                    .data
                                                    .orderId,
                                                //lineiterms: myOrderList.lineItems
                                              ));
                                          paymentList == 1
                                              ? showAlertDialogforpayment(
                                                  context,
                                                  model.wooCreateOrderModel.data
                                                      .orderId
                                                      .toString(),
                                                  "Thank you for shopping with us. We will be processing your order soon.")
                                              /* showTopSnackBar(
                                            context,
                                            CustomSnackBar.info(
                                              message:
                                              '#${model.wooCreateOrderModel.data.orderId} Order Successfully Placed',
                                              backgroundColor: buttoncolor,
                                            ),
                                            animationDuration:
                                            Duration(milliseconds: 1500),
                                            displayDuration:
                                            Duration(milliseconds: 2000),
                                            curve: Curves.bounceOut,
                                            safeAreaValues: SafeAreaValues(),
                                            // animationDuration: Duration(100.00),
                                            //persistent: true,
                                            onAnimationControllerInit:
                                                (controller) =>
                                            localAnimationController =
                                                controller,
                                          )*/
                                              : null;
                                        } else if (model
                                                .wooPaymentGateway[paymentList]
                                                .id
                                                .toLowerCase() ==
                                            "phonepe") {
                                          print("choose phonepay option ");
                                          var data = {
                                            "merchantId": middleWare.merchantId,
                                            "merchantTransactionId": model
                                                .wooCreateOrderModel
                                                .data
                                                .orderId,
                                            "merchantUserId": userid,
                                            "amount": model.getcartForCheckout
                                                .totals.totalPrice,
                                            "mobileNumber": model
                                                .getcartForCheckout
                                                .billingAddress
                                                .phone,
                                            "callbackUrl":
                                                "https://www.pragationline.com/wp-json/custom-api/phonepe-callback-post",
                                            "paymentInstrument": {
                                              "type": "PAY_PAGE"
                                            }
                                          };
                                          print("data $data");
                                          var bodydata = base64.encode(
                                              utf8.encode(json.encode(data)));
                                          var apiendpoint = "/pg/v1/pay";
                                          var bytes = utf8.encode(bodydata +
                                              apiendpoint +
                                              middleWare
                                                  .saltKey); // data being hashed
                                          var checksum =
                                              "${sha256.convert(bytes)}" +
                                                  "###" +
                                                  middleWare.saltKeyIndex;
                                          print(
                                              "Digest as hex string: $checksum");
                                          var result = await model.callPhonepe(
                                              bodydata, checksum);
                                          if (result != null) {
                                            if (result) {
                                              print("url ${model.phonepeUrl}");
                                              if (model.phonepeUrl != "") {
                                                Navigator.pushReplacementNamed(
                                                    context,
                                                    RoutePaths.PaymentWebView,
                                                    arguments:
                                                        ProceedToPaymentViewArguments(
                                                            walletApplyStatus:
                                                                false,
                                                            totalPrice: "",
                                                            url: model
                                                                .phonepeUrl));
                                              }
                                            }
                                          }
                                          /*String isPhonePeAvailable;
                                          try {
                                            isPhonePeAvailable = await _channel
                                                .invokeMethod("shouldShow");
                                          } catch (e) {
                                            print(e);
                                          }
                                          print(
                                              "phonepe available ${isPhonePeAvailable}");
                                          var data = {
                                            "merchantId":
                                                "PRAGATIBOOKCENTREONLINE",
                                            "merchantTransactionId":
                                                "transaction_1",
                                            "merchantUserId": "90223250",
                                            "amount": 1000,
                                            "mobileNumber": "7358873458",
                                            "callbackUrl":
                                                "http://pragati.ulektz.com/wp-json/custom-api/phonepe-callback-get",
                                            "paymentInstrument": {
                                              "type": "UPI_INTENT",
                                              "targetApp": "com.phonepe.app"
                                            },
                                            "deviceContext": {
                                              "deviceOS": "ANDROID"
                                            }
                                          };
                                          var bodydata = base64.encode(
                                              utf8.encode(json.encode(data)));
                                          var apiendpoint =
                                              "https://api-preprod.phonepe.com/apis/hermes/pg/v1/pay";
                                          var bytes = utf8.encode(bodydata +
                                              apiendpoint +
                                              "3609f2ba-17a8-44c3-9ea7-843adf2115a5"); // data being hashed
                                          var digest =
                                              "${sha256.convert(bytes)}" +
                                                  "###" +
                                                  "1";
                                          print(
                                              "Digest as hex string: $digest");
                                          Map<String, String> map = {
                                            "base64Body": bodydata,
                                            "checksum": digest.toString(),
                                            "apiEndPoint": "/pg/v1/pay",
                                            "x-callback-url":
                                                "https://api.phonepe.com/apis/hermes"
                                                    "https://api-preprod.phonepe.com/apis/hermes"
                                          };
                                          String uiCallbackValue;
                                          try {
                                            uiCallbackValue =
                                                await _channel.invokeMethod(
                                                    'startPaymentTransaction',
                                                    map);
                                          } catch (e) {
                                            print(e);
                                          }
                                          print(uiCallbackValue);*/
                                        }
                                        final cartList = await model.wooCommerce
                                            .deleteAllMyCartItems();
                                        // paymentList==0?

                                        //  Navigator.pushReplacementNamed(context, RoutePaths.WooPaymentView)

                                      } else {
                                        showSnackBar(context,
                                            content: Text('Somthing wrong! '));
                                      }
                                    } else {
                                      print('failed');
                                    }
                                  }
                                } else {
                                  await model.wooCreateOrder(
                                    context: context,
                                    payment_method:
                                        model.wooPaymentGateway[paymentList].id,
                                    roundoff: model
                                                .wooPaymentGateway[paymentList]
                                                .id
                                                .toLowerCase() ==
                                            "cod"
                                        ? ((int.parse(model.getcartForCheckout
                                                                .totals.totalPrice
                                                                .toString()) /
                                                            100 +
                                                        30 -
                                                        couponAmount)
                                                    .ceil() -
                                                (int.parse(model
                                                            .getcartForCheckout
                                                            .totals
                                                            .totalPrice
                                                            .toString()) /
                                                        100 +
                                                    30 -
                                                    couponAmount))
                                            .toDouble()
                                        : 0.0,
                                    Gstprice:
                                        model.getcartForCheckout.fees.length > 0
                                            ? (int.parse(getGSTValue(model
                                                        .getcartForCheckout
                                                        .fees)) /
                                                    100)
                                                .toString()
                                            : "",
                                    // value1==0?"credit card/Debit Card/NetBanking/Ipi/Mobile Wallets":"cod",
                                    payment_method_title: model
                                        .wooPaymentGateway[paymentList].title,
                                    //value1==0?"Direct Bank Transfer":"Cash on Delivery (COD)",
                                    //  set_paid: false,
                                    //currencySymbol:model.getcartForCheckout.totals.currencySymbol,
                                    customer_note: _orderNoteController.text,
                                    shippingrates: model.getcartForCheckout
                                        .shippingRates[0].shippingRates,
                                    first_name: _firstNameController.text,
                                    last_name: _lastNameController.text,
                                    state: _stateController.text,
                                    postcode: _pinController.text,
                                    country: _countryController.text,
                                    city: _townController.text,
                                    address_1: _streetController.text,
                                    address_2: _apartmentController.text,
                                    items: model.getcartForCheckout.items,
                                    bookTypeList: model.bookTypeList,
                                    bookType: bookType,
                                    couponCode:
                                        model.getcartForCheckout.coupons.isEmpty
                                            ? couponCode
                                            : model.getcartForCheckout
                                                .coupons[0].code,
                                    // status: "processing",
                                    // feeLineTitle:value1==0?"Direct Bank Transfer":"Cash on Delivery (COD)",
                                    billingAddress: WooOrderPayloadBillingModel(
                                      firstName: model.getcartForCheckout
                                          .billingAddress.firstName,
                                      lastName: model.getcartForCheckout
                                          .billingAddress.lastName,
                                      state: model.getcartForCheckout
                                          .billingAddress.state,
                                      postcode: model.getcartForCheckout
                                          .billingAddress.postcode,
                                      email: model.getcartForCheckout
                                          .billingAddress.email,
                                      country: model.getcartForCheckout
                                          .billingAddress.country,
                                      city: model.getcartForCheckout
                                          .billingAddress.city,
                                      phone: model.getcartForCheckout
                                          .billingAddress.phone,
                                      address1: model.getcartForCheckout
                                          .billingAddress.address1,
                                      address2: model.getcartForCheckout
                                          .billingAddress.address2,
                                    ),
                                  );
                                  if (model.wooCreateOrderModel.success == 1) {
                                    if (model
                                            .wooCreateOrderModel.data.orderId !=
                                        null) {
                                      if (model
                                              .wooPaymentGateway[paymentList].id
                                              .toLowerCase() ==
                                          "razorpay") {
                                        openCheckout(
                                            totalPrice: int.parse(model
                                                .getcartForCheckout
                                                .totals
                                                .totalPrice
                                                .toString()),
                                            //       orderKey:model.wooOrder.id ,
                                            razorPayorderid: model
                                                .wooCreateOrderModel
                                                .data
                                                .razorpayOrderId,
                                            username: model.getcartForCheckout
                                                .billingAddress.firstName,
                                            customerEmail: model
                                                .getcartForCheckout
                                                .billingAddress
                                                .email,
                                            customerNumber: model
                                                .getcartForCheckout
                                                .billingAddress
                                                .phone,
                                            purchesDescription:
                                                "Order ${model.wooCreateOrderModel.data.orderId}");
                                        //  model.wooCreateOrderModel.data.type.contains('COD')
                                      } else if (model
                                              .wooPaymentGateway[paymentList].id
                                              .toLowerCase() ==
                                          "cod") {
                                        Navigator.pushReplacementNamed(
                                            context, RoutePaths.MyOrderDetails,
                                            arguments:
                                                MyOrderDetailsViewArguments(
                                              orderID: model.wooCreateOrderModel
                                                  .data.orderId,
                                              //lineiterms: myOrderList.lineItems
                                            ));
                                        /*Navigator.pushReplacementNamed(
                                            context, RoutePaths.Home);*/
                                        paymentList == 1
                                            ? showAlertDialogforpayment(
                                                context,
                                                model.wooCreateOrderModel.data
                                                    .orderId
                                                    .toString(),
                                                "Thank you for shopping with us. We will be processing your order soon.")
                                            /*showTopSnackBar(
                                          context,
                                          CustomSnackBar.info(
                                            message:
                                            '#${model.wooCreateOrderModel.data.orderId} Order Successfully Placed',
                                            backgroundColor: buttoncolor,
                                          ),
                                          animationDuration:
                                          Duration(milliseconds: 1500),
                                          displayDuration:
                                          Duration(milliseconds: 2000),
                                          curve: Curves.bounceOut,
                                          safeAreaValues: SafeAreaValues(),
                                          // animationDuration: Duration(100.00),
                                          //persistent: true,
                                          onAnimationControllerInit:
                                              (controller) =>
                                          localAnimationController =
                                              controller,
                                        )*/
                                            : null;
                                      } else if (model
                                              .wooPaymentGateway[paymentList].id
                                              .toLowerCase() ==
                                          "phonepe") {
                                        print("choose phonepay option ");
                                        var data = {
                                          "merchantId": middleWare.merchantId,
                                          "merchantTransactionId": model
                                              .wooCreateOrderModel.data.orderId,
                                          "merchantUserId": userid,
                                          "amount": model.getcartForCheckout
                                              .totals.totalPrice,
                                          "mobileNumber": model
                                              .getcartForCheckout
                                              .billingAddress
                                              .phone,
                                          "callbackUrl":
                                              "https://www.pragationline.com/test.php",
                                          "paymentInstrument": {
                                            "type": "PAY_PAGE"
                                          }
                                        };
                                        print("data $data");
                                        var bodydata = base64.encode(
                                            utf8.encode(json.encode(data)));
                                        var apiendpoint = "/pg/v1/pay";
                                        var bytes = utf8.encode(bodydata +
                                            apiendpoint +
                                            middleWare
                                                .saltKey); // data being hashed
                                        var checksum =
                                            "${sha256.convert(bytes)}" +
                                                "###" +
                                                middleWare.saltKeyIndex;
                                        print(
                                            "Digest as hex string: $checksum");
                                        var result = await model.callPhonepe(
                                            bodydata, checksum);
                                        if (result != null) {
                                          if (result) {
                                            print("url ${model.phonepeUrl}");
                                            if (model.phonepeUrl != "") {
                                              Navigator.pushReplacementNamed(
                                                  context,
                                                  RoutePaths.PaymentWebView,
                                                  arguments:
                                                      ProceedToPaymentViewArguments(
                                                          walletApplyStatus:
                                                              false,
                                                          totalPrice: "",
                                                          url: model.phonepeUrl,
                                                          orderid: model
                                                              .wooCreateOrderModel
                                                              .data
                                                              .orderId));
                                            }
                                          }
                                        }
                                        /*String isPhonePeAvailable;
                                          try {
                                            isPhonePeAvailable = await _channel
                                                .invokeMethod("shouldShow");
                                          } catch (e) {
                                            print(e);
                                          }
                                          print(
                                              "phonepe available ${isPhonePeAvailable}");
                                          var data = {
                                            "merchantId":
                                                "PRAGATIBOOKCENTREONLINE",
                                            "merchantTransactionId":
                                                "transaction_1",
                                            "merchantUserId": "90223250",
                                            "amount": 1000,
                                            "mobileNumber": "7358873458",
                                            "callbackUrl":
                                                "http://pragati.ulektz.com/wp-json/custom-api/phonepe-callback-get",
                                            "paymentInstrument": {
                                              "type": "UPI_INTENT",
                                              "targetApp": "com.phonepe.app"
                                            },
                                            "deviceContext": {
                                              "deviceOS": "ANDROID"
                                            }
                                          };
                                          var bodydata = base64.encode(
                                              utf8.encode(json.encode(data)));
                                          var apiendpoint =
                                              "https://api-preprod.phonepe.com/apis/hermes/pg/v1/pay";
                                          var bytes = utf8.encode(bodydata +
                                              apiendpoint +
                                              "3609f2ba-17a8-44c3-9ea7-843adf2115a5"); // data being hashed
                                          var digest =
                                              "${sha256.convert(bytes)}" +
                                                  "###" +
                                                  "1";
                                          print(
                                              "Digest as hex string: $digest");
                                          Map<String, String> map = {
                                            "base64Body": bodydata,
                                            "checksum": digest.toString(),
                                            "apiEndPoint": "/pg/v1/pay",
                                            "x-callback-url":
                                                "https://api.phonepe.com/apis/hermes"
                                                    "https://api-preprod.phonepe.com/apis/hermes"
                                          };
                                          String uiCallbackValue;
                                          try {
                                            uiCallbackValue =
                                                await _channel.invokeMethod(
                                                    'startPaymentTransaction',
                                                    map);
                                          } catch (e) {
                                            print(e);
                                          }
                                          print(uiCallbackValue);*/
                                      }
                                      final cartList = await model.wooCommerce
                                          .deleteAllMyCartItems();
                                      // paymentList==0?

                                      //  Navigator.pushReplacementNamed(context, RoutePaths.WooPaymentView)

                                    } else {
                                      showSnackBar(context,
                                          content: Text('Somthing wrong! '));
                                    }
                                  } else {
                                    print('failed');
                                  }
                                }
                              } else {
                                scrollController.animateTo(
                                    MediaQuery.of(context).size.height * 2,
                                    duration: Duration(seconds: 1),
                                    curve: Curves.easeIn);
                                setState(() {
                                  termsAndConditionNote = true;
                                });
                              }
                            }
                          } else {
                            showAlertDialog(
                                context, 'Checkout', 'Loding.......', () {
                              Navigator.pushNamed(context, RoutePaths.Home);
                            });
                            // print('shimmer');
                            //Navigator.pushNamed(context, RoutePaths.Login);
                          }
                        } else {
                          showAlertDialog(context, 'Checkout',
                              'Billing and Shipping Address is Empty ', () {
                            Navigator.pushReplacementNamed(
                                context, RoutePaths.Addresstype);
                          });
                        }
                      } catch (e) {
                        print(e);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _termAndCondition() {
    return Row(
      children: [
        Checkbox(
            checkColor: Colors.white,
            //  fillColor: Colors.red,
            value: termAndCondition,
            onChanged: (bool value) {
              setState(() {
                termAndCondition = value;
              });
            }),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 40,
              width: MediaQuery.of(context).size.width / 1.5,
              child: RichText(
                text: TextSpan(children: [
                  TextSpan(
                    text: "I have read and agree to the website",
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                  TextSpan(
                      text: " Terms and conditions",
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: Colors.orange.withOpacity(0.7),
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () async {
                          try {
                            if (model.userLogin != null) {
                              if (Provider.of<DataConnectionStatus>(context,
                                      listen: false) ==
                                  DataConnectionStatus.connected) {
                                await openWebBrowser(context,
                                    "https://www.pragationline.com/terms-and-conditions/");
                              } else {
                                showSnackBar(context,
                                    content: Text("You are Offline"));
                              }
                            } else {
                              //    navigateLoginPage();
                            }
                          } catch (e) {
                            print(e);
                          }
                        }),
                ]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Visibility(
              visible: termsAndConditionNote,
              child: SizedBox(
                // height: 30,
                width: 250,
                child: Padding(
                  padding: const EdgeInsets.only(top: 5.0),
                  child: Text(
                    'Please read and accept the terms and conditions to proceed with your order.',
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Container getDivider() {
    try {
      return Container(
          margin: EdgeInsets.only(
            top: middleWare.minimumPadding,
            bottom: middleWare.minimumPadding,
          ),
          child: middleWare.putDivider(1.5, middleWare.uiFordGrayColor));
    } catch (e) {
      print(e);
    }
    return null;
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
              height: 215,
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
                    padding: const EdgeInsets.only(left: 15, right: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        strMsg,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black54,

                          //  fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 20,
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

  ///coupen apply alert box
/*  showCouponAlertDialog(BuildContext context,String title, String strMsg,onClickEvent1,onClickEvent2) {
    showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
            contentPadding: EdgeInsets.zero,
            //shape: BoxDecoration(),
            content:Container(
              height: 255,
              width:double.infinity,
              //color: Colors.grey,
              child: Column(
                //  Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 60,),
                children: [

                  Container(
                    height: 80,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      //  color: Colors.greenAccent,
                      image: DecorationImage
                        (image: AssetImage('assets/images/pragatiBanner.png',),fit: BoxFit.fill

                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Align(
                        alignment: Alignment.center,
                        child:    Text(title,style: TextStyle(
                            fontSize:20 ,
                            fontWeight: FontWeight.bold
                        )),

                      ),
                    ),
                  ),

                  //   Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 30,),
                  Padding(
                    padding: const EdgeInsets.only(left: 25,right: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(strMsg,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                          //  fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 15,),
                  Padding(
                    padding: const EdgeInsets.only(right: 10,left: 10),
                    child: Form(
                      key: _couponFormkey,
                      child: TextFormField(
                        controller: _couponController,
                        decoration: InputDecoration(
                          // labelText: "Enter Email",
                          fillColor: Colors.white,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.0),
                            borderSide: BorderSide(
                              color: Colors.blue,
                            ),
                          ),
                          hintText: 'enter coupon code.....',
                          helperStyle: TextStyle(fontSize: 12),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15.0),
                            borderSide: BorderSide(
                              color: buttoncolor,
                              width: 1.0,
                            ),
                          ),
                        ),
                        validator: (String value){
                          if(value.isEmpty){
                            return "please anter value";
                          }
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 15,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(

                        style: TextButton.styleFrom(
                          backgroundColor: buttoncolor1,
                          side: BorderSide(width: 1,color:buttoncolor1),
                          primary:buttoncolor1,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 30,left: 30),
                          child: Text('cancel',style: TextStyle(color: Colors.white),),
                        ),
                        onPressed: onClickEvent1,



                      ),
                      TextButton(

                        style: TextButton.styleFrom(
                          backgroundColor: buttoncolor,
                          side: BorderSide(width: 1,color:buttoncolor),
                          primary:buttoncolor,),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 30,left: 30),
                          child: Text('Apply',style: TextStyle(color: Colors.white),),
                        ),
                        onPressed: onClickEvent2,



                      ),

                    ],
                  )
                ],
              ),
            )

        );
      },
    );
    // set up the button

  }*/

  Container getItemPriceFree(MiddleWare middleWare) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: Text(
          'Free',
          style: TextStyle(
              fontWeight: FontWeight.w600, fontSize: 16.0, color: Colors.red),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getCheckBox() {
    try {
      return Container(
        margin: EdgeInsets.only(
          left: middleWare.minimumPadding,
          right: middleWare.minimumPadding,
        ),
        child: CheckboxListTile(
          title: Text(
            'use uLektz Cash Wallet',
            style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14.0,
                color: Colors.black),
          ),
          value: walletApplyStatus,
          onChanged: (newValue) async {
            try {
              setState(() {
                walletApplyStatus = newValue;
              });
              try {
                // await model.getWalletApplyStatus(isChecked: newValue);
              } catch (e) {
                print(e);
              }
            } catch (e) {
              print(e);
            }
          },
          controlAffinity:
              ListTileControlAffinity.leading, //  <-- leading Checkbox
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getAvailableCash(wooComApiHandler model) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
          bottom: middleWare.minimumPadding * 2,
        ),
        child: Row(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(
                left: middleWare.minimumPadding * 3,
              ),
              child: Text("Available uLektz Cash: ",
                  style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14.0,
                      color: Colors.black),
                  overflow: TextOverflow.ellipsis),
            ),
            Padding(
              padding: EdgeInsets.only(
                right: middleWare.minimumPadding * 2,
              ),
              child: Text(
                '55',
                //   "${middleWare.strRupeeCurrency}${middleWare.validString(model.checkoutApiModel.output.result.walletAmt.toString())}",
                style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.50,
                    color: Colors.red),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  showBottomSheetForAlertEnterCoupon(
    BuildContext context,
    String alertMessage,
  ) async {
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
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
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
                          "Alert",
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
                      child: Center(
                        child: Text(
                          alertMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20),
                        ),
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
                          color: Color(0xff0077E3),
                          child: Text(
                            "OK",
                            style:
                                TextStyle(fontSize: 17.2, color: Colors.white),
                          ),
                          onPressed: () {
                            try {
                              Navigator.pop(context);
                            } catch (e) {
                              print(e);
                            }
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

  void openCheckout(
        {int totalPrice,
        String username,
        //  int orderKey,
        String purchesDescription,
        String customerNumber,
        String customerEmail,
        String razorPayorderid}) async {
      var options = {
        'key': middleWare.raZorPayKey,
        'amount': totalPrice,
        'name': username,
        'description': purchesDescription,
        "order_id": razorPayorderid,
        'retry': {'enabled': true, 'max_count': 1},
        'send_sms_hash': true,
        'prefill': {'contact': customerNumber, 'email': customerEmail},
        // 'external': {
        //   'wallets': ['paytm']
        // }
      };

      try {
        _razorpay.open(options);
      } catch (e) {
        debugPrint('Error: $e');
      }
    }


  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    String status = '';
    print('bookTypeList:${model.bookTypeList}');

    int ebookvalue = model.bookTypeList.indexWhere((f) =>
    f.type.toLowerCase() == 'print' || f.type.toLowerCase() == 'both');
    if (ebookvalue == -1) {
      status = "completed";
    } else {
      status = "processing";
    }

    print("status $status");
    model.updateOrder(model.wooCreateOrderModel.data.orderId, status);

    print('Success Response: $response');

    // Capture Payment with the dynamic amount
    int amountInPaise = model.wooCreateOrderModel.data.amount; // Already in paise (smallest unit)
    await _capturePayment(response.paymentId);

    // Navigate to Order Details Page
    Navigator.pushReplacementNamed(context, RoutePaths.MyOrderDetails,
        arguments: MyOrderDetailsViewArguments(
          orderID: model.wooCreateOrderModel.data.orderId,
        ));

    // Show success dialog
    if (status == "completed") {
      showAlertDialogforpayment(
          context,
          model.wooCreateOrderModel.data.orderId.toString(),
          "Thank you for shopping with us. Your account has been charged and your transaction is successful.");
    } else {
      showAlertDialogforpayment(
          context,
          model.wooCreateOrderModel.data.orderId.toString(),
          "Thank you for shopping with us. Your account has been charged and your transaction is successful. We will be processing your order soon.");
    }
  }

  // Future<void> _capturePayment(String paymentId, int amount) async {
  //   try {
  //     // Check if the amount is already in paise.
  //     // We assume the amount should be in paise.
  //     int amountInPaise = amount;
  //
  //     // If the amount is in rupees, convert it to paise
  //     if (amount % 100 != 0) {
  //       amountInPaise = amount * 100; // Convert to paise (1 INR = 100 paise)
  //       print("Converted amount from rupees to paise: $amountInPaise");
  //     } else {
  //       print("Amount is already in paise: $amountInPaise");
  //     }
  //
  //     final String razorpayKey = 'rzp_live_bPXtVN45I8xM0n';  // Your Razorpay API key
  //     final String razorpaySecret = 'oI5UYZfzrFXwYuBH8NPpEZUM';  // Your Razorpay API secret
  //
  //     final String url = 'https://api.razorpay.com/v1/payments/$paymentId/capture';
  //
  //     final body = {
  //       'amount': amountInPaise.toString(), // Amount in paise
  //     };
  //
  //     final response = await http.post(
  //       Uri.parse(url),
  //       headers: {
  //         'Content-Type': 'application/x-www-form-urlencoded',
  //         'Authorization': 'Basic ' + base64Encode(utf8.encode('$razorpayKey:$razorpaySecret')),
  //       },
  //       body: body,
  //     );
  //
  //     if (response.statusCode == 200) {
  //       print('Payment captured successfully');
  //     } else {
  //       print('Failed to capture payment: ${response.body}');
  //     }
  //   } catch (e) {
  //     print('Error capturing payment: $e');
  //   }
  // }

  Future<void> _capturePayment(String paymentId) async {
    try {
      final String razorpayKey = 'rzp_live_bPXtVN45I8xM0n';
      final String razorpaySecret = 'oI5UYZfzrFXwYuBH8NPpEZUM';

      // 🔹 Step 1: Fetch Payment Details (Get the exact authorized amount)
      final paymentDetailsUrl = 'https://api.razorpay.com/v1/payments/$paymentId';
      final paymentDetailsResponse = await http.get(
        Uri.parse(paymentDetailsUrl),
        headers: {
          'Authorization': 'Basic ' + base64Encode(utf8.encode('$razorpayKey:$razorpaySecret')),
        },
      );

      if (paymentDetailsResponse.statusCode != 200) {
        print('❌ Failed to fetch payment details: ${paymentDetailsResponse.body}');
        return;
      }

      final paymentData = jsonDecode(paymentDetailsResponse.body);
      int authorizedAmount = paymentData['amount']; // Amount in paise

      print("✅ Authorized amount for capture: $authorizedAmount paise");

      // 🔹 Step 2: Capture Payment with the Correct Amount
      final captureUrl = 'https://api.razorpay.com/v1/payments/$paymentId/capture';
      final captureResponse = await http.post(
        Uri.parse(captureUrl),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Basic ' + base64Encode(utf8.encode('$razorpayKey:$razorpaySecret')),
        },
        body: 'amount=$authorizedAmount', // Send exact authorized amount
      );

      if (captureResponse.statusCode == 200) {
        print('✅ Payment captured successfully: ${captureResponse.body}');
      } else {
        print('❌ Failed to capture payment: ${captureResponse.body}');
      }
    } catch (e) {
      print('❌ Error capturing payment: $e');
    }
  }


  void _handlePaymentError(PaymentFailureResponse response) {
    String status = '';
    if (response.code == 2) {
      status = 'pending';
    } else {
      status = 'processing';
    }
    //Navigator.pushReplacementNamed(context, RoutePaths.MyOrders);
    model.updateOrder(model.wooCreateOrderModel.data.orderId, status);
    Navigator.pushReplacementNamed(context, RoutePaths.MyOrderDetails,
        arguments: MyOrderDetailsViewArguments(
          orderID: model.wooCreateOrderModel.data.orderId,
          //lineiterms: myOrderList.lineItems
        ));
    showAlertDialogforpayment(context,
        model.wooCreateOrderModel.data.orderId.toString(), "Payment pending");
    /*showAlertDialog(context, 'OrderId : ${model.wooCreateOrderModel.data.orderId}',
        '${response.code == 2 ? 'PAYMENT_CANCELLED' : 'Something went Wrong!'}',
            () {
          Navigator.pushReplacementNamed(context, RoutePaths.MyOrders);
          _getRefresh();
        });*/
    // ${response.code.toString()}
    // Fluttertoast.showToast(
    //     msg: "ERROR: " + response.code.toString() + " - " + response.message,
    //     toastLength: Toast.LENGTH_SHORT);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('External SDK Response: $response');
    showAlertDialog(
        context, 'Payment', 'EXTERNAL_WALLET: ${response.walletName}', () {
      Navigator.pushReplacementNamed(context, RoutePaths.Home);
    });
    // Fluttertoast.showToast(
    //     msg: "EXTERNAL_WALLET: " + response.walletName,
    //     toastLength: Toast.LENGTH_SHORT);
  }

  showAlertDialogforpayment(
      BuildContext context, String orderid, String status) {
    showDialog<void>(
      context: context,
      barrierDismissible: true, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
            contentPadding: EdgeInsets.zero,
            //shape: BoxDecoration(),
            content: Container(
              height: 250,
              width: double.infinity,
              //color: Colors.grey,
              child: Column(
                //  Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 60,),
                children: [
                  Container(
                    height: 100,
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
                        child: Text("Order Id : $orderid",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),

                  //   Icon(Icons.mark_email_read_outlined,color: buttoncolor,size: 30,),

                  Padding(
                    padding: const EdgeInsets.only(left: 15, right: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        status,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,

                          //  fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      //backgroundColor: buttoncolor,
                      side: BorderSide(width: 1, color: buttoncolor),
                      primary: buttoncolor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 30, left: 30),
                      child: Text('OK'),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  )
                ],
              ),
            ));
      },
    );
    // set up the button
  }

  showShimmerLoader() {
    return Shimmer.fromColors(
      child: Padding(
        padding: const EdgeInsets.only(top: 10, left: 15, right: 15),
        child: ListView.builder(
            itemCount: 1,
            itemBuilder: (context, index) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        alignment: Alignment.topLeft,
                        width: 180.0,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        alignment: Alignment.topLeft,
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white,
                        ),
                      ),
                      //SizedBox(height: 15,),

                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        alignment: Alignment.topLeft,
                        width: 180.0,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        alignment: Alignment.topLeft,
                        width: double.infinity,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Colors.white,
                        ),
                      ),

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
                                    Container(
                                      width: 100.0,
                                      height: 25,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),

                      SizedBox(
                        height: 15,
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
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Container(
                                      // width: 150.0,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Container(
                                      // width: 150.0,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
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
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Container(
                                      // width: 150.0,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    Container(
                                      // width: 150.0,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                          //crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            Expanded(
                              flex: 20,
                              child: Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40.0,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(flex: 1, child: SizedBox()),
                            Expanded(
                              flex: 64,
                              child: Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      alignment: Alignment.topLeft,
                                      width: double.infinity,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                      SizedBox(
                        height: 20,
                      ),

                      Row(
                          //crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            Expanded(
                              flex: 20,
                              child: Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40.0,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(1),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 65,
                              child: Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      alignment: Alignment.topLeft,
                                      width: double.infinity,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                          //crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            Expanded(
                              flex: 50,
                              child: Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      //   width: 40.0,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(flex: 20, child: SizedBox()),
                            Expanded(
                              flex: 50,
                              child: Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      alignment: Alignment.topLeft,
                                      width: double.infinity,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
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
                  ),
                ],
              );
            }),
      ),
      enabled: true,
      baseColor: Colors.grey[300],
      highlightColor: Colors.grey[100],
    );
  }
}

class ProceedToPaymentViewArguments {
  bool walletApplyStatus;
  PaymentApiModel paymentApiModel;
  String totalPrice;
  String url;
  int orderid;

  ProceedToPaymentViewArguments(
      {this.walletApplyStatus,
      this.paymentApiModel,
      this.totalPrice,
      this.url,
      this.orderid});
}

class PaymentMandatoryFieldViewArguments {
  bool walletApplyStatus;
  String totalPrice;
  String crossPrice;
  String walletAppiledAmt;
  PaymentApiModel paymentApiModel;

  PaymentMandatoryFieldViewArguments(
      {this.walletApplyStatus,
      this.totalPrice,
      this.crossPrice,
      this.walletAppiledAmt,
      this.paymentApiModel});
}
