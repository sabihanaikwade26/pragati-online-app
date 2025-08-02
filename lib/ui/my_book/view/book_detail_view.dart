import 'dart:async';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:html/parser.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/AddTo_Cart/View/AddToCart_ButtonView.dart';
import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/expandable_text.dart';
import 'package:ulektz/widgets/rating_Bar.dart';
import 'package:ulektz/widgets/sliver_fab.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/products.dart';
import 'package:pinch_zoom/pinch_zoom.dart';
import '../../../core/services/api/ulektz_apis.dart';
import '../../base_widget.dart';

class BookDetailView extends StatefulWidget {
  final BookDetailViewArguments arguments;

  BookDetailView({this.arguments});

  @override
  _BookDetailViewState createState() => _BookDetailViewState();
}

class _BookDetailViewState extends State<BookDetailView>
    with SingleTickerProviderStateMixin {
  var html;
  String imagePrefixPath = '';
  MiddleWare middleWare = MiddleWare();
  double _width = 0.0;
  DataConnectionStatus dataConnectionStatus;
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();
  double topContentsHeight = 0;
  ValueNotifier<bool> visibleBottomPriceView = ValueNotifier(false);
  ScrollController scrollController;
  bool isAppBarExpanded = false;
  double titleHeight = 10.0;
  double bookCoverImageWidth = 100.0;
  bool isselectedprint = false, isselectedebook = false, isselectedboth = false;
  ValueNotifier<double> appBarBouncingHeight = ValueNotifier(0);
  Completer<wooComApiHandler> bookDetailViewModelCompleter = Completer();
//  BookDetailViewModel bookDetailViewModel=BookDetailViewModel();
  TabController _tabController;
  wooComApiHandler wooComapihandler = wooComApiHandler();
  String authors_name = "",
      pages = "",
      isbn = "",
      language = "",
      publisher = "",
      edition = "",
      publishing_year = "",
      upload_type = "",
      epub_upload_file = "",
      ebook_regular_price = "",
      ebook_sale_price = "",
      both_regular_price = "",
      both_sale_price = "",
      lifetime_validity = "",
      ebookvalidity_period_type = "",
      ebookvalidity_period = "",
      ebook_validity_days = "",
      relattedAuthors_name = "",
      relattedupload_type = "";
  double ebookGST = 0.0, printGST = 0.0, bothGST = 0.0;
  int additemcount = 1;
  bool noteSelectPurchesType = false;
  bool isLoading = false, ebookonly = false;
  bool buyIsLoading = false, buttonstatus = false;
  var purchasedBookList;
  UlektzApis ulektzApis=UlektzApis();

  @override
  void initState() {
    imagePrefixPath = CommonConst.awsPath;
    for (final mapEntry in widget.arguments.bookdetailsList.metaData) {
      final key = mapEntry.key;
      if (key.startsWith("authors_name")) {
        authors_name = mapEntry.value;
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
        publishing_year = mapEntry.value;
      } else if (key.startsWith("upload_type")) {
        upload_type = mapEntry.value;
      } else if (key.startsWith("epub_upload_file")) {
        epub_upload_file = mapEntry.value;
      } else if (key.startsWith("ebook_regular_price")) {
        ebook_regular_price = mapEntry.value;
      } else if (key.startsWith("ebook_sale_price")) {
        ebook_sale_price = mapEntry.value;
      } else if (key.startsWith("both_regular_price")) {
        both_regular_price = mapEntry.value;
      } else if (key.startsWith("both_sale_price")) {
        both_sale_price = mapEntry.value;
      } else if (key.startsWith("lifetime_validity")) {
        lifetime_validity = mapEntry.value;
      } else if (key.startsWith("ebook_validity_period_type")) {
        ebookvalidity_period_type = mapEntry.value;
      } else if (key.contains("ebook_validity_period")) {
        ebookvalidity_period = mapEntry.value;
      } else if (key.startsWith("ebook_validity_days")) {
        ebook_validity_days = mapEntry.value;
      }

      //print('Key: $key'); // Key: a, Value: 1 ...
    }

    super.initState();
    _tabController = new TabController(length: 2, vsync: this);
  }

  double _textSize(String text, TextStyle style) {
    /*final TextPainter textPainter = TextPainter(
        text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)
      ..layout(minWidth: 0, maxWidth: double.infinity);
    return textPainter.size;*/
  }

  @override
  Widget build(BuildContext context) {
    _width = MediaQuery.of(context).size.width;
    _scrollListener();
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Builder(
      builder: (context1) {
        return Scaffold(
          key: scaffoldKey,
          body: Container(
            color: Theme.of(context).backgroundColor,
            child: Stack(
              children: [
                SliverContainer(
                  titleHeight: titleHeight,
                  onExpanded: (bool isExpand) {
                    setState(() {
                      isAppBarExpanded = isExpand;
                    });
                  },
                  onChangeScrollPosition: (double pixels) {
                    //330
                    if (pixels > 330 + titleHeight) {
                      visibleBottomPriceView.value = true;
                    } else {
                      visibleBottomPriceView.value = false;
                    }
                  },
                  onBounceHeightChanged: (double bounceHeight) {
                    appBarBouncingHeight.value = bounceHeight;
                  },
                  floatingActionButton: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      width: 210,
                      height: 210,
                      //color: Colors.red,
                      child: Hero(
                        tag: widget.arguments.bookdetailsList.id,
                        child: Container(
                          child: Center(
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
                                child: widget.arguments.bookdetailsList.images
                                                .length >
                                            0 &&
                                        widget.arguments.bookdetailsList
                                            .images[0].src.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          _showMyDialog(
                                              widget.arguments.bookdetailsList
                                                  .images[0].src,
                                              widget.arguments.bookdetailsList
                                                  .name);
                                        },
                                        child: Image.network(widget.arguments
                                            .bookdetailsList.images[0].src),
                                      )
                                    : Container(
                                  width: 180,
                                  height: 210,
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            border: Border.all(
                                                color: Colors.grey
                                                    .withOpacity(0.4))),
                                        child: Image.asset(
                                          'assets/images/pragati_empty_book.png',
                                          fit: BoxFit.fill,
                                        ),
                                      )
                                /*CachedNetworkImage(
                                  imageUrl: widget.arguments.imagePath,
                                  fit: BoxFit.fitHeight,
                                  placeholder: (context, url) => Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color:
                                                Colors.grey.withOpacity(0.4))),
                                    child: Icon(
                                      Icons.image,
                                      color: Colors.grey.withOpacity(0.3),
                                      size: 60,
                                    ),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color:
                                                Colors.grey.withOpacity(0.4))),
                                    child: Icon(
                                      Icons.image,
                                      color: Colors.grey.withOpacity(0.3),
                                      size: 60,
                                    ),
                                  ),
                                )*/
                                ,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  expandedHeight: 140.00,
                  slivers: <Widget>[
                    _topBannerView(),
                    SliverList(
                      delegate: SliverChildListDelegate(
                        [
                          Padding(
                            padding: const EdgeInsets.only(top: 10.0),
                            child: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
                                model: wooComApiHandler(),
                                onModelReady: (model) async {
                                  model.getgst();
                                 // ulektzApis.getPurchasedBooks(context);

                                  ebookGST = await PreferenceHelper.getDouble(
                                      PreferenceConst.ebookgst);
                                  showLog("ebookgst $ebookGST");
                                  printGST = await PreferenceHelper.getDouble(
                                      PreferenceConst.printgst);
                                  showLog("ebookgst $printGST");
                                  bothGST = await PreferenceHelper.getDouble(
                                      PreferenceConst.bothgst);
                                  showLog("bothgst $bothGST");
                                  purchasedBookList =
                                      await PreferenceHelper.getString(
                                          PreferenceConst.purchasedBooks);
                                  showLog("prefdata $purchasedBookList");

                                  if (ebookonly) {
                                    if (purchasedBookList.contains(widget
                                        .arguments.bookdetailsList.id
                                        .toString())) {
                                      buttonstatus = true;
                                    } else {
                                      buttonstatus = false;
                                    }
                                  }
                                  await wooComapihandler.getrelatedbooks(
                                      relattedId: widget.arguments
                                          .bookdetailsList.relatedIds);

                                  // await model.getWooRelattedBooks(context:context,bookId:widget.arguments.bookdetailsList.id.toString(),perPage: "10" );
                                  // print('parent book id${widget.arguments.bookdetailsList.id}');
                                  /*await model
                                      .getBookStoreDetail(widget.arguments.id);
                                  if (model.state == ViewState.IDLE) {
                                    if (!bookDetailViewModelCompleter
                                        .isCompleted) {
                                      bookDetailViewModelCompleter
                                          .complete(model);
                                    }
                                  }
                                  await model.getMyBookDetail(context);*/
                                  return true;
                                },
                                builder: (context, model, child) {
                                  return /*model.state == ViewState.BUSY
                                      ? Padding(
                                          padding: const EdgeInsets.all(28.0),
                                          child: Container(
                                            child: Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          ),
                                        )
                                      :*/
                                      _woocmrsbookDetailView(
                                          context, wooComapihandler);
                                }),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                FutureBuilder<wooComApiHandler>(
                    future: bookDetailViewModelCompleter.future,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Container();
                      return ValueListenableBuilder<Object>(
                        valueListenable: visibleBottomPriceView,
                        builder: (context, value, child) {
                          return AnimatedPositioned(
                            duration: Duration(milliseconds: 400),
                            bottom: value ? 0 : -78,
                            child: snapshot.data.state == ViewState.BUSY
                                ? Container()
                                : Container(
                                    // child: snapshot.data.mBookInfo.buyStatus
                                    //     ? _bottomPriceView(snapshot.data)
                                    //     : Container(),
                                    ),
                          );
                        },
                      );
                    }),
              ],
            ),
          ),
        );
      },
    );
  }

  Container _topBannerView() {
    return Container(
      child: SliverAppBar(
        stretch: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back_ios_outlined,
            color: isAppBarExpanded ? Colors.black : Colors.black,
          ),
        ),
        title: Text(
          'Details',
          style: TextStyle(
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        // Text(
        //   isAppBarExpanded ? widget.arguments.bookName : "",
        //   style: TextStyle(
        //       fontSize: 18,
        //       color: isAppBarExpanded ? Colors.black : Colors.white),
        // ),
        titleSpacing: 5,
        iconTheme: IconThemeData(color: Colors.white),
        expandedHeight: 220.0 + titleHeight,
        pinned: true,
        flexibleSpace: new FlexibleSpaceBar(
          stretchModes: [StretchMode.zoomBackground, StretchMode.fadeTitle],
          background: Container(
            decoration: BoxDecoration(
                // image: DecorationImage(
                //     image:
                //         AssetImage("assets/images/book_detail_background.png"),
                //     fit: BoxFit.cover,
                //     alignment: Alignment.topCenter),
                color: Colors.white),
            width: double.infinity,
            //height: 250,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  ValueListenableBuilder<double>(
                      valueListenable: appBarBouncingHeight,
                      builder: (context, value, child) {
                        return Padding(
                          padding: EdgeInsets.only(top: value),
                          child: Container(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // SizedBox(height: 60),
                                  // SizedWidget(
                                  //   onViewRendered: (Size size) {
                                  //     setState(() {
                                  //       titleHeight = size.height;
                                  //       showLog(
                                  //           "BookDetailView :: build() :: titleHeight => $titleHeight");
                                  //     });
                                  //   },
                                  //   child: Text(
                                  //     widget.arguments.bookName,
                                  //     style: TextStyle(
                                  //         height: 1.3,
                                  //         fontSize: 22,
                                  //         fontWeight: FontWeight.w600,
                                  //         color: Colors.white),
                                  //   ),
                                  // ),
                                  // SizedBox(height: 10),
                                  // Row(
                                  //   children: [
                                  //     Text(
                                  //       'Offered By: ',
                                  //       style: TextStyle(
                                  //           color: Colors.white,
                                  //           fontWeight: FontWeight.w300,
                                  //           fontSize: 12.5),
                                  //     ),
                                  //     Flexible(
                                  //       child: FutureBuilder<BookDetailViewModel>(
                                  //         future: bookDetailViewModelCompleter.future,
                                  //         builder: (context, snapshot) {
                                  //           if(!snapshot.hasData) return Text("");
                                  //           return Text(
                                  //             snapshot.data.mBookInfo != null
                                  //                 ? snapshot.data.mBookInfo.authorName
                                  //                 : "",
                                  //             style: TextStyle(
                                  //                 color: Color(0xffF6BF5D), fontSize: 12.5),
                                  //           );
                                  //         }
                                  //       ),
                                  //     ),
                                  //   ],
                                  // ),
                                  // SizedBox(height: 11),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                  SizedBox(height: 14),
                  //SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showMyDialog(String src, String name) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(right: 10, left: 10),
          child: AlertDialog(
              scrollable: true,
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(15.0))),
              insetPadding: EdgeInsets.zero,
              contentPadding: EdgeInsets.zero,
              clipBehavior: Clip.antiAliasWithSaveLayer,

              //shape: BoxDecoration(),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10)),
                          child: Icon(
                            Icons.clear,
                            color: Colors.black,
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                    ),
                    child: Container(
                      height: MediaQuery.of(context).size.height / 1.6,
                      width: MediaQuery.of(context).size.width,
                      child: PinchZoom(
                        child: Image.network(src),
                        resetDuration: const Duration(milliseconds: 100),
                        maxScale: 2.5,
                        onZoomStart: () {
                          showLog('Start zooming');
                        },
                        onZoomEnd: () {
                          showLog('Stop zooming');
                        },
                      ),
                    ),
                  )
                ],
              )),
        );
      },
    );
  }

  Widget _woocmrsbookDetailView(
      BuildContext context1, wooComApiHandler wooComapihandler) {
    return wooComapihandler.products != null
        ? Container(
            color: Theme.of(context).backgroundColor,
            child: ListView(
              controller: scrollController,
              shrinkWrap: true,
              physics: ClampingScrollPhysics(),
              scrollDirection: Axis.vertical,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 10, right: 10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      contentstatus('New'),
                      spacer(10.0, 0.0),
                      getItemCollegeName(
                          widget.arguments.bookdetailsList.categories[0].name),
                      spacer(10.0, 0.0),
                      Text(
                        widget.arguments.bookdetailsList.name,
                        style: TextStyle(
                            height: 1.3,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.black),
                      ),
                      // spacer(10.0, 0.0),
                      // putRatingsValue("753"),
                      spacer(15.0, 0.0),
                      widget.arguments.bookdetailsList.regularPrice != '' ||
                              ebook_regular_price != '' ||
                              both_regular_price != ''
                          ? pebvaluepresent()
                          : SizedBox(),
                      //Select any one of below pricing option.

                      /*Container(
                        width: 130,
                        decoration:BoxDecoration(
                            color: Colors.grey[100],
                            //borderRadius: BorderRadius.circular(10)
                        ),
                        child: Center(
                          child: Row(
                            //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              _decrementButton(additemcount),
                              Text(
                                '${additemcount}',
                                style: TextStyle(fontSize: 18.0),
                              ),
                              _incrementButton(additemcount),
                            ],
                          ),
                        ),
                      ),*/

                      //   showsocialmedialist(),
                      // spacer(10.0, 0.0),
                      // Container(
                      //   alignment: Alignment.center,
                      //   height: 50,
                      //   width: double.infinity,
                      //   decoration: BoxDecoration(
                      //       color: buttoncolor,
                      //       borderRadius: BorderRadius.circular(5)),
                      //   child: Text('Add to cart',
                      //       style:
                      //           TextStyle(color: Colors.white, fontSize: 18)),
                      // ),
                      /* Padding(
                  padding: const EdgeInsets.only(bottom: 10.0, top: 0),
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
                                        fontSize: 19.0,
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
                                          fontSize: 19.0,
                                          color: Colors.red),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 10.0),
                                      child: Opacity(
                                        opacity: 0.5,
                                        child: Text(
                                          model.mBookInfo.originalPrice == '0' ? "" : "\u20B9${model.mBookInfo.originalPrice}",
                                          style: TextStyle(
                                            decoration:
                                                TextDecoration.lineThrough,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15.2,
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
                ),*/

                      ///read or cart status button

                      /*          model.mBookInfo.buyStatus ?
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
                                showLog(e);
                              }
                            } else if (model.mBookInfo.cart.toLowerCase() ==
                                'Added to cart'.toLowerCase()) {
                              Navigator.pushNamed(
                                  context, RoutePaths.BookCartViewPage);
                            }
                          }
                        } catch (e) {
                          showLog(e);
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
                )) : Container(),*/

                      SizedBox(height: 2),
                      // _tabSection(),
                      // tabview(),
                      Container(
                        height: 460,
                        width: double.infinity,
                        color: Colors.white,
                        child: Column(
                          children: [
                            TabBar(
                              unselectedLabelColor: Colors.grey,
                              labelColor: Colors.black,
                              indicatorWeight: 5,
                              tabs: [
                                Tab(
                                  text: "Details",
                                ),
                                Tab(
                                  text: "Description",
                                ),
                              ],
                              controller: _tabController,
                              indicatorSize: TabBarIndicatorSize.tab,
                            ),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  SingleChildScrollView(
                                    scrollDirection: Axis.vertical,
                                    physics: ClampingScrollPhysics(),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 0.0),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: Padding(
                                          padding: const EdgeInsets.all(20.0),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: <Widget>[]),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 14.0),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Opacity(
                                                          opacity: 0.6,
                                                          child: Text(
                                                            "Author",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              fontSize: 13.5,
                                                              //color: Colors.black54.withOpacity(0.5),
                                                            ),
                                                          ),
                                                        ),
                                                        flex: 2,
                                                      ),
                                                      Expanded(
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20.0,
                                                                  right: 10.0),
                                                          child: Opacity(
                                                            opacity: 0.6,
                                                            child: Text(
                                                              " : ",
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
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
                                                            authors_name == ""
                                                                ? "-"
                                                                : authors_name,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 14.0),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Opacity(
                                                          opacity: 0.6,
                                                          child: Text(
                                                            "ISBN 13",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20.0,
                                                                  right: 10.0),
                                                          child: Opacity(
                                                            opacity: 0.6,
                                                            child: Text(
                                                              " : ",
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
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
                                                            isbn == ""
                                                                ? "-"
                                                                : isbn,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 14.0),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Opacity(
                                                          opacity: 0.6,
                                                          child: Text(
                                                            "Publisher",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              fontSize: 13.5,
                                                              //color: Colors.black54.withOpacity(0.5),
                                                            ),
                                                          ),
                                                        ),
                                                        flex: 2,
                                                      ),
                                                      Expanded(
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20.0,
                                                                  right: 10.0),
                                                          child: Opacity(
                                                            opacity: 0.6,
                                                            child: Text(
                                                              " : ",
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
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
                                                            publisher == ""
                                                                ? "-"
                                                                : publisher,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                padding: const EdgeInsets.only(
                                                    top: 14.0),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: <Widget>[
                                                    Expanded(
                                                      child: Opacity(
                                                        opacity: 0.6,
                                                        child: Text(
                                                          "Edition",
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            fontSize: 13.5,
                                                            //color: Colors.black54.withOpacity(0.5),
                                                          ),
                                                        ),
                                                      ),
                                                      flex: 2,
                                                    ),
                                                    Expanded(
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                    .only(
                                                                left: 20.0,
                                                                right: 10.0),
                                                        child: Opacity(
                                                          opacity: 0.6,
                                                          child: Text(
                                                            " : ",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                          edition == ""
                                                              ? "-"
                                                              : edition,
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            fontSize: 13.5,
                                                            //color: Colors.black.withOpacity(0.8),
                                                          ),
                                                        ),
                                                      ),
                                                      flex: 5,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 14.0),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Opacity(
                                                          opacity: 0.6,
                                                          child: Text(
                                                            "Pages",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20.0,
                                                                  right: 10.0),
                                                          child: Opacity(
                                                            opacity: 0.6,
                                                            child: Text(
                                                              " : ",
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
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
                                                            pages == ""
                                                                ? "-"
                                                                : pages,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 14.0),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Opacity(
                                                          opacity: 0.6,
                                                          child: Text(
                                                            "Languages",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20.0,
                                                                  right: 10.0),
                                                          child: Opacity(
                                                            opacity: 0.6,
                                                            child: Text(
                                                              " : ",
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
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
                                                            language == ""
                                                                ? "-"
                                                                : language,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 14.0),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    mainAxisSize:
                                                        MainAxisSize.max,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: Opacity(
                                                          opacity: 0.6,
                                                          child: Text(
                                                            "Publishing Year",
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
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
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20.0,
                                                                  right: 10.0),
                                                          child: Opacity(
                                                            opacity: 0.6,
                                                            child: Text(
                                                              " : ",
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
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
                                                            publishing_year ==
                                                                    ""
                                                                ? "-"
                                                                : publishing_year,
                                                            style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              fontSize: 13.5,
                                                              //color: Colors.black.withOpacity(0.8),
                                                            ),
                                                          ),
                                                        ),
                                                        flex: 5,
                                                      ),
                                                    ],
                                                  )),

                                              ///book formate label
                                              // Padding(
                                              //     padding: const EdgeInsets.only(
                                              //         top: 14.0),
                                              //     child: Row(
                                              //       crossAxisAlignment:
                                              //           CrossAxisAlignment.center,
                                              //       mainAxisSize:
                                              //           MainAxisSize.max,
                                              //       mainAxisAlignment:
                                              //           MainAxisAlignment.start,
                                              //       children: <Widget>[
                                              //         Expanded(
                                              //           child: Opacity(
                                              //             opacity: 0.6,
                                              //             child: Text(
                                              //               "Format/ Type",
                                              //               style: TextStyle(
                                              //                 fontWeight:
                                              //                     FontWeight.w700,
                                              //                 fontSize: 13.5,
                                              //                 /*color:
                                              //     Colors.black54.withOpacity(0.5),*/
                                              //               ),
                                              //             ),
                                              //           ),
                                              //           flex: 2,
                                              //         ),
                                              //         Expanded(
                                              //           child: Padding(
                                              //             padding:
                                              //                 const EdgeInsets
                                              //                         .only(
                                              //                     left: 20.0,
                                              //                     right: 10.0),
                                              //             child: Opacity(
                                              //               opacity: 0.6,
                                              //               child: Text(
                                              //                 " : ",
                                              //                 style: TextStyle(
                                              //                   fontWeight:
                                              //                       FontWeight
                                              //                           .w700,
                                              //                   fontSize: 13.5,
                                              //                   /*color:
                                              //       Colors.black54.withOpacity(0.5),*/
                                              //                 ),
                                              //               ),
                                              //             ),
                                              //           ),
                                              //           flex: 1,
                                              //         ),
                                              //         Expanded(
                                              //           child: Row(
                                              //               crossAxisAlignment:
                                              //                   CrossAxisAlignment
                                              //                       .center,
                                              //               mainAxisSize:
                                              //                   MainAxisSize.max,
                                              //               mainAxisAlignment:
                                              //                   MainAxisAlignment
                                              //                       .start,
                                              //               children: <Widget>[
                                              //                 /*Container(
                                              //   decoration: BoxDecoration(
                                              //     borderRadius:
                                              //         BorderRadius.circular(4),
                                              //     shape: BoxShape.rectangle,
                                              //     color: Color(0xffFFD3CA),
                                              //   ),
                                              //   child: Padding(
                                              //     padding: const EdgeInsets.only(
                                              //         top: 5.5,
                                              //         bottom: 5.5,
                                              //         left: 12.0,
                                              //         right: 12.0),
                                              //     child: Text(
                                              //         //model.mBookInfo.fileType,
                                              //         'sf',
                                              //         style: TextStyle(
                                              //             fontWeight:
                                              //                 FontWeight.w700,
                                              //             fontSize: 13.5,
                                              //             color: Colors.red
                                              //                 .withOpacity(0.8))),
                                              //   ),
                                              // ),*/
                                              //                 Padding(
                                              //                   padding:
                                              //                       const EdgeInsets
                                              //                           .all(0.0),
                                              //                   child: Container(
                                              //                     decoration:
                                              //                         BoxDecoration(
                                              //                       borderRadius:
                                              //                           BorderRadius
                                              //                               .circular(
                                              //                                   4),
                                              //                       shape: BoxShape
                                              //                           .rectangle,
                                              //                       color: Colors
                                              //                           .blue
                                              //                           .withOpacity(
                                              //                               0.4),
                                              //                     ),
                                              //                     child: Padding(
                                              //                       padding: const EdgeInsets
                                              //                               .only(
                                              //                           top: 5.5,
                                              //                           bottom:
                                              //                               5.5,
                                              //                           left:
                                              //                               12.0,
                                              //                           right:
                                              //                               12.0),
                                              //                       child: Text(
                                              //                           "eBook",
                                              //                           style: TextStyle(
                                              //                               fontWeight: FontWeight
                                              //                                   .w700,
                                              //                               fontSize:
                                              //                                   13.5,
                                              //                               color:
                                              //                                   Colors.blue)),
                                              //                     ),
                                              //                   ),
                                              //                 )
                                              //               ]),
                                              //           flex: 5,
                                              //         ),
                                              //       ],
                                              //     )),
                                              SizedBox(height: 12),

                                              ///book note:
                                              /*Container(
                                                decoration: BoxDecoration(
                                                    border: Border.all(
                                                        width: 0.7,
                                                        color: Colors.grey
                                                            .withOpacity(0.8)),
                                                    borderRadius:
                                                        BorderRadius.circular(6)),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          14.0, 11.0, 14.0, 11.0),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "Note:",
                                                        style: TextStyle(
                                                            color: Colors.orange,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            fontSize: 12.8),
                                                      ),
                                                      SizedBox(width: 4),
                                                      Flexible(
                                                        child: Text(
                                                          "This is a digital eBook. No physical copy of this ebook will be delivered. This ebook can be accessed only through this web platform or uLektz readers supported mobile app.",
                                                          textAlign:
                                                              TextAlign.justify,
                                                          style: TextStyle(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              )*/
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  SingleChildScrollView(
                                    scrollDirection: Axis.vertical,
                                    physics: ClampingScrollPhysics(),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10.0),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: Padding(
                                          padding: const EdgeInsets.all(20.0),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              removetag(widget.arguments
                                                  .bookdetailsList.description),
                                              removetag(widget
                                                  .arguments
                                                  .bookdetailsList
                                                  .shortDescription),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  //: Container(),
                                ],
                                controller: _tabController,
                              ),
                            ),
                          ],
                        ),
                      ),

                      ///changes rlated books
                      //  model.woorelattedBooks.length > 0 ?

                      wooComapihandler.relatedBooks.length > 0
                          ? wooComapihandler.relatedBooks.length ==
                                  widget.arguments.bookdetailsList.relatedIds
                                      .length
                              ? getRelatedBooks(wooComapihandler)
                              : showShimmerLoader()
                          : Container()

                      //: Container(),
                    ],
                  ),
                ),
              ],
            ),
          )
        : SizedBox();
  }

  Widget pebvaluepresent() {
    return ListView(
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      children: [
        upload_type == ""
            ? printType()
            : widget.arguments.bookdetailsList.regularPrice != '' &&
                    ebook_regular_price != '' &&
                    both_regular_price != ''
                ? alltype()
                : widget.arguments.bookdetailsList.regularPrice != '' &&
                        ebook_regular_price != ''
                    ? petype()
                    : ebook_regular_price != ''
                        ? ebookType()
                        : printType(),
        spacer(15.0, 0.0),
        Visibility(
          visible: noteSelectPurchesType,
          child: Padding(
            padding: const EdgeInsets.only(
              bottom: 10,
            ),
            child: Center(
                child: Text(
              ' Note: Select any one of below pricing option.',
              style: TextStyle(color: Colors.red),
            )),
          ),
        ),
        widget.arguments.bookdetailsList.sku.isNotEmpty
            ? Row(
                children: [
                  Text('SKU : ',
                      style: TextStyle(
                          height: 1.3,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54)),
                  Text('${widget.arguments.bookdetailsList.sku}',
                      style: TextStyle(
                          height: 1.3,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.black)),
                ],
              )
            : SizedBox(
                height: 0,
                width: 0,
              ),
        spacer(15.0, 0.0),
        stackstatus(
            "${widget.arguments.bookdetailsList.stockStatus[0].toUpperCase()}${widget.arguments.bookdetailsList.stockStatus.substring(1).toLowerCase()}"),
        spacer(15.0, 0.0),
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
            isselectedebook == true || ebookonly
                ? Text(
                    '1',
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500),
                  )
                : Container(
                    height: 40,
                    width: 100,
                    decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              additemcount > 1 ? additemcount-- : additemcount;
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
                                    bottomLeft: Radius.circular(10))),
                            child: Text(
                              '-',
                              style:
                                  TextStyle(fontSize: 25, color: Colors.black),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(additemcount.toString(),
                              style:
                                  TextStyle(fontSize: 18, color: Colors.black)),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              additemcount++;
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
                                    bottomRight: Radius.circular(10))),
                            child: Text(
                              '+',
                              style:
                                  TextStyle(fontSize: 20, color: Colors.black),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
          ],
        ),
        spacer(15.0, 0.0),
        showbuttonstatus(
          wooComapihandler,
          isselectedprint,
          isselectedebook,
          isselectedboth,
        ),
      ],
    );
  }

  Widget _incrementButton(int index) {
    return Container(
      width: 50,
      child: new RawMaterialButton(
        shape: new CircleBorder(),
        fillColor: Colors.grey.shade300,
        elevation: 0.0,
        child: Icon(
          Icons.add,
          color: Colors.black87,
          size: 20,
        ),
        onPressed: () {
          setState(() {
            index++;
            additemcount = index;
          });
        },
      ),
    );
  }

  Widget _decrementButton(int index) {
    return Container(
      width: 50,
      child: new RawMaterialButton(
        shape: new CircleBorder(),
        fillColor: Colors.grey.shade300,
        elevation: 0.0,
        child: Text(
          "-",
          style: TextStyle(color: Colors.black87, fontSize: 30),
        ),
        onPressed: () {
          setState(() {
            index--;
            additemcount > 1 ? additemcount = index : additemcount;
          });
        },
      ),
    );
  }

  Container contentstatus(String status) {
    return Container(
      alignment: Alignment.center,
      height: 25,
      width: 50,
      decoration: BoxDecoration(
          color: buttoncolor, borderRadius: BorderRadius.circular(2)),
      child: Text(
        status,
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _tabSection() {
    return DefaultTabController(
      length: 2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            child: TabBar(tabs: [
              Tab(text: "Home"),
              Tab(text: "Articles"),
            ]),
          ),
          Container(
            child: TabBarView(children: [
              Container(
                child: Text("Home Body"),
              ),
              Container(
                child: Text("Articles Body"),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Row putRatingsValue(String strValue) {
    try {
      double ratingsValue = middleWare.validString(strValue).trim().isNotEmpty
          ? double.parse(middleWare.validString(strValue))
          : "0.0";
      return Row(
        children: [
          Container(
            child: Rating_Bar.readOnly(
              initialRating: 4,
              isHalfAllowed: false,

              //halfFilledIcon: Icons.star_half,
              filledIcon: Icons.star,
              emptyIcon: Icons.star,
              emptyColor: Colors.grey.withOpacity(0.45),
              filledColor: Colors.amber,
              size: 18,
            ),
          ),
          SizedBox(
            width: 5,
          ),
          Text(
            '($strValue)',
            style: TextStyle(
              color: Color(0xff888C94),
            ),
          ),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Widget printType() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(0),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            topLeft: Radius.circular(0)),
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
                widget.arguments.bookdetailsList.price != ''
                    ? double.parse(widget.arguments.bookdetailsList.price) <
                            double.parse(
                                widget.arguments.bookdetailsList.regularPrice)
                        ? Text(
                            "${middleWare.strRupeeCurrency} ${widget.arguments.bookdetailsList.regularPrice}",
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 11.00,
                              color: Colors.grey,
                              fontWeight: FontWeight.normal,
                              decoration: TextDecoration.lineThrough,
                            ),
                          )
                        : Text("")
                    : Text(""),
                middleWare.putSizedBoxWidth(10.00),
                Text(
                  "${middleWare.strRupeeCurrency} ${widget.arguments.bookdetailsList.price}",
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
                        fontSize: 12,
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
    );
  }

  Widget ebookType() {
    ebookonly = true;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(0),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            topLeft: Radius.circular(0)),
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
                Text("eBook",
                    style: TextStyle(
                        color: Color(0xff545454),
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
                middleWare.putSizedBoxWidth(8),
                Text(
                  ebook_sale_price == ''
                      ? ""
                      : "${middleWare.strRupeeCurrency} $ebook_regular_price",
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
                  ebook_sale_price == ''
                      ? "${middleWare.strRupeeCurrency} $ebook_regular_price"
                      : "${middleWare.strRupeeCurrency} $ebook_sale_price",
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: middleWare.customTextStyle(
                      14.00, Colors.black, 'Roboto', true),
                ),
              ],
            ),
            middleWare.putSizedBoxHeight(10),
            Text(
              buttonstatus
                  ? "eBooks: This book has been already added to your account. Please check under 'My eBooks'."
                  : "eBooks : No physical copy will be delivered. The eBooks offered through this platform are designed to be read only through web browsers or eBook reader apps.",
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: Colors.black.withOpacity(0.7),
              ),
            ),
            lifetime_validity.contains("0")
                ?  ebookGST > 0 && buttonstatus == false?
            Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ebookGST > 0 && buttonstatus == false
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'GST will be applicable.',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            )
                          : SizedBox(),
                      //  Text('value${ebook_validity_period}'),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Row(
                          children: [
                            Text(
                              'eBook Validity:$ebookvalidity_period $ebookvalidity_period_type',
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
                                message: 'The eBook will be accessible only for $ebookvalidity_period $ebookvalidity_period_type ($ebook_validity_days Days) from the date of purchase.',
                                padding: const EdgeInsets.all(15),
                                margin: const EdgeInsets.only(
                                    top: 20, left: 100, right: 20),
                                preferBelow: true,
                                verticalOffset: 30,
                                showDuration: Duration(seconds: 2),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                        width: 0.5,
                                        color: Colors.black.withOpacity(0.7))),
                                //   height: 100,
                                //triggerMode: TooltipTriggerMode.tap,
                                textStyle: const TextStyle(
                                  fontSize: 15,
                                  //  fontStyle: FontStyle.italic,
                                  color: Colors.black87,
                                ),
                                child: Icon(
                                  Icons.info_outline,
                                  size: 20,
                                  color: Colors.black.withOpacity(0.7),
                                )),
                            // InkWell(
                            //     onTap: (){
                            //
                            //     },
                            //     child: Icon(Icons.info_outline,size: 15,))
                          ],
                        ),
                      )
                    ],
                  ):
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
            Text(
              'eBook Validity:$ebookvalidity_period $ebookvalidity_period_type',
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
                message: 'The eBook will be accessible only for $ebookvalidity_period $ebookvalidity_period_type ($ebook_validity_days Days) from the date of purchase.',
                padding: const EdgeInsets.all(15),
                margin: const EdgeInsets.only(
                    top: 20, left: 100, right: 20),
                preferBelow: true,
                verticalOffset: 30,
                showDuration: Duration(seconds: 2),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                        width: 0.5,
                        color: Colors.black.withOpacity(0.7))),
                //   height: 100,
                //triggerMode: TooltipTriggerMode.tap,
                textStyle: const TextStyle(
                  fontSize: 15,
                  //  fontStyle: FontStyle.italic,
                  color: Colors.black87,
                ),
                child: Icon(
                  Icons.info_outline,
                  size: 20,
                  color: Colors.black.withOpacity(0.7),
                )),
            // InkWell(
            //     onTap: (){
            //
            //     },
            //     child: Icon(Icons.info_outline,size: 15,))
                ],
              ),
            )
                : ebookGST > 0 && buttonstatus == false
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'GST will be applicable.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            fontWeight: FontWeight.bold,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                      )
                    : SizedBox(),
          ],
        ),
      ),
    );
  }

  Center petype() {
    return Center(
      child: Container(
        // height: 100,
        width: 300,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: Colors.grey.shade200,
            border: Border.all(width: 0.5, color: Colors.grey)),
        child: Row(
          children: [
            InkWell(
              onTap: () async {
                setState(() {
                  isselectedprint = true;
                  //isselectedboth = false;
                  isselectedebook = false;
                });
                showprintbottomsheet(
                  context,
                );
              },
              child: Container(
                height: 72,
                width: 147,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: Colors.white,
                    border: Border.all(
                      width: 1,
                      color: isselectedprint ? buttoncolor : Colors.transparent,
                    )),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Print Version"),
                    middleWare.putSizedBoxHeight(5.00),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.arguments.bookdetailsList.price != ''
                              ? double.parse(widget
                                          .arguments.bookdetailsList.price) <
                                      double.parse(widget.arguments
                                          .bookdetailsList.regularPrice)
                                  ? "${middleWare.strRupeeCurrency} ${widget.arguments.bookdetailsList.regularPrice}"
                                  : ""
                              : "",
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
                          widget.arguments.bookdetailsList.price != ''
                              ? "${middleWare.strRupeeCurrency} ${widget.arguments.bookdetailsList.price}"
                              : '',
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.left,
                          style: middleWare.customTextStyle(
                              14.00, Colors.black, 'Roboto', true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 4,
            ),
            InkWell(
              onTap: () {
                setState(() {
                  isselectedebook = true;
                  //isselectedboth = false;
                  isselectedprint = false;
                });
                showeBookbottomsheet(
                  context,
                );
              },
              child: Container(
                height: 72,
                width: 147,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      width: 1,
                      color: isselectedebook ? buttoncolor : Colors.transparent,
                    )),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("eBook"),
                    middleWare.putSizedBoxHeight(5.00),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          ebook_sale_price == ''
                              ? ""
                              : "${middleWare.strRupeeCurrency} $ebook_regular_price",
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
                          ebook_sale_price == ''
                              ? "${middleWare.strRupeeCurrency} $ebook_regular_price"
                              : "${middleWare.strRupeeCurrency} $ebook_sale_price",
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.left,
                          style: middleWare.customTextStyle(
                              14.00, Colors.black, 'Roboto', true),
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
    );
  }

  Center alltype() {
    return Center(
      child: Container(
        height: 150,
        width: 300,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: Colors.grey.shade200,
            border: Border.all(width: 0.5, color: Colors.grey)),
        child: Column(
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () async {
                    setState(() {
                      isselectedprint = true;
                      isselectedboth = false;
                      isselectedebook = false;
                    });
                    showprintbottomsheet(
                      context,
                    );
                  },
                  child: Container(
                    height: 72,
                    width: 147,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: Colors.white,
                        border: Border.all(
                          width: 1,
                          color: isselectedprint
                              ? buttoncolor
                              : Colors.transparent,
                        )),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Print Version"),
                        middleWare.putSizedBoxHeight(5.00),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              widget.arguments.bookdetailsList.price != ''
                                  ? double.parse(widget.arguments
                                              .bookdetailsList.price) <
                                          double.parse(widget.arguments
                                              .bookdetailsList.regularPrice)
                                      ? "${middleWare.strRupeeCurrency} ${widget.arguments.bookdetailsList.regularPrice}"
                                      : ""
                                  : "",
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
                              widget.arguments.bookdetailsList.price != ''
                                  ? "${middleWare.strRupeeCurrency} ${widget.arguments.bookdetailsList.price}"
                                  : '',
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.left,
                              style: middleWare.customTextStyle(
                                  14.00, Colors.black, 'Roboto', true),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 4,
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      isselectedebook = true;
                      isselectedboth = false;
                      isselectedprint = false;
                    });
                    showeBookbottomsheet(
                      context,
                    );
                  },
                  child: Container(
                    height: 72,
                    width: 147,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          width: 1,
                          color: isselectedebook
                              ? buttoncolor
                              : Colors.transparent,
                        )),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("eBook"),
                        middleWare.putSizedBoxHeight(5.00),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              ebook_sale_price == ''
                                  ? ""
                                  : "${middleWare.strRupeeCurrency} $ebook_regular_price",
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
                              ebook_sale_price == ''
                                  ? "${middleWare.strRupeeCurrency} $ebook_regular_price"
                                  : "${middleWare.strRupeeCurrency} $ebook_sale_price",
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.left,
                              style: middleWare.customTextStyle(
                                  14.00, Colors.black, 'Roboto', true),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
            SizedBox(
              height: 4,
            ),
            InkWell(
              onTap: () {
                setState(() {
                  isselectedboth = true;
                  isselectedebook = false;
                  isselectedprint = false;
                });
                showbothEbookPrintbottomsheet(
                  context,
                );
              },
              child: Container(
                height: 72,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      width: 1,
                      color: isselectedboth ? buttoncolor : Colors.transparent,
                    )),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Both (Print and eBook)"),
                    middleWare.putSizedBoxHeight(5.00),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          both_sale_price == ''
                              ? ""
                              : "${middleWare.strRupeeCurrency} $both_regular_price",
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
                          both_sale_price == ''
                              ? "${middleWare.strRupeeCurrency} $both_regular_price"
                              : "${middleWare.strRupeeCurrency} $both_sale_price",
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.left,
                          style: middleWare.customTextStyle(
                              14.00, Colors.black, 'Roboto', true),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showprintbottomsheet(BuildContext context) {
    showCustomBottomSheet(
        context: context,
        child: Column(
          children: [
            SizedBox(height: 10),
            Text(
              "Attention",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Divider(
              color: Colors.grey,
              height: 2,
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      // style: DefaultTextStyle.of(context).style,

                      children: [
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2, bottom: 2),
                            child: Icon(
                              Icons.circle,
                              size: 12,
                              color: buttoncolor,
                            ),
                          ),
                        ),
                        //WidgetSpan(child: SizedBox(width: 5.0)),

                        TextSpan(
                          text:
                              "Print Version: Estimated delivery date of the print version is approximately 3 to 5 "
                              "working days from the date of placing the order.",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Text(
                  //   "Estimated delivery date of the print version is approximately 3 to 5 "
                  //   "working days from the date of placing the order.",
                  //   style: TextStyle(
                  //     fontSize: 16,
                  //     height: 1.4,
                  //     fontWeight: FontWeight.w500,
                  //     color: Colors.black.withOpacity(0.7),
                  //   ),
                  // ),
                  SizedBox(height: 5),
                  Align(
                    alignment: Alignment.topLeft,
                    child: RichText(
                      text: TextSpan(children: [
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2, bottom: 2),
                            child: Icon(
                              Icons.circle,
                              size: 12,
                              color: buttoncolor,
                            ),
                          ),
                        ),
                        TextSpan(
                          text: "For any queries write to ",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                        TextSpan(
                          text: middleWare.strEmailSupport,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.orange.withOpacity(0.7),
                          ),
                        )
                      ]),
                    ),
                  ),
                  SizedBox(height: 5),
                  printGST > 0
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: RichText(
                              text: TextSpan(children: [
                                WidgetSpan(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        right: 2, bottom: 2),
                                    child: Icon(
                                      Icons.circle,
                                      size: 12,
                                      color: buttoncolor,
                                    ),
                                  ),
                                ),
                                TextSpan(
                                  text: "GST will be applicable.",
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black.withOpacity(0.7),
                                  ),
                                ),
                              ]),
                            ),
                          ),

                          // Text(
                          //   'GST will be applicable.',
                          //   style: TextStyle(
                          //     fontSize: 16,
                          //     height: 1.4,
                          //     fontWeight: FontWeight.w500,
                          //     color: Colors.black,
                          //   ),
                          // ),
                        )
                      : SizedBox(),
                  SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                          onPressed: () async {
                            try {
                              setState(() {
                                isselectedprint = true;
                                noteSelectPurchesType = false;
                                buttonstatus = false;
                              });
                              Navigator.pop(context);
                              // if(wooComapihandler.state == ViewState.IDLE) {
                              //   await wooComapihandler.customaddToMyCart(
                              //       itemId: id.toString(),
                              //       quantity: additemcount.toString(),
                              //       uploadtype: 'print');
                              // }
                              // if(wooComapihandler.state == ViewState.IDLE){
                              //   Navigator.pushReplacement(context, MaterialPageRoute(builder:(context)=>MyCartView(isBackArrow: true) ));
                              // }
                            } catch (e) {
                              return e;
                            }
                          },
                          style: ButtonStyle(
                            backgroundColor:
                                MaterialStateProperty.all(Colors.orange),
                          ),
                          child: Text(
                            "Ok",
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              //color: Colors.orange.withOpacity(0.7),
                            ),
                          )),
                      SizedBox(width: 20),
                      ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isselectedprint = false;
                            });
                            Navigator.pop(context);
                          },
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              //color: Colors.orange.withOpacity(0.7),
                            ),
                          )),
                    ],
                  )
                ],
              ),
            ),
          ],
        ));
  }

  void showeBookbottomsheet(
    BuildContext context,
  ) {
    showCustomBottomSheet(
        context: context,
        child: Column(
          children: [
            SizedBox(height: 10),
            Text(
              "Attention",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Divider(
              color: Colors.grey,
              height: 2,
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      // style: DefaultTextStyle.of(context).style,

                      children: [
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2, bottom: 2),
                            child: Icon(
                              Icons.circle,
                              size: 12,
                              color: buttoncolor,
                            ),
                          ),
                        ),
                        //WidgetSpan(child: SizedBox(width: 5.0)),

                        TextSpan(
                          text: buttonstatus
                              ? "eBooks: This book has been already added to your account. Please check under 'My eBooks'."
                              : "No physical copy will be delivered. The eBooks offered through this platform are designed to be read only through web browsers or eBook reader apps.",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Text(
                  //   buttonstatus
                  //       ? "eBooks: This book has been already added to your account. Please check under 'My eBooks'."
                  //       : "No physical copy will be delivered. The eBooks offered through this platform are designed to be read only through web browsers or eBook reader apps.",
                  //   style: TextStyle(
                  //     fontSize: 16,
                  //     height: 1.4,
                  //     fontWeight: FontWeight.w500,
                  //     color: Colors.black.withOpacity(0.7),
                  //   ),
                  // ),
                  SizedBox(height: 5),

                  Align(
                    alignment: Alignment.topLeft,
                    child: RichText(
                      text: TextSpan(children: [
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2, bottom: 2),
                            child: Icon(
                              Icons.circle,
                              size: 12,
                              color: buttoncolor,
                            ),
                          ),
                        ),
                        TextSpan(
                          text: "For any queries write to",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                        TextSpan(
                          text: middleWare.strEmailSupport,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.orange.withOpacity(0.7),
                          ),
                        )
                      ]),
                    ),
                  ),
                  SizedBox(height: 5),
                  ebookGST > 0 && buttonstatus == false
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: RichText(
                              text: TextSpan(children: [
                                WidgetSpan(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        right: 2, bottom: 2),
                                    child: Icon(
                                      Icons.circle,
                                      size: 12,
                                      color: buttoncolor,
                                    ),
                                  ),
                                ),
                                TextSpan(
                                  text: "GST will be applicable.",
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black.withOpacity(0.7),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        )
                      : SizedBox(),
                  SizedBox(height: 5),
                  lifetime_validity.contains("0")
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Row(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: 2, bottom: 2),
                                child: Icon(
                                  Icons.circle,
                                  size: 12,
                                  color: buttoncolor,
                                ),
                              ),
                              Text(
                                'eBook Validity:$ebookvalidity_period $ebookvalidity_period_type',
                                //${ebook_validity_period}',
                                //${ebook_validity_period_type}${ebook_validity_days}',
                                //'${ebook_validity_days}',
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.4,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Tooltip(
                                  message: 'The eBook will be accessible only for $ebookvalidity_period $ebookvalidity_period_type ($ebook_validity_days Days) from the date of purchase.',
                                  padding: const EdgeInsets.all(15),
                                  margin: const EdgeInsets.only(
                                      top: 20, left: 100, right: 20),
                                  preferBelow: true,
                                  verticalOffset: 30,
                                  showDuration: Duration(seconds: 2),
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                          width: 0.5,
                                          color:
                                              Colors.black.withOpacity(0.7))),
                                  //   height: 100,
                                 // triggerMode: TooltipTriggerMode.tap,
                                  textStyle: const TextStyle(
                                      fontSize: 15,
                                      // fontStyle: FontStyle.italic,
                                      color: Colors.black87),
                                  child: Icon(
                                    Icons.info_outline,
                                    size: 20,
                                    color: Colors.black.withOpacity(0.7),
                                  )),
                              // InkWell(
                              //     onTap: (){
                              //
                              //     },
                              //     child: Icon(Icons.info_outline,size: 15,))
                            ],
                          ),
                        )
                      : SizedBox(),

                  SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                          onPressed: () async {
                            try {
                              setState(() {
                                isselectedebook = true;
                                noteSelectPurchesType = false;
                                if (purchasedBookList.contains(widget
                                    .arguments.bookdetailsList.id
                                    .toString())) {
                                  buttonstatus = true;
                                } else {
                                  buttonstatus = false;
                                }
                                showLog(
                                    "buttonstatus1 $buttonstatus bookid ${widget.arguments.bookdetailsList.id} :purbook $purchasedBookList");
                              });

                              Navigator.pop(context);
                              // if(wooComapihandler.state == ViewState.IDLE) {
                              //   await wooComapihandler.customaddToMyCart(
                              //       itemId: id.toString(),
                              //       quantity: additemcount.toString(),
                              //       uploadtype: 'ebook');
                              // }
                              // if(wooComapihandler.state == ViewState.IDLE){
                              //   Navigator.pushReplacement(context, MaterialPageRoute(builder:(context)=>MyCartView(isBackArrow: true) ));
                              // }
                            } catch (e) {
                              return e;
                            }
                          },
                          style: ButtonStyle(
                            backgroundColor:
                                MaterialStateProperty.all(Colors.orange),
                          ),
                          child: Text(
                            "Ok",
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              //color: Colors.orange.withOpacity(0.7),
                            ),
                          )),
                      SizedBox(width: 20),
                      ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isselectedebook = false;
                            });
                            Navigator.pop(context);
                          },
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              //color: Colors.orange.withOpacity(0.7),
                            ),
                          )),
                    ],
                  )
                ],
              ),
            ),
          ],
        ));
  }

  void showbothEbookPrintbottomsheet(
    BuildContext context,
  ) {
    showCustomBottomSheet(
        context: context,
        child: Column(
          children: [
            SizedBox(height: 10),
            Text(
              "Attention",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
            SizedBox(height: 10),
            Divider(
              color: Colors.grey,
              height: 2,
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                children: [
                  RichText(
                    text: TextSpan(
                      // style: DefaultTextStyle.of(context).style,

                      children: [
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2, bottom: 2),
                            child: Icon(
                              Icons.circle,
                              size: 12,
                              color: buttoncolor,
                            ),
                          ),
                        ),
                        //WidgetSpan(child: SizedBox(width: 5.0)),

                        TextSpan(
                          text: buttonstatus
                              ? "eBooks: This book has been already added to your account. Please check under 'My eBooks'. If you want to buy print book alone, choose 'Print Version'.\n"
                              : "eBook: No physical copy will be delivered. The ebooks offered through this platform are designed to be read only through web browsers or ebook reader apps.\n",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                        buttonstatus?WidgetSpan(child: SizedBox()):
                        WidgetSpan(
                          child: SizedBox(
                            height: 30,
                          ),
                        ),
                        buttonstatus?WidgetSpan(child: SizedBox()):
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2, bottom: 2),
                            child: Icon(
                              Icons.circle,
                              size: 12,
                              color: buttoncolor,
                            ),
                          ),
                        ),
                        TextSpan(
                          text: buttonstatus
                              ? ""
                              : "Print Version: Estimated delivery date of the print version is approximately 3 to 5 working days from the date of placing the order.",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Text(
                  //   buttonstatus
                  //       ? "eBooks: This book has been already added to your account. Please check under 'My eBooks'. If you want to buy print book alone, choose 'Print Version'."
                  //       : "eBook: No physical copy will be delivered. The ebooks offered through this platform are designed to be read only through web browsers or ebook reader apps.",
                  //   style: TextStyle(
                  //     fontSize: 16,
                  //     height: 1.4,
                  //     fontWeight: FontWeight.w500,
                  //     color: Colors.black.withOpacity(0.7),
                  //   ),
                  // ),
                  // SizedBox(height: 10),
                  // Text(
                  //   buttonstatus
                  //       ? ""
                  //       : "Print Version: Estimated delivery date of the print version is approximately 3 to 5 working days from the date of placing the order.",
                  //   style: TextStyle(
                  //     fontSize: 16,
                  //     height: 1.4,
                  //     fontWeight: FontWeight.w500,
                  //     color: Colors.black.withOpacity(0.7),
                  //   ),
                  // ),
                  SizedBox(height: 5),
                  Align(
                    alignment: Alignment.topLeft,
                    child: RichText(
                      text: TextSpan(children: [
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 2, bottom: 2),
                            child: Icon(
                              Icons.circle,
                              size: 12,
                              color: buttoncolor,
                            ),
                          ),
                        ),
                        TextSpan(
                          text: "For any queries write to ",
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.black.withOpacity(0.7),
                          ),
                        ),
                        TextSpan(
                          text: middleWare.strEmailSupport,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.orange.withOpacity(0.7),
                          ),
                        )
                      ]),
                    ),
                  ),
                  SizedBox(height: 5),
                  bothGST > 0 && buttonstatus == false
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: RichText(
                              text: TextSpan(children: [
                                WidgetSpan(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        right: 2, bottom: 2),
                                    child: Icon(
                                      Icons.circle,
                                      size: 12,
                                      color: buttoncolor,
                                    ),
                                  ),
                                ),
                                TextSpan(
                                  text: "GST will be applicable.",
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black.withOpacity(0.7),
                                  ),
                                ),
                              ]),
                            ),
                          )

                          // Text(
                          //   'GST will be applicable.',
                          //   style: TextStyle(
                          //     fontSize: 16,
                          //     height: 1.4,
                          //     fontWeight: FontWeight.w500,
                          //     color: Colors.black,
                          //   ),
                          // ),
                          )
                      : SizedBox(),
                  SizedBox(
                    height: 5,
                  ),
                  lifetime_validity.contains("0")
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Row(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: 2, bottom: 2),
                                child: Icon(
                                  Icons.circle,
                                  size: 12,
                                  color: buttoncolor,
                                ),
                              ),
                              Text(
                                'eBook Validity:$ebookvalidity_period $ebookvalidity_period_type',
                                //${ebook_validity_period}',
                                //${ebook_validity_period_type}${ebook_validity_days}',
                                //'${ebook_validity_days}',
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.4,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Tooltip(

                              message: 'The eBook will be accessible only for $ebookvalidity_period $ebookvalidity_period_type ($ebook_validity_days Days) from the date of purchase.',
                                   padding: const EdgeInsets.all(15),
                                  margin: const EdgeInsets.only(
                                      top: 20, left: 100, right: 20),
                                  preferBelow: true,
                                  verticalOffset: 30,
                                  showDuration: Duration(seconds: 2),
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                          width: 0.5,
                                          color:
                                              Colors.black.withOpacity(0.7))),

                                  //   height: 100,
                                  //triggerMode: TooltipTriggerMode.tap,
                                  textStyle: const TextStyle(
                                      fontSize: 15,
                                      //  fontStyle: FontStyle.italic,
                                      color: Colors.black87),
                                  child: Icon(
                                    Icons.info_outline,
                                    size: 20,
                                    color: Colors.black.withOpacity(0.7),
                                  )),
                              // InkWell(
                              //     onTap: (){
                              //
                              //     },
                              //     child: Icon(Icons.info_outline,size: 15,))
                            ],
                          ),
                        )
                      : SizedBox(),
                  SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                          onPressed: () async {
                            try {
                              setState(() {
                                isselectedboth = true;
                                noteSelectPurchesType = false;
                                if (purchasedBookList.contains(widget
                                    .arguments.bookdetailsList.id
                                    .toString())) {
                                  buttonstatus = true;
                                } else {
                                  buttonstatus = false;
                                }
                              });
                              Navigator.pop(context);
                              // if(wooComapihandler.state == ViewState.IDLE) {
                              //   await wooComapihandler.customaddToMyCart(
                              //       itemId: id.toString(),
                              //       quantity: additemcount.toString(),
                              //       uploadtype: 'both');
                              // }
                              // if(wooComapihandler.state == ViewState.IDLE){
                              //   Navigator.pushReplacement(context, MaterialPageRoute(builder:(context)=>MyCartView(isBackArrow: true) ));
                              // }
                            } catch (e) {
                              return e;
                            }
                          },
                          style: ButtonStyle(
                            backgroundColor:
                                MaterialStateProperty.all(Colors.orange),
                          ),
                          child: Text(
                            "Ok",
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              //color: Colors.orange.withOpacity(0.7),
                            ),
                          )),
                      SizedBox(width: 20),
                      ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isselectedboth = false;
                            });

                            Navigator.pop(context);
                          },
                          child: Text(
                            "Cancel",
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              //color: Colors.orange.withOpacity(0.7),
                            ),
                          ))
                    ],
                  )
                ],
              ),
            ),
          ],
        ));
  }

  stackstatus(String status) {
    return Text(
      status,
      style: TextStyle(
          color: Color(
            0xff549255,
          ),
          fontSize: 17,
          fontWeight: FontWeight.bold),
    );
  }

  showsocialmedialist() {
    return Row(
      children: [
        Text(
          'Share now ',
          style: TextStyle(color: Colors.black, fontSize: 17),
        ),
        spacer(0.0, 5.0),
        Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                  image: ExactAssetImage(
                    'assets/images/facebookicon.png',
                  ),
                  fit: BoxFit.cover)),
        ),
        spacer(0.0, 5.0),
        Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                  image: ExactAssetImage(
                    'assets/images/twittericon.png',
                  ),
                  fit: BoxFit.cover)),
        ),
        spacer(0.0, 5.0),
        Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
            color: Color(0xff282F3E),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.mail,
            color: Colors.white,
            size: 20,
          ),
        ),
        spacer(0.0, 5.0),
        Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
              // color: Colors.red,
              shape: BoxShape.circle,
              image: DecorationImage(
                  image: ExactAssetImage(
                    'assets/images/pinteresticon.png',
                  ),
                  fit: BoxFit.cover)),
        )
      ],
    );
  }

  showbuttonstatus(
    wooComApiHandler wooComapihandler,
    bool printtype,
    bool ebook,
    bool both,
  ) {
    return Column(
      children: [
        Container(
          height: 50,
          child: CustomButtonWithProgress(
            textStyle: TextStyle(
                fontWeight: FontWeight.w400, color: Colors.white, fontSize: 16),
            buttonColor: buttoncolor1,
            text: buttonstatus ? 'Go to My eBooks' : 'Add To Cart',
            isShowProgress: isLoading,
            // wooComapihandler.state== ViewState.BUSY,
            onPressed: () async {
              showLog("buttonstatus $buttonstatus");
              try {
                buttonstatus
                    ? Navigator.pushNamed(context, RoutePaths.MyBookViewPage)
                    : addtocartButtonclk(
                        wooComapihandler, printtype, ebook, both);
              } catch (e) {
                return e;
              }
            },
          ),
        ),
        spacer(10.0, 0.0),
        buttonstatus
            ? SizedBox()
            : Container(
                height: 50,
                child: CustomButtonWithProgress(
                  textStyle: TextStyle(
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                      fontSize: 16),
                  buttonColor: buttoncolor,
                  text: 'Buy Now',
                  isShowProgress: buyIsLoading,
                  // wooComapihandler.state== ViewState.BUSY,
                  onPressed: () async {
                    try {
                      if (upload_type != "" && ebook_regular_price != '') {
                        if (isselectedprint ||
                            isselectedebook ||
                            isselectedboth ||
                            ebookonly) {
                          setState(() {
                            buyIsLoading = true;
                          });
                          if (wooComapihandler.state == ViewState.IDLE) {
                            //  var result=true;
                            printtype == true
                                ? await wooComapihandler.customaddToMyCart(
                                    itemId: widget.arguments.bookdetailsList.id
                                        .toString(),
                                    quantity: additemcount.toString(),
                                    uploadtype: 'print')
                                : ebook == true || ebookonly
                                    ? await wooComapihandler.customaddToMyCart(
                                        itemId: widget
                                            .arguments.bookdetailsList.id
                                            .toString(),
                                        quantity: additemcount.toString(),
                                        uploadtype: 'ebook')
                                    : both == true
                                        ? await wooComapihandler
                                            .customaddToMyCart(
                                                itemId: widget.arguments
                                                    .bookdetailsList.id
                                                    .toString(),
                                                quantity:
                                                    additemcount.toString(),
                                                uploadtype: 'both')
                                        : '';
                            setState(() {
                              buyIsLoading = false;
                            });
                            Navigator.pushReplacementNamed(
                                context, RoutePaths.PaymentCheckout);
                            // var result = await wooComapihandler.addToMyCart(
                            // widget.arguments.bookdetailsList.id.toString(),additemcount.toString()),

                            //  if (wooComapihandler.state == ViewState.IDLE) {
                            //  setState(() {
                            // buyIsLoading=false;
                            //  });
                            //  Navigator.pushNamed(
                            //      context, RoutePaths.PaymentCheckout);
                            //  }

                          }
                        } else {
                          ebook_regular_price != ''
                              ? setState(() {
                                  noteSelectPurchesType = true;
                                })
                              : null;
                          //   var snackBar = SnackBar(content: Text('Please select any one options'));
                          //ScaffoldMessenger.of(context).showSnackBar(snackBar);
                          //showSnackBar(context, content: Text('please select any one option'));
                        }
                      } else {
                        setState(() {
                          buyIsLoading = true;
                        });
                        if (wooComapihandler.state == ViewState.IDLE) {
                          await wooComapihandler.customaddToMyCart(
                              itemId: widget.arguments.bookdetailsList.id
                                  .toString(),
                              quantity: additemcount.toString(),
                              uploadtype: 'print');
                          setState(() {
                            buyIsLoading = false;
                          });
                          Navigator.pushReplacementNamed(
                              context, RoutePaths.PaymentCheckout);
                        }
                      }
                    } catch (e) {
                      return e;
                    }
                  },
                ),
              ),
      ],
    );
  }

  addtocartButtonclk(wooComApiHandler wooComapihandler, bool printtype,
      bool ebook, bool both) async {
    if (upload_type != "" && ebook_regular_price != '') {
      showLog(
          "printtype $printtype ebook $ebook both $both ebookonly $ebookonly");
      if (isselectedprint || isselectedebook || isselectedboth || ebookonly) {
        setState(() {
          isLoading = true;
        });
        if (wooComapihandler.state == ViewState.IDLE) {
          //  var result=true;
          printtype == true
              ? await wooComapihandler.customaddToMyCart(
                  itemId: widget.arguments.bookdetailsList.id.toString(),
                  quantity: additemcount.toString(),
                  uploadtype: 'print')
              : ebook == true || ebookonly
                  ? await wooComapihandler.customaddToMyCart(
                      itemId: widget.arguments.bookdetailsList.id.toString(),
                      quantity: additemcount.toString(),
                      uploadtype: 'ebook')
                  : both == true
                      ? await wooComapihandler.customaddToMyCart(
                          itemId:
                              widget.arguments.bookdetailsList.id.toString(),
                          quantity: additemcount.toString(),
                          uploadtype: 'both')
                      : '';
          // var result = await wooComapihandler.addToMyCart(
          // widget.arguments.bookdetailsList.id.toString(),additemcount.toString()),

          if (wooComapihandler.state == ViewState.IDLE) {
            setState(() {
              isLoading = false;
            });
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => MyCartView(isBackArrow: true)));
          }
        }
      } else {
        ebook_regular_price != ''
            ? setState(() {
                noteSelectPurchesType = true;
              })
            : null;
        //   var snackBar = SnackBar(content: Text('Please select any one options'));
        //ScaffoldMessenger.of(context).showSnackBar(snackBar);
        //showSnackBar(context, content: Text('please select any one option'));
      }
    } else {
      setState(() {
        isLoading = true;
      });
      if (wooComapihandler.state == ViewState.IDLE) {
        await wooComapihandler.customaddToMyCart(
            itemId: widget.arguments.bookdetailsList.id.toString(),
            quantity: additemcount.toString(),
            uploadtype: 'print');
        setState(() {
          isLoading = false;
        });
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => MyCartView(isBackArrow: true)));
      }
    }
  }

  Widget spacer(var h1, var w1) {
    return SizedBox(
      height: h1,
      width: w1,
    );
  }

  String mHtml(String data) {
    var unescape = new HtmlUnescape();
    var text = unescape.convert(data);
    showLog("Html String :: $text");
    return text;
  }

  Column getRelatedBooks(wooComApiHandler wooComapihandler) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
              bottom: middleWare.minimumPadding,
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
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
                  Divider(color: Colors.black, height: 1),
                ],
              ),
            ),
          ),
          Container(
              width: _width,
              height: 320.0,
              padding: EdgeInsets.fromLTRB(0.0, middleWare.minimumPadding, 0.0,
                  middleWare.minimumPadding),
              child: ListView.builder(
                  //shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: wooComapihandler.relatedBooks.length,
                  physics: BouncingScrollPhysics(),
                  itemBuilder: (BuildContext context, int index) =>
                      _relatedBooksView(wooComapihandler.relatedBooks[index],
                          index, wooComapihandler))),
          middleWare.putSizedBoxHeight(30.00),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  _relatedBooksView(
      WooProduct relatedBooks, int index, wooComApiHandler wooComapihandler) {
    return Stack(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              wooComapihandler.getBookDetail(
                  wooComapihandler.relatedBooks[index], context);
            },
            child: Card(
              elevation: 5,
              child: Container(
                decoration: BoxDecoration(

                    // border: Border.all(color: Colors.grey.withOpacity(0.5)
                    ),
                width: MediaQuery.of(context).size.width * 0.44,
                child: Padding(
                  padding: EdgeInsets.all(middleWare.minimumPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Hero(
                          tag: relatedBooks.id,
                          child: relatedBooks.images.isNotEmpty
                              ? Container(
                                  height: 150,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                      image: DecorationImage(
                                          image: NetworkImage(
                                              middleWare.validString(
                                                  relatedBooks.images[0].src)),
                                          fit: BoxFit.fill)),
                                )
                              : Container(
                                  height: 150,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                          color: Colors.grey.withOpacity(0.4))),
                                  child: Image.asset(
                                    'assets/images/pragati_empty_book.png',
                                    fit: BoxFit.fill,
                                  ),
                                )),
                      SizedBox(
                        height: 5,
                      ),

                      // Text(authors_name.toString()),
                      getItemTitle(middleWare.validString(relatedBooks.name)),
                      getItemCollegeName(middleWare.validString(wooComapihandler
                          .relattedAuthors_name[index].values.last)),
                      wooComapihandler.relattedupload_type.isEmpty
                          ? getUploadType("Paperback")
                          : getUploadType("eBook"),
                      // getItemCollegeName(middleWare.validString(
                      //     wooComapihandler.relattedupload_type.toString())),
                      // putRatingsValue("4.0"),
                      Padding(
                          padding: const EdgeInsets.only(
                              top: 5.0, left: 4.0, right: 4.0),
                          child: InkWell(
                            onTap: () async {
                              Navigator.pushNamed(context, RoutePaths.AddToCart,
                                  arguments: addCartArguments(
                                      productList: wooComapihandler
                                          .relatedBooks[index]));
                            },
                            child: Container(
                              height: 35,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3.0),
                                  color: buttoncolor),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Center(
                                    child: Text(
                                  "Add to cart",
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                )),
                              ),
                            ),
                          )),
                      SizedBox(
                        height: 5,
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        wooComapihandler.relatedBooks[index].price != '' && wooComapihandler.relatedBooks[index].regularPrice !=''
            ? double.parse(wooComapihandler.relatedBooks[index].price) <
                    double.parse(
                        wooComapihandler.relatedBooks[index].regularPrice)
                ? Positioned(
                    top: 137,
                    left: 9,
                    child: getdiscountvalue(
                        100 *
                            (double.parse(wooComapihandler
                                    .relatedBooks[index].regularPrice) -
                                double.parse(wooComapihandler
                                    .relatedBooks[index].price)) /
                            double.parse(wooComapihandler
                                .relatedBooks[index].regularPrice),
                        wooComapihandler.relatedBooks[index].onSale == true
                            ? 'New'
                            : ''),
                  )
                : SizedBox()
            : SizedBox()
      ],
    );
  }

  Container getdiscountvalue(double discvalue, String status) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: buttoncolor,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: Text(
          '$status (${discvalue.round()}%)',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Container getItemTitle(String strTitle) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 2.0,
        ),
        child: Text(
          "$strTitle",
          maxLines: 1,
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
        height: 25,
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

  Container getUploadType(String strCollegeName) {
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
      scrollController.hasClients &&
              scrollController.offset > (220 - kToolbarHeight)
          ? setState(
              () {
                isAppBarExpanded = true;
                showLog("UUU$isAppBarExpanded");
              },
            )
          : setState(
              () {
                isAppBarExpanded = false;
                showLog("UUU$isAppBarExpanded");
              },
            );
      var pixels = scrollController.position.pixels;
      if (pixels > topContentsHeight) {
        visibleBottomPriceView.value = true;
      } else {
        visibleBottomPriceView.value = false;
      }
    });
  }

  showShimmerLoader() {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10),
      child: Shimmer.fromColors(
        child: Column(
          children: [
            Column(
              children: [
                Row(
                    //crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      Expanded(
                        flex: 48,
                        child: Container(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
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
                                height: 8,
                              ),
                              Container(
                                // width: 150.0,
                                height: 15,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(
                                height: 5,
                              ),
                              Container(
                                // width: 150.0,
                                height: 10,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(
                                height: 8,
                              ),
                              Container(
                                alignment: Alignment.topLeft,
                                width: 100.0,
                                height: 15,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(
                                height: 8,
                              ),
                              Container(
                                // width: 150.0,
                                height: 45,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(flex: 4, child: SizedBox()),
                      Expanded(
                        flex: 48,
                        child: Container(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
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
                                height: 8,
                              ),
                              Container(
                                // width: 150.0,
                                height: 15,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(
                                height: 5,
                              ),
                              Container(
                                // width: 150.0,
                                height: 10,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(
                                height: 8,
                              ),
                              Container(
                                alignment: Alignment.topLeft,
                                width: 100.0,
                                height: 15,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(
                                height: 8,
                              ),
                              Container(
                                // width: 150.0,
                                height: 45,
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
              ],
            ),
          ],
        ),
        enabled: true,
        baseColor: Colors.grey[300],
        highlightColor: Colors.grey[100],
      ),
    );
  }
}

class SizedWidget extends StatefulWidget {
  final Key key;
  final Widget child;
  final Function(Size size) onViewRendered;

  SizedWidget({this.key, this.child, this.onViewRendered}) : super(key: key);

  @override
  SizedWidgetState createState() => SizedWidgetState();
}

class SizedWidgetState extends State<SizedWidget> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      showLog(
          "BookDetailView :: SizedWidget() :: titleHeight => ${context.size.height}");
      widget.onViewRendered(context.size);
    });
  }

  @override
  Widget build(BuildContext context) {

    return Container(
        width: CustomAppTheme.fullWidth(context), child: widget.child);
  }
}

class BookDetailViewArguments {
  WooProduct bookdetailsList;
  BookDetailViewArguments({
    this.bookdetailsList,
  });
}

removetag(var tags) {
  final document = parse(tags);
  final String parsedString = parse(document.body.text).documentElement.text;

  return Opacity(
      opacity: 0.8,
      child: Text(
        parsedString,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
      ));
}
