import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/rating_Bar.dart';
import 'package:ulektz/wooComm_ApiHandler/relatted_Books/relatted_Book_Model.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/products.dart';

import '../../../core/constants/shared_preference_const.dart';
import '../../../core/services/shared_preference_helper.dart';

class AddToCart extends StatefulWidget {
  final addCartArguments arguments;
  AddToCart({this.arguments});

  @override
  State<AddToCart> createState() => _AddToCartState();
}

class _AddToCartState extends State<AddToCart> {
  List printTypeList = [];
  List printDescription = [
    'Print Version: Estimated delivery date of the print version is approximately 3 to 5 working days from the date of placing the order.',
    'eBook: No physical copy will be delivered. The ebooks offered through this platform are designed to be read only through web browsers or ebook reader apps.',
  ];

  int value1 = 0;
  bool expandContainer = false;
  int selectedIndex;
  wooComApiHandler wooComApihandler = wooComApiHandler();
  MiddleWare middleWare = MiddleWare();
  bool typedDescription = false;
  int addItemCount = 1;
  bool isLoading = false, buttonStatus = false;
  var purchasedBookList;

  ///meta data
  String authorsName = "",
      pages = "",
      isbn = "",
      language = "",
      publisher = "",
      edition = "",
      publishingYear = "",
      uploadType = "",
      epubUploadFile = "",
      ebookRegularPrice = "",
      ebookSalePrice = "",
      bothRegularPrice = "",
      bothSalePrice = "",
      lifetimeValidity = "",
      ebookValidityPeriodType = "",
      ebookValidityPeriod = "",
      ebookValidityDays = "";

  double ebookGST = 0.0, printGST = 0.0, bothGST = 0.0;
  // List priceList=[ebook_regular_price,ebook_sale_price,both_regular_price,both_sale_price ];
  @override
  void initState() {
    getbookdata();
    for (final mapEntry in widget.arguments.productList.metaData) {
      final key = mapEntry.key;
      if (key.startsWith("authors_name")) {
        authorsName = mapEntry.value;
      } else if (key.startsWith("pages")) {
        pages = mapEntry.value;
      } else if (key.startsWith("isbn")) {
        isbn = mapEntry.value;
      } else if (key.startsWith("language")) {
        language = mapEntry.value;
      } else if (key.startsWith("publisher")) {
        publisher = mapEntry.value;
      } else if (key.startsWith("edition")) {
        edition = mapEntry.value;
      } else if (key.startsWith("publishing_year")) {
        publishingYear = mapEntry.value;
      } else if (key.startsWith("upload_type")) {
        uploadType = mapEntry.value;
      } else if (key.startsWith("epub_upload_file")) {
        epubUploadFile = mapEntry.value;
      } else if (key.startsWith("ebook_regular_price")) {
        ebookRegularPrice = mapEntry.value;
      } else if (key.startsWith("ebook_sale_price")) {
        ebookSalePrice = mapEntry.value;
      } else if (key.startsWith("both_regular_price")) {
        bothRegularPrice = mapEntry.value;
      } else if (key.startsWith("both_sale_price")) {
        bothSalePrice = mapEntry.value;
      } else if (key.startsWith("lifetime_validity")) {
        lifetimeValidity = mapEntry.value;
      } else if (key.startsWith("ebook_validity_period_type")) {
        ebookValidityPeriodType = mapEntry.value;
      } else if (key.contains("ebook_validity_period")) {
        ebookValidityPeriod = mapEntry.value;
      } else if (key.startsWith("ebook_validity_days")) {
        ebookValidityDays = mapEntry.value;
      }
      // print('AddTOcARTKey: $key'); // Key: a, Value: 1 ...
    }
    if (widget.arguments.productList.regularPrice != '') {
      printTypeList.add('Print');
    }
    if (ebookRegularPrice != '') {
      printTypeList.add('eBooks');
    }
    if (bothRegularPrice != '' &&
        widget.arguments.productList.regularPrice != '' &&
        ebookRegularPrice != '') {
      printTypeList.add('Both');
    }
    // TODO: implement initState
    super.initState();
  }

