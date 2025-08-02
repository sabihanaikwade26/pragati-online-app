//import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_book/model/book_details_model.dart';
import 'package:ulektz/ui/my_book/view/my_publisher_book_view.dart';
import 'package:ulektz/ui/my_book/view_model/book_detail_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/expandable_text.dart';

import '../../base_widget.dart';

class BookDetailView extends StatefulWidget {
  final String bookID;

  BookDetailView({this.bookID});

  @override
  _BookDetailViewState createState() => _BookDetailViewState();
}

class _BookDetailViewState extends State<BookDetailView> {
  var html;
  String imagePrefixPath = '';
  MiddleWare middleWare = MiddleWare();
  double _width = 0.0;
  DataConnectionStatus dataConnectionStatus;
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();
  double topContentsHeight = 0;
  ValueNotifier<bool> visibleBottomPriceView = ValueNotifier(false);
  ScrollController scrollController;

  @override
  void initState() {
    imagePrefixPath = CommonConst.awsPath;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _width = MediaQuery.of(context).size.width;
    _scrollListener();
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: Text("Book Details",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
      ),
      body: BaseWidgetWithNetworkConnectivity<BookDetailViewModel>(
        model: BookDetailViewModel(
            context: context,
            ulektzApis: Provider.of<UlektzApis>(context, listen: false),
            apiHandler: Provider.of<ApiHandler>(context, listen: false)),
        onModelReady: (model) async {
          await model.getBookStoreDetail(widget.bookID);
          return true;
        },
        builder: (context, model, child) {
          return Builder(builder: (context1) {
            return Container(
              color: Theme.of(context).backgroundColor,
              child: model.state == ViewState.BUSY
                  ? Container(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : Container(
                      color: Theme.of(context).backgroundColor,
                      child: Stack(
                        children: [
                          _bookDetailView(model, context1),
                          ValueListenableBuilder<Object>(
                            valueListenable: visibleBottomPriceView,
                            builder: (context, value, child) {
                              return AnimatedPositioned(
                                duration: Duration(milliseconds: 400),
                                bottom: value ? 0 : -78,
                                child: _bottomPriceView(model),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
            );
          });
        },
      ),
    );
  }

  _bottomPriceView(BookDetailViewModel model) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 64,
      //color: Colors.white,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              offset: Offset(0, 2),
              blurRadius: 11,
              spreadRadius: 2,
              color: Colors.grey.withOpacity(0.5))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 4.0, right: 4.0, top: 2),
        child: Column(
          children: [
            SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 18.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: model.mBookInfo.price == '0' &&
                                model.mBookInfo.originalPrice == '0'
                            ? Center(
                                child: Text(
                                  'FREE',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 22.0,
                                      color: Colors.red),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                //mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    "\u20B9${model.mBookInfo.price}",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 25.0,
                                        color: Colors.red),
                                  ),
                                  Opacity(
                                    opacity: 0.5,
                                    child: Text(
                                      "\u20B9${model.mBookInfo.originalPrice}",
                                      style: TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      /*Padding(
                        padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
                        child: Text(
                          "Total Price",
                          style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13.0,
                              color: Colors.blue),
                        ),
                      ),*/
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: model.mBookInfo.buyStatus ?
                  Container(
                    width: CustomAppTheme.fullWidth(context) * 0.61,
                    height: 42,
                    child: !model.mBookInfo.libraryStatus
                        ? CustomButtonWithProgress(
                      text: model.mBookInfo.cart.toLowerCase() ==
                          'Add to cart'.toLowerCase()
                          ? "Buy Now".toUpperCase()
                          : "Added to cart",
                      textStyle:
                      TextStyle(color: Colors.white, fontSize: 18),
                      isShowProgress: model.isBuyNowButtonProgress,
                      buttonColor: Colors.blue,
                      progressSize: 22.0,
                      onPressed: () async {
                        try {
                          if (!model.userLogin) {
                            Navigator.pushNamed(
                                context, RoutePaths.Login);
                          } else {
                            if (model.mBookInfo.cart.toLowerCase() ==
                                'Add to cart'.toLowerCase()) {
                              try {
                                if (dataConnectionStatus ==
                                    DataConnectionStatus.connected) {
                                  if (middleWare.validString(model
                                      .mBookInfo.price
                                      .toString()) ==
                                      '0' &&
                                      middleWare.validString(model
                                          .mBookInfo.originalPrice
                                          .toString()) ==
                                          '0') {
                                    FocusScope.of(context).unfocus();
                                    var status = await model.addToCart(
                                        middleWare.validString(
                                            model.mBookInfo.id));
                                    if (status
                                        .toLowerCase()
                                        .contains("success")) {
                                      showBottomSheetForBuyStatus(
                                          context,
                                          "Successfully added to My Books",
                                          model);
                                    } else {
                                      showBottomSheetForBuyStatus(
                                          context, status, model);
                                    }
                                  } else {
                                    showBottomSheetForBuyNow(
                                        middleWare,
                                        model,
                                        context,
                                        dataConnectionStatus,
                                        middleWare.validString(
                                            model.mBookInfo.id));
                                  }
                                } else {
                                  showOfflineSnackBarUsingScaffoldKey(
                                      context, scaffoldKey);
                                }
                              } catch (e) {
                                print(e);
                              }
                            } else if (model.mBookInfo.cart
                                .toLowerCase() ==
                                'Added to cart'.toLowerCase()) {
                              Navigator.pushNamed(
                                  context, RoutePaths.BookCartViewPage);
                            }
                          }
                        } catch (e) {
                          print(e);
                        }
                      },
                    )
                        : CustomButtonWithProgress(
                      text: "Read Book".toUpperCase(),
                      textStyle:
                      TextStyle(color: Colors.white, fontSize: 18),
                      isShowProgress: model.isBuyNowButtonProgress,
                      buttonColor: Colors.orange,
                      progressSize: 22.0,
                      onPressed: () async {
                        if (!model.userLogin) {
                          Navigator.pushNamed(context, RoutePaths.Login);
                        } else {
                          var openBookFirstTime =
                          await PreferenceHelper.getBool(
                              PreferenceConst.openBookFirstTime);
                          openBookFirstTime
                              ? model.getMyBookDetail(context)
                              : Navigator.pushNamed(context,
                              RoutePaths.MyPublisherBookViewPage,
                              arguments: PublisherBookArguments(
                                  bookSubjectCode:
                                  model.mBookInfo.contentDesc,
                                  bookName: model.mBookInfo.name,
                                  rootBookID: model.mBookInfo.id));
                        }
                      },
                    ),
                  ) : Container(),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Container _bookDetailView(BookDetailViewModel model, BuildContext context1) {
    return Container(
      color: Theme.of(context).backgroundColor,
      child: ListView(
        controller: scrollController,
        scrollDirection: Axis.vertical,
        children: <Widget>[
          /*_TopContentsView1(
            model: model,
            onViewCompleted: (double height) {
              topContentsHeight = height;
            },
          ),*/
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                height: 400.0,
                width: MediaQuery.of(context).size.width,
                child: Stack(
                  clipBehavior: Clip.none, children: <Widget>[
                    Container(
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage(
                                  "assets/images/book_detail_background.png"),
                              fit: BoxFit.fill,
                              alignment: Alignment.topCenter),
                          color: Colors.white),
                      width: double.infinity,
                      height: 250,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              width: double.infinity,
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      model.mBookInfo.name,
                                      style: TextStyle(
                                          height: 1.3,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white),
                                    ),
                                    SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Text(
                                          'Offered By: ',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w300,
                                              fontSize: 12.5),
                                        ),
                                        Flexible(
                                          child: Text(
                                            model.mBookInfo.authorName,
                                            style: TextStyle(
                                                color: Color(0xffF6BF5D),
                                                fontSize: 12.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 11),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 14),
                            SizedBox(
                              height: 15,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned.fill(
                      top: 100,
                      child: Center(
                        child: Stack(
                          children: <Widget>[
                            Align(
                              alignment: Alignment.center,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.4),
                                      blurRadius: 3.0, // soften the shadow
                                      spreadRadius: 0.0, //extend the shadow
                                      offset: Offset(
                                        0.0, // Move to right 10  horizontally
                                        3.0, // Move to bottom 10 Vertically
                                      ),
                                    )
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Container(
                                    width: 200,
                                    height: 230,
                                    decoration: BoxDecoration(
                                      image: DecorationImage(
                                          image: NetworkImage(
                                              model.mBookInfo.imagePath),
                                          fit: BoxFit.fill),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: model.mBookInfo.price == '0' &&
                                model.mBookInfo.originalPrice == '0'
                            ? Center(
                                child: Text(
                                  'FREE',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18.0,
                                      color: Colors.red),
                                ),
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    "\u20B9${model.mBookInfo.price}",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18.0,
                                        color: Colors.red),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Opacity(
                                      opacity: 0.5,
                                      child: Text(
                                        "\u20B9${model.mBookInfo.originalPrice}",
                                        style: TextStyle(
                                          decoration:
                                              TextDecoration.lineThrough,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 15.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              model.mBookInfo.buyStatus ?
              Container( child : !model.mBookInfo.libraryStatus
                  ? Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  height: 48,
                  child: CustomButtonWithProgress(
                    text: model.mBookInfo.cart.toLowerCase() ==
                        'Add to cart'.toLowerCase()
                        ? "Buy Now".toUpperCase()
                        : "Added to cart",
                    textStyle:
                    TextStyle(color: Colors.white, fontSize: 18),
                    isShowProgress: model.isBuyNowButtonProgress,
                    buttonColor: Colors.blue,
                    progressSize: 22.0,
                    onPressed: () async {
                      try {
                        if (!model.userLogin) {
                          Navigator.pushNamed(context, RoutePaths.Login);
                        } else {
                          if (model.mBookInfo.cart.toLowerCase() ==
                              'Add to cart'.toLowerCase()) {
                            try {
                              if (dataConnectionStatus ==
                                  DataConnectionStatus.connected) {
                                if (middleWare.validString(model
                                    .mBookInfo.price
                                    .toString()) ==
                                    '0' &&
                                    middleWare.validString(model
                                        .mBookInfo.originalPrice
                                        .toString()) ==
                                        '0') {
                                  FocusScope.of(context).unfocus();
                                  var status = await model.addToCart(
                                      middleWare.validString(
                                          model.mBookInfo.id));
                                  if (status
                                      .toLowerCase()
                                      .contains("success")) {
                                    showBottomSheetForBuyStatus(
                                        context,
                                        "Successfully added to My Books",
                                        model);
                                  } else {
                                    showBottomSheetForBuyStatus(
                                        context, status, model);
                                  }
                                } else {
                                  showBottomSheetForBuyNow(
                                      middleWare,
                                      model,
                                      context,
                                      dataConnectionStatus,
                                      middleWare.validString(
                                          model.mBookInfo.id));
                                }
                              } else {
                                showOfflineSnackBarUsingScaffoldKey(
                                    context, scaffoldKey);
                              }
                            } catch (e) {
                              print(e);
                            }
                          } else if (model.mBookInfo.cart.toLowerCase() ==
                              'Added to cart'.toLowerCase()) {
                            Navigator.pushNamed(
                                context, RoutePaths.BookCartViewPage);
                          }
                        }
                      } catch (e) {
                        print(e);
                      }
                    },
                  ),
                ),
              )
                  : Padding(
                padding: const EdgeInsets.all(10.0),
                child: Container(
                  height: 48,
                  child: CustomButtonWithProgress(
                    text: "Read Book".toUpperCase(),
                    textStyle:
                    TextStyle(color: Colors.white, fontSize: 18),
                    isShowProgress: model.isBuyNowButtonProgress,
                    buttonColor: Colors.orange,
                    progressSize: 22.0,
                    onPressed: () async {
                      if (!model.userLogin) {
                        Navigator.pushNamed(context, RoutePaths.Login);
                      } else {
                        var openBookFirstTime =
                        await PreferenceHelper.getBool(
                            PreferenceConst.openBookFirstTime);
                        openBookFirstTime
                            ? model.getMyBookDetail(context)
                            : Navigator.pushNamed(context,
                            RoutePaths.MyPublisherBookViewPage,
                            arguments: PublisherBookArguments(
                                bookSubjectCode:
                                model.mBookInfo.contentDesc,
                                bookName: model.mBookInfo.name,
                                rootBookID: model.mBookInfo.id));
                      }
                    },
                  ),
                ),
              )) : Container(),
              SizedBox(height: 2),
              Container(color: Theme.of(context).dividerColor, height: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 0.0),
                child: Material(
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: <Widget>[
                              Expanded(
                                child: Opacity(
                                  opacity: 0.6,
                                  child: Text(
                                    "Course Code",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                      //color: Colors.black54.withOpacity(0.5),
                                    ),
                                  ),
                                ),
                                flex: 2,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 20.0, right: 10.0),
                                  child: Opacity(
                                    opacity: 0.6,
                                    child: Text(
                                      " : ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black54.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                ),
                                flex: 1,
                              ),
                              Expanded(
                                child: Opacity(
                                  opacity: 0.9,
                                  child: Text(
                                    model.mBookInfo.courseCode,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                      //color: Colors.black.withOpacity(0.8),
                                    ),
                                  ),
                                ),
                                flex: 5,
                              ),
                            ]),
                        Padding(
                            padding: const EdgeInsets.only(top: 14.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.6,
                                    child: Text(
                                      "Author",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black54.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                  flex: 2,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 20.0, right: 10.0),
                                    child: Opacity(
                                      opacity: 0.6,
                                      child: Text(
                                        " : ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          /*color:
                                                Colors.black54.withOpacity(0.5),*/
                                        ),
                                      ),
                                    ),
                                  ),
                                  flex: 1,
                                ),
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.9,
                                    child: Text(
                                      model.mBookInfo.authorName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black.withOpacity(0.8),
                                      ),
                                    ),
                                  ),
                                  flex: 5,
                                ),
                              ],
                            )),
                        Padding(
                            padding: const EdgeInsets.only(top: 14.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.6,
                                    child: Text(
                                      "University",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        /*color:
                                              Colors.black54.withOpacity(0.5),*/
                                      ),
                                    ),
                                  ),
                                  flex: 2,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 20.0, right: 10.0),
                                    child: Opacity(
                                      opacity: 0.6,
                                      child: Text(
                                        " : ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          /*color:
                                                Colors.black54.withOpacity(0.5),*/
                                        ),
                                      ),
                                    ),
                                  ),
                                  flex: 1,
                                ),
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.9,
                                    child: Text(
                                      model.mBookInfo.universityName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black.withOpacity(0.8),
                                      ),
                                    ),
                                  ),
                                  flex: 5,
                                ),
                              ],
                            )),
                        Padding(
                            padding: const EdgeInsets.only(top: 14.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.6,
                                    child: Text(
                                      "Regulation",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black54.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                  flex: 2,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 20.0, right: 10.0),
                                    child: Opacity(
                                      opacity: 0.6,
                                      child: Text(
                                        " : ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          /*color:
                                                Colors.black54.withOpacity(0.5),*/
                                        ),
                                      ),
                                    ),
                                  ),
                                  flex: 1,
                                ),
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.9,
                                    child: Text(
                                      model.mBookInfo.regulation,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black.withOpacity(0.8),
                                      ),
                                    ),
                                  ),
                                  flex: 5,
                                ),
                              ],
                            )),
                        Padding(
                            padding: const EdgeInsets.only(top: 14.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.6,
                                    child: Text(
                                      "Categories",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black54.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                  flex: 2,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 20.0, right: 10.0),
                                    child: Opacity(
                                      opacity: 0.6,
                                      child: Text(
                                        " : ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          /*color:
                                                Colors.black54.withOpacity(0.5),*/
                                        ),
                                      ),
                                    ),
                                  ),
                                  flex: 1,
                                ),
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.9,
                                    child: Text(
                                      model.mBookInfo.categories,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        //color: Colors.black.withOpacity(0.8),
                                      ),
                                    ),
                                  ),
                                  flex: 5,
                                ),
                              ],
                            )),
                        Padding(
                            padding: const EdgeInsets.only(top: 14.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Opacity(
                                    opacity: 0.6,
                                    child: Text(
                                      "Format/ Type",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        /*color:
                                              Colors.black54.withOpacity(0.5),*/
                                      ),
                                    ),
                                  ),
                                  flex: 2,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 20.0, right: 10.0),
                                    child: Opacity(
                                      opacity: 0.6,
                                      child: Text(
                                        " : ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                          /*color:
                                                Colors.black54.withOpacity(0.5),*/
                                        ),
                                      ),
                                    ),
                                  ),
                                  flex: 1,
                                ),
                                Expanded(
                                  child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.max,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: <Widget>[
                                        /*Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              shape: BoxShape.rectangle,
                                              color: Color(0xffFFD3CA),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 5.5,
                                                  bottom: 5.5,
                                                  left: 12.0,
                                                  right: 12.0),
                                              child: Text(
                                                  //model.mBookInfo.fileType,
                                                  'sf',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 13.5,
                                                      color: Colors.red
                                                          .withOpacity(0.8))),
                                            ),
                                          ),*/
                                        Padding(
                                          padding: const EdgeInsets.all(0.0),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              shape: BoxShape.rectangle,
                                              color:
                                                  Colors.blue.withOpacity(0.4),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 5.5,
                                                  bottom: 5.5,
                                                  left: 12.0,
                                                  right: 12.0),
                                              child: Text("eBook",
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 13.5,
                                                      color: Colors.blue)),
                                            ),
                                          ),
                                        )
                                      ]),
                                  flex: 5,
                                ),
                              ],
                            )),
                      ],
                    ),
                  ),
                ),
              ),
              Container(color: Theme.of(context).dividerColor, height: 10),
              middleWare
                      .validString(model.mBookInfo.contentDesc)
                      .trim()
                      .isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Material(
                        color: Colors.transparent,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: 8.0, bottom: 2.0),
                                child: Opacity(
                                  opacity: 0.8,
                                  child: Text(
                                    "Description",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 19.0,
                                    ),
                                  ),
                                ),
                              ),
                              /*Opacity(
                                opacity: 0.8,
                                child: Html(
                                  data: removeTag(
                                      model.mBookInfo.contentDesc.toString()),
                                  *//*defaultTextStyle: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),*//*
                                  style: {
                                    "html": Style(
                                      fontSize: FontSize(13.1),
                                      fontWeight: FontWeight.w400,
                                    ),
                                    *//*"b": Style(
                                      fontSize: FontSize(13.1),
                                      fontWeight: FontWeight.w400,
                                    ),*//*
                                  },
                                ),
                              ),*/
                            ],
                          ),
                        ),
                      ),
                    )
                  : Container(),
              model.relatedBooks.length > 0
                  ? getRelatedBooks(model)
                  : Container(),
            ],
          ),
        ],
      ),
    );
  }

  String mHtml(String data) {
    var unescape = new HtmlUnescape();
    var text = unescape.convert(data);
    showLog("Html String :: $text");
    return text;
  }

  Column getRelatedBooks(BookDetailViewModel model) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(color: Theme.of(context).dividerColor, height: 10),
          Padding(
            padding: EdgeInsets.only(
              bottom: middleWare.minimumPadding,
            ),
            child: Material(
              color: Colors.transparent,
              child: Padding(
                padding: EdgeInsets.only(
                  top: middleWare.minimumPadding * 4,
                  left: middleWare.minimumPadding * 4,
                  bottom: middleWare.minimumPadding,
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: 8.0, bottom: 2.0),
                  child: Opacity(
                    opacity: 0.8,
                    child: Text(
                      "Related Books",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 19.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: _width,
            height: 350.0,
            margin: EdgeInsets.only(
              left: middleWare.minimumPadding * 2,
            ),
            padding: EdgeInsets.all(middleWare.minimumPadding),
            child: ListView.builder(
                //shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                physics: BouncingScrollPhysics(),
                itemCount: model.relatedBooks.length,
                itemBuilder: (BuildContext context, int index) =>
                    _relatedBooksView(model.relatedBooks[index], model)),
          ),
          middleWare.putSizedBoxHeight(70.00),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  _relatedBooksView(RelatedBooks relatedBooks, BookDetailViewModel model) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          try {
        //    model.getBookDetail(relatedBooks.id, relatedBooks.name, relatedBooks.imagePath, relatedBooks.id, context);
          } catch (e) {
            print(e);
          }
        },
        child: Padding(
          padding: EdgeInsets.only(
            left: middleWare.minimumPadding,
            right: middleWare.minimumPadding,
          ),
          child: Container(
            decoration: BoxDecoration(
                //color: Colors.red,
                border: Border.all(color: Colors.grey.withOpacity(0.5))),
            width: MediaQuery.of(context).size.width * 0.44,
            child: Padding(
              padding: EdgeInsets.only(
                top: middleWare.minimumPadding * 2,
                left: middleWare.minimumPadding * 2,
                right: middleWare.minimumPadding * 2,
                bottom: middleWare.minimumPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Hero(
                    tag: relatedBooks.id,
                    child: Image.network(relatedBooks.imagePath)
                    /*CachedNetworkImage(
                      imageUrl:
                          "${middleWare.validString(relatedBooks.imagePath)}",
                      height: 220,
                      width: double.infinity,
                      placeholder: (context, url) => Container(
                        height: 220,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border:
                                Border.all(color: Colors.grey.withOpacity(0.4))),
                        child: Icon(
                          Icons.image,
                          color: Colors.grey.withOpacity(0.3),
                          size: 70,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 220,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border:
                                Border.all(color: Colors.grey.withOpacity(0.4))),
                        child: Icon(
                          Icons.image,
                          color: Colors.grey.withOpacity(0.3),
                          size: 70,
                        ),
                      ),
                      fit: BoxFit.fill,
                    )*/,
                  ),
                  Expanded(
                      child: getItemTitle(
                          middleWare.validString(relatedBooks.name))),
                  getItemCollegeName(
                      middleWare.validString(relatedBooks.publisherName)),
                  middleWare.validString(relatedBooks.price) == '0' &&
                          middleWare.validString(relatedBooks.originalPrice) ==
                              '0'
                      ? Container(
                          margin: EdgeInsets.only(
                            top: middleWare.minimumPadding * 2,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'Free',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 17.0,
                                    color: Colors.red),
                              ),
                            ],
                          ),
                        )
                      : getItemPrice(
                          "${middleWare.strRupeeCurrency}${middleWare.validString(relatedBooks.originalPrice)}",
                          "${middleWare.strRupeeCurrency}${middleWare.validString(relatedBooks.price)}"),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Container getItemTitle(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: ConstrainedText(
          "$strTitle",
          maxLines: 2,
          textAlign: TextAlign.left,
          style:
              middleWare.customTextStyle(12.00, Colors.black, 'Roboto', true),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemPrice(String strPrice, String strDiscountPrice) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              "$strPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 11.00,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            middleWare.putSizedBoxWidth(10.00),
            Text(
              "$strDiscountPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style:
                  middleWare.customTextStyle(14.00, Colors.red, 'Roboto', true),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getItemCollegeName(String strCollegeName) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: ConstrainedText(
          "$strCollegeName",
          maxLines: 1,
          textAlign: TextAlign.left,
          style:
              middleWare.customTextStyle(11.00, Colors.grey, 'Roboto', false),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  showBottomSheetForBuyNow(
      MiddleWare middleWare,
      BookDetailViewModel model,
      BuildContext context,
      DataConnectionStatus dataConnectionStatus,
      String strId) async {
    bool isBusy = false;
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
                padding: EdgeInsets.all(14.0),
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
                      padding: const EdgeInsets.all(14.0),
                      child: Text(
                        "No physical copy will be delivered. The ebooks offered through uLektz platform are "
                        "designed to be read-only through web-browsers or uLektz ebook reader apps.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                    middleWare.putSizedBoxHeight(10.00),
                    Center(
                      child: Text(
                        "For any queries write to",
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.black.withOpacity(0.7),
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                    Center(
                      child: Text(
                        middleWare.strEmailSupport,
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: EdgeInsets.only(
                        top: middleWare.minimumPadding * 2,
                        left: middleWare.minimumPadding * 2,
                        right: middleWare.minimumPadding * 2,
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 45,
                        child: CustomBottomSheetButtonWithProgress(
                          text: "proceed to checkout".toUpperCase(),
                          isShowProgress: isBusy,
                          onNetworkError: () {
                            state(() {
                              isBusy = false;
                            });
                          },
                          onPressed: () async {
                            FocusScope.of(context).unfocus();
                            if (!isBusy) {
                              try {
                                state(() {
                                  isBusy = true;
                                });
                                var status = await model.addToCart(strId);
                                Navigator.pop(context);
                                state(() {
                                  isBusy = false;
                                });
                                if (status.toLowerCase().contains("success")) {
                                  showToast(context, status);
                                  Navigator.pushNamed(
                                      context, RoutePaths.BookCartViewPage);
                                } else {
                                  showToast(context, status);
                                }
                              } catch (e) {
                                print(e);
                              }
                            }
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        top: middleWare.minimumPadding * 2,
                        left: middleWare.minimumPadding * 2,
                        right: middleWare.minimumPadding * 2,
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 45,
                        child: FlatButton(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          color: Theme.of(context).hoverColor,
                          child: Text(
                            "Cancel".toUpperCase(),
                            style:
                                TextStyle(fontSize: 17.2, color: primaryColor),
                          ),
                          onPressed: () async {
                            try {
                              Navigator.pop(context);
                            } catch (e) {
                              print(e);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }

  showBottomSheetForBuyStatus(BuildContext context, String alertMessage,
      BookDetailViewModel model) async {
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
                          "Alert",
                          style: TextStyle(
                              fontSize: 21, fontWeight: FontWeight.w600),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () {
                            model.getBookStoreDetail(model.mBookInfo.id);
                            model.getMyBookDetail(context);
                            Navigator.pop(context);
                          },
                        )
                      ],
                    ),
                    Center(
                      child: CircleAvatar(
                        backgroundColor: alertMessage
                            .contains("Book already added in my books")
                            ? Colors.red.withOpacity(0.9)
                            : Colors.green.withOpacity(0.9),
                        radius: 30,
                        child: Icon(
                          alertMessage
                              .contains("Book already added in my books")
                              ? Icons.error_outline
                              : Icons.check,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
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
                            model.getBookStoreDetail(model.mBookInfo.id);
                            model.getMyBookDetail(context);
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

  showToast(BuildContext context, String strMsg) {
    try {
      middleWare.showToastMsg("${middleWare.validString(strMsg)}", 13.00,
          Colors.black, Colors.white, Toast.LENGTH_SHORT);
    } catch (e) {
      print(e);
    }
  }

  _scrollListener() {
    scrollController = new ScrollController();
    scrollController.addListener(() async {
      var pixels = scrollController.position.pixels;
      if (pixels > topContentsHeight) {
        visibleBottomPriceView.value = true;
      } else {
        visibleBottomPriceView.value = false;
      }
    });
  }
}

class _TopContentsView1 extends StatefulWidget {
  final BookDetailViewModel model;
  final Function(double height) onViewCompleted;

  _TopContentsView1({this.model, this.onViewCompleted});

  @override
  __TopContentsViewState1 createState() => __TopContentsViewState1();
}

class __TopContentsViewState1 extends State<_TopContentsView1> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      widget.onViewCompleted(context.size.height);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 400.0,
          width: MediaQuery.of(context).size.width,
          child: Stack(
            clipBehavior: Clip.none, children: <Widget>[
              Container(
                decoration: BoxDecoration(
                    image: DecorationImage(
                        image: AssetImage(
                            "assets/images/book_detail_background.png"),
                        fit: BoxFit.fill,
                        alignment: Alignment.topCenter),
                    color: Colors.white),
                width: double.infinity,
                height: 250,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.model.mBookInfo.name,
                                style: TextStyle(
                                    height: 1.3,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white),
                              ),
                              SizedBox(height: 14),
                              Row(
                                children: [
                                  Text(
                                    'Offered By: ',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w300,
                                        fontSize: 12.5),
                                  ),
                                  Flexible(
                                    child: Text(
                                      widget.model.mBookInfo.authorName,
                                      style: TextStyle(
                                          color: Color(0xffF6BF5D),
                                          fontSize: 12.5),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 11),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 14),
                      SizedBox(
                        height: 15,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                top: 100,
                child: Center(
                  child: Stack(
                    children: <Widget>[
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.4),
                                blurRadius: 3.0, // soften the shadow
                                spreadRadius: 0.0, //extend the shadow
                                offset: Offset(
                                  0.0, // Move to right 10  horizontally
                                  3.0, // Move to bottom 10 Vertically
                                ),
                              )
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Container(
                              width: 200,
                              height: 230,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                    image: NetworkImage(
                                        widget.model.mBookInfo.imagePath),
                                    fit: BoxFit.fill),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: widget.model.mBookInfo.price == '0' &&
                          widget.model.mBookInfo.originalPrice == '0'
                      ? Center(
                          child: Text(
                            'FREE',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 18.0,
                                color: Colors.red),
                          ),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              "\u20B9${widget.model.mBookInfo.price}",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18.0,
                                  color: Colors.red),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Opacity(
                                opacity: 0.5,
                                child: Text(
                                  "\u20B9${widget.model.mBookInfo.originalPrice}",
                                  style: TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15.0,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TopContentsView extends StatefulWidget {
  final BookDetailViewModel model;
  final Function(double height) onViewCompleted;

  _TopContentsView({this.model, this.onViewCompleted});

  @override
  __TopContentsViewState createState() => __TopContentsViewState();
}

class __TopContentsViewState extends State<_TopContentsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      widget.onViewCompleted(context.size.height);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 400.0,
          width: MediaQuery.of(context).size.width,
          child: Stack(
            clipBehavior: Clip.none, children: <Widget>[
              Container(
                decoration: BoxDecoration(
                    image: DecorationImage(
                        image: AssetImage(
                            "assets/images/book_detail_background.png"),
                        fit: BoxFit.fill,
                        alignment: Alignment.topCenter),
                    color: Colors.white),
                width: double.infinity,
                height: 250,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.model.mBookInfo.name,
                                style: TextStyle(
                                    height: 1.3,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white),
                              ),
                              SizedBox(height: 14),
                              Row(
                                children: [
                                  Text(
                                    'Offered By: ',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w300,
                                        fontSize: 12.5),
                                  ),
                                  Flexible(
                                    child: Text(
                                      widget.model.mBookInfo.authorName,
                                      style: TextStyle(
                                          color: Color(0xffF6BF5D),
                                          fontSize: 12.5),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 11),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 14),
                      SizedBox(
                        height: 15,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                top: 100,
                child: Center(
                  child: Stack(
                    children: <Widget>[
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.4),
                                blurRadius: 3.0, // soften the shadow
                                spreadRadius: 0.0, //extend the shadow
                                offset: Offset(
                                  0.0, // Move to right 10  horizontally
                                  3.0, // Move to bottom 10 Vertically
                                ),
                              )
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Container(
                              width: 200,
                              height: 230,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                    image: NetworkImage(
                                        widget.model.mBookInfo.imagePath),
                                    fit: BoxFit.fill),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: widget.model.mBookInfo.price == '0' &&
                          widget.model.mBookInfo.originalPrice == '0'
                      ? Center(
                          child: Text(
                            'FREE',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 18.0,
                                color: Colors.red),
                          ),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              "\u20B9${widget.model.mBookInfo.price}",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18.0,
                                  color: Colors.red),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Opacity(
                                opacity: 0.5,
                                child: Text(
                                  "\u20B9${widget.model.mBookInfo.originalPrice}",
                                  style: TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15.0,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