  getbookdata() async {
    var print = await PreferenceHelper.getDouble(PreferenceConst.printgst);
    var ebook = await PreferenceHelper.getDouble(PreferenceConst.ebookgst);
    var both = await PreferenceHelper.getDouble(PreferenceConst.bothgst);
    setState(() {
      printGST = print;
      ebookGST = ebook;
      bothGST = both;
    });
    purchasedBookList =
        await PreferenceHelper.getString(PreferenceConst.purchasedBooks);
    if (printTypeList.length == 1) {
      if (printTypeList[0].toString().contains('eBooks') ||
          printTypeList[0].toString().contains('Both')) {
        if (purchasedBookList
            .contains(widget.arguments.productList.id.toString())) {
          buttonStatus = true;
        } else {
          buttonStatus = false;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: AppBar(
        // backgroundColor: Colors.white,
        title: Text(
          'Add to Cart',
          style: TextStyle(color: Colors.black87),
        ),
        centerTitle: true,
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back_ios_outlined, color: Colors.black87)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 370,
                width: double.infinity,
                decoration: BoxDecoration(
                    border: Border.all(width: 0.5, color: Colors.grey),
                    borderRadius: BorderRadius.circular(5)),
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, left: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                          child: widget.arguments.productList.images.length !=
                                      0 &&
                                  middleWare
                                      .validString(widget
                                          .arguments.productList.images[0].src)
                                      .isNotEmpty
                              ? Container(
                                  height: 200,
                                  width: 160,
                                  decoration: BoxDecoration(
                                      image: DecorationImage(
                                          image: NetworkImage(widget.arguments
                                              .productList.images[0].src),
                                          fit: BoxFit.fill)),
                                )
                              : Container(
                                  height: 200,
                                  width: 160,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                          color: Colors.grey.withOpacity(0.4))),
                                  child: Image.asset(
                                    'assets/images/pragati_empty_book.png',
                                    fit: BoxFit.fill,
                                  ))),
                      SizedBox(
                        height: 10,
                      ),
                      Text(widget.arguments.productList.categories[0].name,
                          style: TextStyle(fontSize: 12, color: Colors.black87),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false),
                      SizedBox(
                        height: 10,
                      ),
                      Text(
                        widget.arguments.productList.name,
                        style: TextStyle(fontSize: 16, color: Colors.black),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 3,
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        children: [
                          Text(
                            'Quantity',
                            style: TextStyle(
                                fontSize: 18,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500),
                          ),
                          SizedBox(
                            width: 20,
                          ),
                          //  value1 == 1
                          value1 ==
                                  printTypeList.indexWhere((printTypeList) =>
                                      printTypeList.startsWith('e'))
                              ? Text(
                                  '1',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500),
                                )
                              : Container(
                                  height: 35,
                                  width: 90,
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            addItemCount > 1
                                                ? addItemCount--
                                                : addItemCount;
                                          });
                                        },
                                        child: Container(
                                          alignment: Alignment.center,
                                          height: double.infinity,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius: BorderRadius.only(
                                                  topLeft: Radius.circular(10),
                                                  bottomLeft:
                                                      Radius.circular(10))),
                                          child: Text(
                                            '-',
                                            style: TextStyle(
                                                fontSize: 25,
                                                color: Colors.black),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(addItemCount.toString(),
                                            style: TextStyle(
                                                fontSize: 18,
                                                color: Colors.black)),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            addItemCount++;
                                          });
                                        },
                                        child: Container(
                                          alignment: Alignment.center,
                                          height: double.infinity,
                                          width: 25,
                                          decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius: BorderRadius.only(
                                                  topRight: Radius.circular(10),
                                                  bottomRight:
                                                      Radius.circular(10))),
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
                        ],
                      ),

                      // SizedBox(
                      //   height: 5,
                      // ),
                      /*Row(
                        children: [
                          widget.arguments.productList.price!=''?
                          double.parse(widget.arguments.productList.price) <
                              double.parse(widget.arguments.productList.regularPrice)
                              ? Container(
                            padding: const EdgeInsets.only(
                                top: 6.0, left: 4.0, right: 4.0),
                            child: Text(
                              middleWare.strRupeeCurrency +
                                  middleWare.validString(widget.arguments.productList
                                      .regularPrice),
                              style: TextStyle(
                                  fontSize: 14,
                                  decoration:
                                  TextDecoration.lineThrough,
                                  color: Colors.grey),
                            ),
                          )
                              : Text(""): Text(""),
                          Container(
                            padding: const EdgeInsets.only(top: 4.0, left: 4.0, right: 4.0),
                            child:
                            widget.arguments.productList.price!=''?
                            Text(
                              middleWare.strRupeeCurrency +
                                  middleWare.validString(widget.arguments.productList.price),
                              maxLines: 1,
                              textAlign: TextAlign.start,
                              overflow: TextOverflow.ellipsis,
                              style:
                              TextStyle(fontSize: 16, color: Colors.black87.withOpacity(0.8)),
                            ):SizedBox(height: 0,width: 0,),
                          ),
                        ],
                      ),*/
                      //middleWare.putSizedBoxHeight(5),
                      //putRatingsValue('4.0'),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),
              MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: uploadType == ""
                    ? Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                              bottomRight: Radius.circular(10),
                              topRight: Radius.circular(10),
                              bottomLeft: Radius.circular(10),
                              topLeft: Radius.circular(10)),
                          border: Border.all(
                            width: 0.5,
                            color: Colors.grey.shade200,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 4, // soften the shadow
                              spreadRadius: 1.0, //extend the shadow
                              offset: Offset(
                                1.0, // Move to right 10  horizontally
                                1.0, // Move to bottom 10 Vertically
                              ),
                            )
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text("Print (Paperback)",
                                      style: TextStyle(
                                          color: Color(0xff545454),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500)),
                                  middleWare.putSizedBoxWidth(8),
                                  widget.arguments.productList.price != ''
                                      ? double.parse(widget.arguments
                                                  .productList.price) <
                                              double.parse(widget.arguments
                                                  .productList.regularPrice)
                                          ? Text(
                                              "${middleWare.strRupeeCurrency} ${widget.arguments.productList.regularPrice}",
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.left,
                                              style: TextStyle(
                                                fontSize: 11.00,
                                                color: Colors.grey,
                                                fontWeight: FontWeight.normal,
                                                decoration:
                                                    TextDecoration.lineThrough,
                                              ),
                                            )
                                          : Text("")
                                      : Text(""),
                                  middleWare.putSizedBoxWidth(10.00),
                                  Text(
                                    "${middleWare.strRupeeCurrency} ${widget.arguments.productList.price}",
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.left,
                                    style: middleWare.customTextStyle(
                                        14.00, Colors.black, 'Roboto', true),
                                  ),
                                ],
                              ),
                              middleWare.putSizedBoxHeight(10),
                              Text(
                                'Print Version: Estimated delivery date of the print version is approximately 3 to 5 working days from the date of placing the order.',
                                style: TextStyle(
                                  fontSize: 11,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                              printGST > 0
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        'GST will be applicable.',
                                        style: TextStyle(
                                          fontSize: 13,
                                          height: 1.4,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black.withOpacity(0.7),
                                        ),
                                      ),
                                    )
                                  : SizedBox()
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: ClampingScrollPhysics(),
                        itemCount: printTypeList.length,
                        itemBuilder: (context, index) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height:
                                    //value1 ==index?155:60,
                                    printTypeList[index] == "Both" &&
                                            value1 == index
                                        ? lifetimeValidity.contains('0')
                                            ? 190
                                            : 160
                                        : value1 == index
                                            ? lifetimeValidity.contains('0')
                                                ? 188
                                                : 155
                                            : 60,
                                width: double.infinity,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        width: 0.5,
                                        color: value1 == index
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
                                            value: index,
                                            groupValue: value1,
                                            selectedTileColor: Colors.red,
                                            onChanged: (ind1) {
                                              setState(() {
                                                expandContainer = true;
                                                value1 = ind1;
                                                if (printTypeList[index]
                                                        .toString()
                                                        .contains('eBooks') ||
                                                    printTypeList[index]
                                                        .toString()
                                                        .contains('Both')) {
                                                  if (purchasedBookList
                                                      .contains(widget.arguments
                                                          .productList.id
                                                          .toString())) {
                                                    buttonStatus = true;
                                                  } else {
                                                    buttonStatus = false;
                                                  }
                                                } else {
                                                  buttonStatus = false;
                                                }
                                                print('selectedIndex$value1');
                                              });
                                              // setState(() => value = ind);
                                            },
                                            activeColor: buttoncolor,
                                            controlAffinity:
                                                ListTileControlAffinity
                                                    .trailing,
                                            title: Column(
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      printTypeList[index],
                                                      style: TextStyle(
                                                          color:
                                                              Color(0xff545454),
                                                          fontSize: 15,
                                                          fontWeight:
                                                              FontWeight.w500),
                                                    ),
                                                    SizedBox(
                                                      width: 20,
                                                    ),
                                                    widget.arguments.productList
                                                                    .price !=
                                                                '' ||
                                                            ebookRegularPrice !=
                                                                '' ||
                                                            bothRegularPrice !=
                                                                ''
                                                        ?
                                                        //  double.parse(widget.arguments.productList.price) <
                                                        //   double.parse(widget.arguments.productList.regularPrice)?
                                                        Text(
                                                            printTypeList[index]
                                                                    .toString()
                                                                    .contains(
                                                                        'Print')
                                                                ? widget.arguments.productList
                                                                            .salePrice ==
                                                                        ''
                                                                    ? ""
                                                                    : '${middleWare.strRupeeCurrency} ${widget.arguments.productList.regularPrice}'
                                                                : printTypeList[
                                                                            index]
                                                                        .toString()
                                                                        .contains(
                                                                            'eBooks')
                                                                    ? ebookSalePrice ==
                                                                            ''
                                                                        ? ""
                                                                        : "${middleWare.strRupeeCurrency} $ebookRegularPrice"
                                                                    : printTypeList[index]
                                                                            .toString()
                                                                            .contains(
                                                                                'Both')
                                                                        ? bothSalePrice ==
                                                                                ''
                                                                            ? ''
                                                                            : "${middleWare.strRupeeCurrency} $bothRegularPrice"
                                                                        : "",
                                                            style: TextStyle(
                                                                fontSize: 15,
                                                                decoration:
                                                                    TextDecoration
                                                                        .lineThrough,
                                                                color: Colors
                                                                    .grey),
                                                          )
                                                        : SizedBox(
                                                            height: 0,
                                                            width: 0,
                                                          ),
                                                    // :SizedBox(height: 0,width: 0,),
                                                    SizedBox(
                                                      width: 5,
                                                    ),
                                                    Text(
                                                        widget.arguments.productList
                                                                        .price !=
                                                                    '' ||
                                                                ebookRegularPrice !=
                                                                    '' ||
                                                                bothRegularPrice !=
                                                                    ''
                                                            ? printTypeList[
                                                                        index]
                                                                    .toString()
                                                                    .contains(
                                                                        'Print')
                                                                ? widget.arguments.productList
                                                                            .price !=
                                                                        ''
                                                                    ? "${middleWare.strRupeeCurrency} ${widget.arguments.productList.price}"
                                                                    : ""
                                                                : printTypeList[
                                                                            index]
                                                                        .toString()
                                                                        .contains(
                                                                            'eBooks')
                                                                    ? ebookSalePrice ==
                                                                            ''
                                                                        ? "${middleWare.strRupeeCurrency} $ebookRegularPrice"
                                                                        : "${middleWare.strRupeeCurrency} $ebookSalePrice"
                                                                    : printTypeList[index]
                                                                            .toString()
                                                                            .contains(
                                                                                'Both')
                                                                        ? bothSalePrice ==
                                                                                ''
                                                                            ? "${middleWare.strRupeeCurrency} $bothRegularPrice"
                                                                            : "${middleWare.strRupeeCurrency} $bothSalePrice"
                                                                        : ""
                                                            : '',
                                                        style: TextStyle(
                                                            fontSize: 15))
                                                  ],
                                                ),
                                              ],
                                            )),
                                      ),
                                    ),
                                    value1 == index
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10, right: 5),
                                            child: Center(
                                              child: Column(
                                                //mainAxisAlignment: MainAxisAlignment.center,
                                                //crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  printTypeList[index] ==
                                                          "Print"
                                                      ? Text.rich(
                                                          TextSpan(
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              height: 1.4,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: Colors
                                                                  .black
                                                                  .withOpacity(
                                                                      0.7),
                                                            ),
                                                            children: [
                                                              WidgetSpan(
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                          .only(
                                                                      right: 5,
                                                                      bottom:
                                                                          3),
                                                                  child: Icon(
                                                                    Icons
                                                                        .circle,
                                                                    size: 10,
                                                                    color:
                                                                        buttoncolor,
                                                                  ),
                                                                ),
                                                              ),
                                                              TextSpan(
                                                                text:
                                                                    printDescription[
                                                                        0],
                                                              )
                                                            ],
                                                          ),
                                                        )

                                                      // Text(
                                                      //        printDescription[0],
                                                      //         style: TextStyle(
                                                      //           fontSize: 12,
                                                      //           height: 1.4,
                                                      //           fontWeight:
                                                      //               FontWeight.w500,
                                                      //           color: Colors.black
                                                      //               .withOpacity(
                                                      //                   0.7),
                                                      //         ),
                                                      //       )
                                                      : printTypeList[index] ==
                                                              "eBooks"
                                                          ? Text.rich(
                                                              TextSpan(
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 12,
                                                                  height: 1.4,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
                                                                          0.7),
                                                                ),
                                                                children: [
                                                                  WidgetSpan(
                                                                    child:
                                                                        Padding(
                                                                      padding: const EdgeInsets
                                                                              .only(
                                                                          right:
                                                                              5,
                                                                          bottom:
                                                                              3),
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .circle,
                                                                        size:
                                                                            10,
                                                                        color:
                                                                            buttoncolor,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  TextSpan(
                                                                    text: buttonStatus
                                                                        ? "eBooks: This book has been already added to your account. Please check under 'My eBooks'."
                                                                        : printDescription[
                                                                            1],
                                                                  )
                                                                ],
                                                              ),
                                                            )

                                                          // Text(
                                                          //   buttonstatus ?"eBooks: This book has been already added to your account. Please check under 'My eBooks'.":
                                                          //             printDescription[1],
                                                          //             style: TextStyle(
                                                          //               fontSize: 12,
                                                          //               height: 1.4,
                                                          //               fontWeight:
                                                          //                   FontWeight
                                                          //                       .w500,
                                                          //               color: Colors
                                                          //                   .black
                                                          //                   .withOpacity(
                                                          //                       0.7),
                                                          //             ),
                                                          //           )
                                                          : SizedBox(
                                                              height: 0,
                                                              width: 0,
                                                            ),
                                                  printTypeList[index] == "Both"
                                                      ? RichText(
                                                          maxLines: 4,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          text: TextSpan(
                                                            style: DefaultTextStyle
                                                                    .of(context)
                                                                .style,
                                                            children: [
                                                              WidgetSpan(
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                          .only(
                                                                      right: 5,
                                                                      bottom:
                                                                          3),
                                                                  child: Icon(
                                                                    Icons
                                                                        .circle,
                                                                    size: 10,
                                                                    color:
                                                                        buttoncolor,
                                                                  ),
                                                                ),
                                                              ),
                                                              TextSpan(
                                                                text: buttonStatus
                                                                    ? "eBooks: This book has been already added to your account. Please check under 'My eBooks'."
                                                                        "If you want to buy print book alone, choose 'Print Version'."
                                                                    : '${printDescription[0] + '\n' + printDescription[1]}',
                                                                style:
                                                                    TextStyle(
                                                                  fontSize:
                                                                      buttonStatus
                                                                          ? 12
                                                                          : 10,
                                                                  height: 1.4,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
                                                                          0.7),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        )
                                                      // Text(
                                                      //   buttonstatus ?"eBooks: This book has been already added to your account. Please check under 'My eBooks'."
                                                      //       "If you want to buy print book alone, choose 'Print Version'.":
                                                      //   '${printDescription[0] + '\n' + printDescription[1]}',
                                                      //         maxLines: 5,
                                                      //         overflow: TextOverflow
                                                      //             .ellipsis,
                                                      //         style: TextStyle(
                                                      //           fontSize: buttonstatus ?12:10,
                                                      //           height: 1.4,
                                                      //           fontWeight:
                                                      //               FontWeight.w500,
                                                      //           color: Colors.black
                                                      //               .withOpacity(
                                                      //                   0.7),
                                                      //         ),
                                                      //       )
                                                      : SizedBox(
                                                          height: 0,
                                                          width: 0,
                                                        ),
                                                  // SizedBox(
                                                  //   height: 5,
                                                  // ),
                                                  printTypeList[index] ==
                                                          "Print"
                                                      ? printGST > 0
                                                          ? Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                          .only(
                                                                      top: 8.0),
                                                              child: Align(
                                                                alignment:
                                                                    Alignment
                                                                        .topLeft,
                                                                child: RichText(
                                                                  text:
                                                                      TextSpan(
                                                                    style: DefaultTextStyle.of(
                                                                            context)
                                                                        .style,
                                                                    children: [
                                                                      WidgetSpan(
                                                                        child:
                                                                            Padding(
                                                                          padding: const EdgeInsets.only(
                                                                              right: 5,
                                                                              bottom: 2),
                                                                          child:
                                                                              Icon(
                                                                            Icons.circle,
                                                                            size:
                                                                                10,
                                                                            color:
                                                                                buttoncolor,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      TextSpan(
                                                                        text:
                                                                            'GST will be applicable.',
                                                                        style:
                                                                            TextStyle(
                                                                          fontSize:
                                                                              13,
                                                                          height:
                                                                              1.4,
                                                                          fontWeight:
                                                                              FontWeight.bold,
                                                                          color: Colors
                                                                              .black
                                                                              .withOpacity(0.7),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              )
                                                              // Text(
                                                              //   'GST will be applicable.',
                                                              //
                                                              //   style:
                                                              //       TextStyle(
                                                              //     fontSize: 13,
                                                              //     height: 1.4,
                                                              //     fontWeight:
                                                              //         FontWeight
                                                              //             .bold,
                                                              //     color: Colors
                                                              //         .black
                                                              //         .withOpacity(
                                                              //             0.7),
                                                              //   ),
                                                              // ),
                                                              )
                                                          : SizedBox()
                                                      : printTypeList[index] ==
                                                              "eBooks"
                                                          ? Column(
                                                              children: [
                                                                ebookGST > 0 &&
                                                                        buttonStatus ==
                                                                            false
                                                                    ? Padding(
                                                                        padding:
                                                                            const EdgeInsets.only(top: 8.0),
                                                                        child:
                                                                            Align(
                                                                          alignment:
                                                                              Alignment.topLeft,
                                                                          child:
                                                                              RichText(
                                                                            text:
                                                                                TextSpan(
                                                                              style: DefaultTextStyle.of(context).style,
                                                                              children: [
                                                                                WidgetSpan(
                                                                                  child: Padding(
                                                                                    padding: const EdgeInsets.only(right: 5, bottom: 2),
                                                                                    child: Icon(
                                                                                      Icons.circle,
                                                                                      size: 10,
                                                                                      color: buttoncolor,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                TextSpan(
                                                                                  text: 'GST will be applicable.',
                                                                                  style: TextStyle(
                                                                                    fontSize: 13,
                                                                                    height: 1.4,
                                                                                    fontWeight: FontWeight.bold,
                                                                                    color: Colors.black.withOpacity(0.7),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      )
                                                                    : SizedBox(),
                                                                lifetimeValidity
                                                                        .contains(
                                                                            "0")
                                                                    ? Padding(
                                                                        padding:
                                                                            const EdgeInsets.only(top: 8.0),
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Padding(
                                                                              padding: const EdgeInsets.only(right: 5, bottom: 0),
                                                                              child: Icon(
                                                                                Icons.circle,
                                                                                size: 10,
                                                                                color: buttoncolor,
                                                                              ),
                                                                            ),
                                                                            Text(
                                                                              'eBook Validity:$ebookValidityPeriod $ebookValidityPeriodType',
                                                                              //${ebook_validity_period}',
                                                                              //${ebook_validity_period_type}${ebook_validity_days}',
                                                                              //'${ebook_validity_days}',
                                                                              style: TextStyle(
                                                                                fontSize: 12,
                                                                                height: 1.4,
                                                                                fontWeight: FontWeight.bold,
                                                                                color: Colors.black.withOpacity(0.7),
                                                                              ),
                                                                            ),
                                                                            SizedBox(
                                                                              width: 5,
                                                                            ),
                                                                            Tooltip(
                                                                                message: 'The eBook will be accessible only for $ebookValidityPeriod $ebookValidityPeriodType ($ebookValidityDays Days) from the date of purchase.',
                                                                                padding: const EdgeInsets.all(15),
                                                                                margin: const EdgeInsets.only(top: 20, left: 100, right: 20),
                                                                                preferBelow: true,
                                                                                verticalOffset: 30,
                                                                                showDuration: Duration(seconds: 2),
                                                                                decoration: BoxDecoration(color: Colors.white, border: Border.all(width: 0.5, color: Colors.black.withOpacity(0.7)), borderRadius: BorderRadius.circular(22)),
                                                                                // showDuration:Duration(milliseconds: 1),
                                                                                // waitDuration: Duration(milliseconds: 1),
                                                                                //   height: 100,
                                                                                // excludeFromSemantics:true ,
                                                                                // triggerMode: TooltipTriggerMode.tap,
                                                                                textStyle: const TextStyle(
                                                                                  fontSize: 15,
                                                                                  //fontStyle: FontStyle.italic,
                                                                                  color: Colors.black87,
                                                                                ),
                                                                                child: Icon(
                                                                                  Icons.info_outline,
                                                                                  size: 20,
                                                                                  color: Colors.black.withOpacity(0.7),
                                                                                )),
                                                                          ],
                                                                        ),
                                                                      )
                                                                    : SizedBox()
                                                              ],
                                                            )
                                                          : printTypeList[
                                                                      index] ==
                                                                  "Both"
                                                              ? Column(
                                                                  children: [
                                                                    bothGST > 0 &&
                                                                            buttonStatus ==
                                                                                false
                                                                        ? Padding(
                                                                            padding:
                                                                                const EdgeInsets.only(top: 8.0),
                                                                            child:
                                                                                Align(
                                                                              alignment: Alignment.topLeft,
                                                                              child: RichText(
                                                                                text: TextSpan(
                                                                                  style: DefaultTextStyle.of(context).style,
                                                                                  children: [
                                                                                    WidgetSpan(
                                                                                      child: Padding(
                                                                                        padding: const EdgeInsets.only(right: 5, bottom: 2),
                                                                                        child: Icon(
                                                                                          Icons.circle,
                                                                                          size: 10,
                                                                                          color: buttoncolor,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                    TextSpan(
                                                                                      text: 'GST will be applicable.',
                                                                                      style: TextStyle(
                                                                                        fontSize: 13,
                                                                                        height: 1.4,
                                                                                        fontWeight: FontWeight.bold,
                                                                                        color: Colors.black.withOpacity(0.7),
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          )
                                                                        : SizedBox(),
                                                                    lifetimeValidity
                                                                            .contains("0")
                                                                        ? Padding(
                                                                            padding:
                                                                                const EdgeInsets.only(top: 8.0),
                                                                            child:
                                                                                Row(
                                                                              children: [
                                                                                Padding(
                                                                                  padding: const EdgeInsets.only(right: 5, bottom: 0),
                                                                                  child: Icon(
                                                                                    Icons.circle,
                                                                                    size: 10,
                                                                                    color: buttoncolor,
                                                                                  ),
                                                                                ),
                                                                                Text(
                                                                                  'eBook Validity:$ebookValidityPeriod $ebookValidityPeriodType',
                                                                                  //${ebook_validity_period}',
                                                                                  //${ebook_validity_period_type}${ebook_validity_days}',
                                                                                  //'${ebook_validity_days}',
                                                                                  style: TextStyle(
                                                                                    fontSize: 12,
                                                                                    height: 1.4,
                                                                                    fontWeight: FontWeight.bold,
                                                                                    color: Colors.black.withOpacity(0.7),
                                                                                  ),
                                                                                ),
                                                                                SizedBox(
                                                                                  width: 5,
                                                                                ),
                                                                                Tooltip(
                                                                                    message: 'The eBook will be accessible only for $ebookValidityPeriod $ebookValidityPeriodType ($ebookValidityDays Days) from the date of purchase.',
                                                                                    padding: const EdgeInsets.all(15),
                                                                                    margin: const EdgeInsets.only(top: 20, left: 100, right: 20),
                                                                                    preferBelow: true,
                                                                                    verticalOffset: 30,
                                                                                    showDuration: Duration(seconds: 2),
                                                                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(width: 0.5, color: Colors.black.withOpacity(0.7))),
                                                                                    // showDuration:Duration(milliseconds: 1),
                                                                                    // waitDuration: Duration(milliseconds: 1),
                                                                                    //   height: 100,

                                                                                    //  triggerMode: TooltipTriggerMode.tap,
                                                                                    textStyle: const TextStyle(
                                                                                        fontSize: 15,
                                                                                        // fontStyle: FontStyle.italic,
                                                                                        color: Colors.black87),
                                                                                    child: Icon(
                                                                                      Icons.info_outline,
                                                                                      size: 20,
                                                                                      color: Colors.black.withOpacity(0.7),
                                                                                    )),
                                                                              ],
                                                                            ),
                                                                          )
                                                                        : SizedBox()
                                                                  ],
                                                                )
                                                              : SizedBox(),
                                                  SizedBox(
                                                    height: 5,
                                                  ),

                                                  Align(
                                                    alignment:
                                                        Alignment.topLeft,
                                                    child: RichText(
                                                      text: TextSpan(children: [
                                                        WidgetSpan(
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    right: 5,
                                                                    bottom: 3),
                                                            child: Icon(
                                                              Icons.circle,
                                                              size: 10,
                                                              color:
                                                                  buttoncolor,
                                                            ),
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text:
                                                              "For any queries write to ",
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            height: 1.4,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: Colors.black
                                                                .withOpacity(
                                                                    0.7),
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text:
                                                              middleWare.strEmailSupport,
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            height: 1.4,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: Colors.orange
                                                                .withOpacity(
                                                                    0.7),
                                                          ),
                                                        )
                                                      ]),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          )
                                        : SizedBox(
                                            height: 0,
                                            width: 0,
                                          )
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 10,
                              )
                            ],
                          );
                        },
                      ),
              ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                alignment: Alignment.center,
                height: 50,
                width: 140,
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey, width: 0.5),
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5)),
                child: Text(
                  "Cancel ",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),

            Container(
              height: 50,
              child: CustomButtonWithProgress(
                textStyle: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                    fontSize: 16),
                buttonColor: buttoncolor,
                text: buttonStatus ? 'Go to My eBooks' : 'Add To Cart',
                isShowProgress: isLoading,
                onPressed: () async {
                  buttonStatus
                      ? Navigator.pushNamed(context, RoutePaths.MyBookViewPage)
                      : addtocartbuttonclk();
                },
              ),
            ),
            // Container(
            //   alignment: Alignment.center,
            //   height: 50,
            //   width: 140,
            //   decoration: BoxDecoration(
            //       color: buttoncolor, borderRadius: BorderRadius.circular(5)),
            //   child: Text(
            //     "Add To Cart",
            //     style: TextStyle(color: Colors.white),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  addtocartbuttonclk() async {
    try {
      setState(() {
        isLoading = true;
      });
      print("condition ${printTypeList[0] == 'eBooks' && value1 == 0}");
      if (wooComApihandler.state == ViewState.IDLE &&
          printTypeList.length > 0) {
        if (uploadType == "" || (printTypeList[0] == 'Print' && value1 == 0)) {
          await wooComApihandler.customaddToMyCart(
              itemId: widget.arguments.productList.id.toString(),
              quantity: addItemCount.toString(),
              uploadtype: 'print');
        } else if (printTypeList.length <= 1) {
          if ((printTypeList[0] == 'eBooks' && value1 == 0)) {
            await wooComApihandler.customaddToMyCart(
                itemId: widget.arguments.productList.id.toString(),
                quantity: addItemCount.toString(),
                uploadtype: 'ebook');
          } else if ((printTypeList[0] == 'Both' && value1 == 0)) {
            await wooComApihandler.customaddToMyCart(
                itemId: widget.arguments.productList.id.toString(),
                quantity: addItemCount.toString(),
                uploadtype: 'both');
          }
        } else if ((printTypeList[1] == 'eBooks' && value1 == 1)) {
          await wooComApihandler.customaddToMyCart(
              itemId: widget.arguments.productList.id.toString(),
              quantity: addItemCount.toString(),
              uploadtype: 'ebook');
        } else {
          await wooComApihandler.customaddToMyCart(
              itemId: widget.arguments.productList.id.toString(),
              quantity: addItemCount.toString(),
              uploadtype: 'both');
        }
        setState(() {
          isLoading = false;
        });
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => MyCartView(isBackArrow: true)));
        // if (wooComApihandler.state == ViewState.IDLE) {
        //   //  print('login${result}');
        //   //Navigator.pop(context);
        //   setState(() {
        //     isloading=false;
        //   });
        //   Navigator.pushReplacement(context, MaterialPageRoute(builder:(context)=>MyCartView(isBackArrow: true) ));
        // }

      }
    } catch (e) {
      print(e);
    }
  }

  Padding putRatingsValue(String strValue) {
    try {
      double ratingsValue = middleWare.validString(strValue).trim().isNotEmpty
          ? double.parse(middleWare.validString(strValue))
          : "0.0";
      return Padding(
        padding: const EdgeInsets.only(top: 6.0, left: 4.0, right: 4.0),
        child: Row(
          children: [
            Text(
              strValue,
              style: TextStyle(
                color: Color(0xff888C94),
              ),
            ),
            SizedBox(
              width: 5,
            ),
            Container(
              child: Rating_Bar.readOnly(
                initialRating: 4,
                isHalfAllowed: false,
                //halfFilledIcon: Icons.star_half,
                filledIcon: Icons.star,
                emptyIcon: Icons.star,
                emptyColor: Colors.grey.withOpacity(0.45),
                filledColor: Colors.amber,
                size: 16,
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
}

class addCartArguments {
  WooProduct productList;
  Datum relatedBooks;
  addCartArguments({this.productList, this.relatedBooks});
}
