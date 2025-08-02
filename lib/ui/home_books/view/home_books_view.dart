import 'dart:async';
import 'dart:core';
import 'dart:io';
import 'dart:math';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/Category/Category_view/Category_view.dart';
import 'package:ulektz/ui/home_books/view/search_books_page.dart';
import 'package:ulektz/ui/home_books/view/seeMore_Book_view.dart';
import 'package:ulektz/ui/home_books/view_model/home_books_view_model.dart';
import 'package:ulektz/widgets/app_drawer.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/rating_Bar.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import '../../AddTo_Cart/View/AddToCart_ButtonView.dart';
import '../../base_widget.dart';
import '../../my_cart/view_model/my_cart_view_model.dart';

class HomeBooksView extends StatefulWidget {
  final CategoryArguments arguments;
  HomeBooksView({this.arguments});

  @override
  State<StatefulWidget> createState() {
    return HomeBooksViewState();
  }
}

class HomeBooksViewState extends State<HomeBooksView>
    with SingleTickerProviderStateMixin {
  MiddleWare middleWare = MiddleWare();
  bool isProfileVisibleToRecruiters = false;
  double _width = 0.0;
  DataConnectionStatus dataConnectionStatus;
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();
  ScrollController _scrollController;
  bool isAppBarExpanded = false;
  ValueNotifier<bool> visibleCategoriesView = ValueNotifier(false);
  wooComApiHandler wooComApihandler = wooComApiHandler();
  Completer<HomeBooksViewModel> homeBooksViewModelCompleter = Completer();
  AnimationController _rotationAnimationController;
  Animation _rotationAnimation;
  ValueNotifier<double> topBannerImagePaddingNotifier = ValueNotifier(0.0);
  ValueNotifier<bool> showAppNotificationNotifier = ValueNotifier(false);
  ValueNotifier<bool> visibleBottomPriceView = ValueNotifier(false);
  String appPlayStoreVersion;
  String myAppVersion;
  double sliverAppBarCategoryDelegateMinHeight = 0.0;
  double sliverAppBarCategoryDelegateMaxHeight = 0.0;
  bool categoryLoder = true;
  int value;
  int value1;
  bool selected;
  int currentPage = 1;
  int categoryCurrentPage = 1;
  List categoriesTitle = ['New Releases', 'Featured'];
  List printTypeList = ['Print', 'eBooks', 'Both'];
  List<Map<String, String>> authorsName = [], uploadType = [];
  UlektzApis ulektzApis;
  MyCartViewModel myCartViewModel = new MyCartViewModel();
  List gategoriesTitle = [
    {
      "title": 'New Releases',
      "img_path": 'assets/images/new-releases.png',
      "color_code": 0xffe6ffff
    },
    {
      "title": 'Featured',
      "img_path": 'assets/images/featured.png',
      "color_code": 0xfff3e6ff
    },
  ];
  TextEditingController _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    _rotationAnimationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    try {
      for (int i = 0; i < wooComApihandler.products.length; i++) {
        for (final mapEntry in wooComApihandler.products[i].metaData) {
          final key = mapEntry.key;
          if (key.startsWith("authors_name")) {
            setState(() {});
            authorsName.add({
              "index": i.toString(),
              "key": mapEntry.value,
            });
            //upload_type.add("");
          } else if (key.startsWith("upload_type")) {
            uploadType.add({
              "index": i.toString(),
              "key": mapEntry.value,
            });
          }
        }
      }
      //     print('Key1: ${authors_name}');
      _scrollListener();
      _rotationAnimationController =
          AnimationController(duration: Duration(seconds: 30), vsync: this);
      _rotationAnimation = CurvedAnimation(
          parent: _rotationAnimationController, curve: Curves.linear);
      _rotationAnimationController.repeat();
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
      });

      super.initState();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // _showPopupMessage(context); // Trigger popup after the page loads
      });
      /*Future.delayed(Duration(seconds: 1), ()
      {
        showAppNotificationNotifier.value = true;
      });*/
    } catch (e) {
      print(e);
    }
  }

  _scrollListener() {
    try {
      _scrollController = new ScrollController();
      _scrollController.addListener(() async {
        var pixels = _scrollController.position.pixels;
        var offset = _scrollController.offset;
        if (_scrollController.offset < 0) {
          topBannerImagePaddingNotifier.value = (offset * -1);
        }
        _scrollController.hasClients &&
                _scrollController.position.pixels > (220 - kToolbarHeight)
            ? setState(
                () {
                  isAppBarExpanded = true;
                  visibleCategoriesView.value = true;

                  showLog("UUU$isAppBarExpanded");
                },
              )
            : setState(
                () {
                  isAppBarExpanded = false;
                  visibleCategoriesView.value = false;
                  showLog("UUU$isAppBarExpanded");
                },
              );
      });
    } catch (e) {
      print(e);
    }
  }

  _getRefresh() async {
    try {
      print("refresh page");
      //  wooComApihandler.getProducts();
      /*await homeBooksViewModel.getHomeBooksData(context, isShowProgress: false);
      var openBookFirstTime =
          await PreferenceHelper.getBool(PreferenceConst.openBookFirstTime);
      if (openBookFirstTime) {
        await homeBooksViewModel.getMyBookDetail(context, false);
      }*/
    } catch (e) {
      print(e);
    }
  }

  /*void checkVersion() async {
    try {
      final newVersion = NewVersion(
        androidId: MiddleWare.PACKAGE_NAME,
      );
      final status = await newVersion.getVersionStatus();
      myAppVersion = status.localVersion;
      appPlayStoreVersion = status.storeVersion;
      //newVersion.showUpdateDialog(context: context, versionStatus: status);
      result();
    } catch (e) {
      print(e);
    }
  }*/

  Future<void> result() async {
    try {
      int myAppVersionInt = int.parse(myAppVersion.replaceAll('.', ''));
      print("myAppVersionInt $myAppVersionInt");
      int appStoreVersionInt =
          int.parse(appPlayStoreVersion.replaceAll('.', ''));
      print("appStoreVersionInt $appStoreVersionInt");

      if (myAppVersionInt < appStoreVersionInt) {
        setState(() {
          _showVersionDialog(context);
        });
      }
    } catch (e) {
      print(e);
    }
  }

  _showVersionDialog(context) async {
    try {
      await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          String title = "New Update Available";
          String message =
              "There is a newer version of app available please update it now.";
          String btnLabel = "Update Now";
          //String btnLabelCancel = "Later";
          return WillPopScope(
            onWillPop: () async => false,
            child: Platform.isIOS
                ? new CupertinoAlertDialog(
                    title: Text(title),
                    content: Text(message),
                    actions: <Widget>[
                      FlatButton(
                        child: Text(btnLabel),
                        onPressed: () {
                          try {
                            middleWare.launchURL(MiddleWare.APP_STORE_URL);
                            //startTime();
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),
                      /*FlatButton(
                        child: Text(btnLabelCancel),
                        onPressed: () {
                          try {
                            Navigator.pop(context);
                            startTime();
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),*/
                    ],
                  )
                : new AlertDialog(
                    title: Text(title),
                    content: Text(message),
                    actions: <Widget>[
                      FlatButton(
                        child: Text(btnLabel),
                        onPressed: () {
                          try {
                            middleWare.launchURL(MiddleWare.PLAY_STORE_URL);
                            //startTime();
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),
                      /*FlatButton(
                        child: Text(btnLabelCancel),
                        onPressed: () {
                          try {
                            Navigator.pop(context);
                            startTime();
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),*/
                    ],
                  ),
          );
        },
      );
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    _width = MediaQuery.of(context).size.width;
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      key: scaffoldKey,
      drawer: AppDrawer(),
      body: Container(
        color: Theme.of(context).backgroundColor,
        child: Stack(
          children: [
            CustomScrollView(
              reverse: false,
              controller: _scrollController,
              slivers: <Widget>[
                sliverAppBar(),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarCategoryDelegate(
                      minHeight: sliverAppBarCategoryDelegateMinHeight,
                      maxHeight: sliverAppBarCategoryDelegateMaxHeight * 1.06,
                      child: getCategoryItems(wooComApihandler)),
                ),
                SliverList(
                  delegate: SliverChildListDelegate(
                    <Widget>[
                      BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
                        model: wooComApiHandler(),
                        // ulektzApis:
                        //     Provider.of<UlektzApis>(context, listen: false),
                        // apiHandler: Provider.of<ApiHandler>(context,
                        //     listen: false)),
                        onModelReady: (model) async {
                          await wooComApihandler.getProducts(
                              context, currentPage);
                          print("length ${wooComApihandler.products.length}");
                          sliverAppBarCategoryDelegateMinHeight = 110.0;
                          sliverAppBarCategoryDelegateMaxHeight = 110.0;
                          return true;
                        },
                        builder: (context, model, child) {
                          wooComApihandler = model;
                          return SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                getNewReleaseList(model),
                                getFeaturedList(model),
                                getPharmacyList(model),
                                getenginneringList(model),
                                getManagementList(model),
                              ],
                            ),
                          );
                        }, //
                      ),
                    ],
                  ),
                ),
              ],
            ),
            /*ValueListenableBuilder<bool>(
              valueListenable: showAppNotificationNotifier,
              builder: (context, value, child) {
                showLog(
                    "HomeBooksView :: showAppNotificationNotifier $value :: ${CustomAppTheme.fullHeight(context)}");
                return AnimatedPositioned(
                  top: value ? 0 : -CustomAppTheme.fullHeight(context) - 1000,
                  //top: value ? 0 : -100,
                  duration: Duration(milliseconds: 500),
                  curve: Curves.easeInCubic,
                  child: PopUpNotificationView(
                    onClosePressed: () {
                      showAppNotificationNotifier.value = false;
                    },
                  ),
                );
              },
            ),*/
          ],
        ),
      ),
    );
  }

  sliverAppBar() {
    return SliverAppBar(
      stretch: true,
      leading: isAppBarExpanded
          ? IconButton(
              icon: Material(
                shape: CircleBorder(),
                color: Theme.of(context).hoverColor,
                child: InkWell(
                  borderRadius: BorderRadius.circular(50),
                  onTap: () => Scaffold.of(context).openDrawer(),
                  splashColor: Colors.grey.withOpacity(0.5),
                  child: Padding(
                      padding: EdgeInsets.all(9.0),
                      child: Image.asset(
                        "assets/images/menu.png",
                        fit: BoxFit.fill,
                        height: 15,
                        width: 35,
                      )
                      /*SvgPicture.asset("assets/images/appbarMenu.svg",
                        height: 40, width: 40, fit: BoxFit.contain
                        // Icons.format_list_bulleted,
                        // size: 21,
                        ),*/
                      ),
                ),
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            )
          : InkWell(
              borderRadius: BorderRadius.circular(50),
              child: IconButton(
                icon: Padding(
                    padding: EdgeInsets.all(9.0),
                    child: Image.asset(
                      "assets/images/menu.png",
                      height: 15,
                      width: 35,
                      fit: BoxFit.fill,
                    )
                    /*SvgPicture.asset("assets/images/appbarMenu.svg",
                      height: 40, width: 40, fit: BoxFit.contain
                      // Icons.format_list_bulleted,
                      // size: 24,
                      // color: Colors.white,
                      ),*/
                    ),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
      titleSpacing: 2,
      title: isAppBarExpanded
          ? Image.asset(middleWare.strAppDrawerLogo,
              height: 50, width: 150, fit: BoxFit.fitWidth)
          : Image.asset(middleWare.strAppDrawerLogo,
              height: 50, width: 150, fit: BoxFit.fitWidth),
      centerTitle: false,
      actions: <Widget>[
        isAppBarExpanded
            ? Padding(
                padding: EdgeInsets.only(
                    right: 10.0, bottom: 8.0, top: 8.0, left: 10.0),
                child: Material(
                    shape: CircleBorder(),
                    color: Theme.of(context).hoverColor,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(50),
                      onTap: () async {
                        print("before");

                        print("after");
                        Navigator.pushNamed(context, RoutePaths.SearchBooksview,
                            arguments: SearchArguments(
                                query: _queryController.text,
                                list1: wooComApihandler.products1));
                      },
                      // onTap: () {
                      //   Navigator.pushNamed(
                      //       context, RoutePaths.SearchBooksview);
                      //   // Navigator.pushNamed(context, RoutePaths.HomeSearch,
                      //   //         arguments: HomeSearchArguments(
                      //   //             searchType: SearchType.Ebooks, query: ''))
                      //   //     .then((value) async {
                      //   //   _getRefresh();
                      //   // });
                      // },
                      splashColor: Colors.grey.withOpacity(0.5),
                      child: Padding(
                        padding: const EdgeInsets.all(9.0),
                        child: Icon(
                          Icons.search,
                          size: 21,
                        ),
                      ),
                    )),
              )
            : Container()

        ///expanded search icon
        // Padding(
        //         padding: EdgeInsets.only(
        //             right: 10.0, bottom: 8.0, top: 8.0, left: 10.0),
        //         child: InkWell(
        //           borderRadius: BorderRadius.circular(50),
        //           onTap: () {
        //             Navigator.pushNamed(context, RoutePaths.HomeSearch,
        //                     arguments: HomeSearchArguments(
        //                         searchType: SearchType.Ebooks, query: ''))
        //                 .then((value) async {
        //               _getRefresh();
        //             });
        //           },
        //           child: Padding(
        //             padding: const EdgeInsets.all(9.0),
        //             child: Icon(Icons.search, size: 24, color: Colors.white),
        //           ),
        //         ),
        //       ),

        // isAppBarExpanded
        //     ? Padding(
        //         padding: EdgeInsets.only(
        //             right: 10.0, top: 8.0, bottom: 8.0, left: 10.0),
        //         child: Material(
        //             shape: CircleBorder(),
        //             color: Theme.of(context).hoverColor,
        //             child: InkWell(
        //               borderRadius: BorderRadius.circular(50),
        //               onTap: () {
        //                 Navigator.pushNamed(context, RoutePaths.Notifications,
        //                     arguments: "uPoints Transaction Details");
        //               },
        //               splashColor: Colors.grey.withOpacity(0.5),
        //               child: Padding(
        //                 padding: const EdgeInsets.all(9.0),
        //                 child: Icon(
        //                   Icons.notifications,
        //                   size: 21,
        //                 ),
        //               ),
        //             )),
        //       )
        //     : Padding(
        //         padding: EdgeInsets.only(right: 10.0, top: 8.0, left: 10.0),
        //         child: InkWell(
        //           borderRadius: BorderRadius.circular(50),
        //           onTap: () {
        //             Navigator.pushNamed(context, RoutePaths.Notifications,
        //                 arguments: "uPoints Transaction Details");
        //           },
        //           child: Padding(
        //             padding: const EdgeInsets.all(9.0),
        //             child: Icon(
        //               Icons.notifications,
        //               size: 24,
        //               color: Colors.white,
        //             ),
        //           ),
        //         ),
        //       ),
      ],
      expandedHeight: 130.0,
      floating: false,
      pinned: true,
      snap: false,
      flexibleSpace: FlexibleSpaceBar(
        //collapseMode: CollapseMode.pin,
        centerTitle: false,
        stretchModes: [
          StretchMode.zoomBackground,
          //StretchMode.blurBackground
        ],
        //background: Image.asset(middleWare.strBannerImage, fit: BoxFit.cover),
        background: Container(
          height: 150,
          color: Colors.white,
          child: Stack(
            children: [
              Positioned(
                top: 100,
                right: 15,
                left: 12,
                child: Container(
                  height: 60,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Color(0xffFFF7F1)),
                  child: TextFormField(
                    controller: _queryController,
                    style: TextStyle(fontSize: 15.0),
                    decoration: InputDecoration(
                        contentPadding: new EdgeInsets.only(top: 20, left: 20),
                        border: InputBorder.none,
                        suffixIcon:

                            // wooComApihandler.state == ViewState.IDLE?
                            Padding(
                          padding: EdgeInsets.only(right: 20, top: 10),
                          child: InkWell(
                            onTap: () async {
                              print("after");
                              print(_queryController.text);

                              Navigator.pushNamed(
                                  context, RoutePaths.SearchBooksview,
                                  arguments: SearchArguments(
                                      query: _queryController.text,
                                      list1: wooComApihandler.products1));
                            },
                            child: Icon(
                              Icons.search,
                              color: Colors.black54,
                              size: 30,
                            ),
                          ),
                          // icon is 48px widget.
                        ),
                        //     :
                        // wooComApihandler.state == ViewState.BUSY?
                        // Padding(
                        //   padding: EdgeInsets.only(right: 10, top: 10,left: 10,bottom: 10),
                        //   child: Container(
                        //     height: 20,
                        //     width: 20,
                        //     margin: EdgeInsets.all(5),
                        //     child: CircularProgressIndicator(
                        //       strokeWidth: 2.0,
                        //       valueColor : AlwaysStoppedAnimation(Colors.grey),
                        //     ),
                        //   ),
                        // ):Container(),
                        hintText: 'Type Book Name / Topic to Search',
                        hintStyle: TextStyle(
                            fontSize: 15.0, color: Color(0xff888C94))),
                  ),
                ),
              ),
              // Positioned.fill(
              //   bottom: -340,
              //   child: ValueListenableBuilder<double>(
              //       valueListenable: topBannerImagePaddingNotifier,
              //       builder: (context, value, child) {
              //         return Padding(
              //           padding: EdgeInsets.only(top: value),
              //           child: RotationTransition(
              //             turns: _rotationAnimation,
              //             child: Opacity(
              //               opacity: 0.6,
              //               child: Container(
              //                   //color: Colors.red,
              //                   child: Image.asset(
              //                 'assets/images/360_book_banner1.png',
              //                 fit: BoxFit.fitWidth,
              //               )),
              //             ),
              //           ),
              //         );
              //       }),
              // ),
              // Center(
              //   child: Column(
              //     mainAxisSize: MainAxisSize.min,
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Container(
              //         width: CustomAppTheme.fullWidth(context),
              //         child: Padding(
              //           padding: const EdgeInsets.only(top: 77.0, left: 18),
              //           child: Text(
              //             "Get Study materials for any \ncollege and university",
              //             //style: GoogleFonts(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
              //             //style: GoogleFonts.fjallaOne(color: Colors.white, fontSize: 23),
              //             style: GoogleFonts.francoisOne(
              //                 color: Colors.white, fontSize: 22, height: 1.2),
              //             //style: GoogleFonts.firaSans(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w500),
              //           ),
              //         ),
              //       ),
              //       Container(
              //         width: CustomAppTheme.fullWidth(context),
              //         child: Padding(
              //           padding: const EdgeInsets.only(top: 11.0, left: 18),
              //           child: Text(
              //             "eBooks  |  Lecture Notes  |  Syllabus  |  Videos  |\nImportant Questions  |  Journals",
              //             //style: GoogleFonts(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
              //             //style: GoogleFonts.fjallaOne(color: Colors.white, fontSize: 23),
              //             style: GoogleFonts.b612(
              //                 color: Colors.white, fontSize: 11, height: 1.7),
              //             //style: GoogleFonts.firaSans(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w500),
              //           ),
              //         ),
              //       )
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.grey,
    );
  }

  bottomViewContent() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            child: Padding(
              padding: EdgeInsets.fromLTRB(14.0, middleWare.minimumPadding, 0.0,
                  middleWare.minimumPadding * 1.8),
              child: Text(
                "Sell your eContent on ${MiddleWare.APP_NAME}",
                textAlign: TextAlign.left,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Colors.black),
              ),
            ),
          ),
        ),
        Container(
          child: Padding(
            padding: EdgeInsets.only(left: 10.0, right: 10.0),
            child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(8.0)),
                child: Image.asset(
                  'assets/images/ic_sell_your_econtent.png',
                  height: 200,
                  fit: BoxFit.cover,
                )),
          ),
        ),
        Container(
          padding:
              EdgeInsets.only(left: 10.0, bottom: 10, top: 20, right: 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Center(
                child: Opacity(
                  opacity: 0.8,
                  child: Text(
                    "We help publishers, content providers, expert professionals, and individual authors to upload, promote and sell their eContent on ${MiddleWare.APP_NAME}.",
                    textAlign: TextAlign.start,
                    style:
                        TextStyle(fontSize: 16.5, fontWeight: FontWeight.w400),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 14.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0, top: 2.0),
                      child: Icon(
                        Icons.fiber_manual_record,
                        color: Colors.orange,
                        size: 16,
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0.0),
                        child: Opacity(
                          opacity: 0.8,
                          child: Text(
                            "Get you own branded mobile reader app",
                            style: TextStyle(
                                fontSize: 15.6, fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(left: 14.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0, top: 2.0),
                      child: Icon(
                        Icons.fiber_manual_record,
                        color: Colors.orange,
                        size: 16,
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0.0),
                        child: Opacity(
                          opacity: 0.8,
                          child: Text(
                            "Promote your company",
                            style: TextStyle(
                                fontSize: 15.6, fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(left: 14.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0, top: 2.0),
                      child: Icon(
                        Icons.fiber_manual_record,
                        color: Colors.orange,
                        size: 16,
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0.0),
                        child: Opacity(
                          opacity: 0.8,
                          child: Text(
                            "Protect your ebooks from piracy.",
                            style: TextStyle(
                                fontSize: 15.6, fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(left: 14.0),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0, top: 2.0),
                      child: Icon(
                        Icons.fiber_manual_record,
                        color: Colors.orange,
                        size: 16,
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0.0),
                        child: Opacity(
                          opacity: 0.8,
                          child: Text(
                            "Sell your ebooks with a higher profit margin",
                            style: TextStyle(
                                fontSize: 15.6, fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
/*
                                  Center(
                                    child: Container(
                                      width: CustomAppTheme.fullWidth(context) * 0.60,
                                      height: 40,
                                      child: CustomRaisedButton(
                                        text: "Contact Us Today",
                                        textColor: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        buttonColor: primaryColor,
                                        onPressed: () {},
                                      ),
                                    ),
                                  ),
*/
        SizedBox(height: 20),
      ],
    );
  }

  Container getLabels(String strTitle, onClickEvent) {
    try {
      return Container(
        child: Padding(
          padding: const EdgeInsets.only(left: 14.0),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                flex: 70,
                child: Text(
                  strTitle,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: Colors.black),
                ),
              ),
              Flexible(
                flex: 30,
                child: FlatButton(
                  onPressed: onClickEvent,
                  child: Text(
                    "More",
                    textAlign: TextAlign.left,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: newButtonColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Widget getCategoryItems(wooComApiHandler model) {
    try {
      return Container(
        // height: 150,
        color: Colors.white,
        child: Stack(
          children: [
            Center(
              child: Container(
                //color: Colors.red,
                child: Column(
                  //mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: CustomAppTheme.fullWidth(context),
                      height: 40.0,

                      //padding: EdgeInsets.fromLTRB(0.0, middleWare.minimumPadding, 0.0, middleWare.minimumPadding),
                      child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: gategoriesTitle.length,
                          //model.categoryItems.length,
                          physics: BouncingScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) =>
                              _categoryItemsView(
                                //  model.categoryItems[index],
                                gategoriesTitle[index],
                              )),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Container(
                        width: 160,
                        height: 40.0,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(60),
                          splashColor: Colors.grey,

                          ///ontap-category
                          onTap: () {
                            showcategories(
                              'Choose Category',
                              model,
                            );

                            // showModalBottomSheet(
                            //   context: context,
                            //   builder: (BuildContext context) {
                            //     return BottomSheet(
                            //       onClosing: () {},
                            //       builder: (BuildContext context) {
                            //         bool b = false;
                            //         bool c = false;
                            //         return StatefulBuilder(
                            //           builder: (BuildContext context, setState) {
                            //             return Column(
                            //               children: [
                            //                 Visibility(
                            //                   visible: c,
                            //                   child: CircularProgressIndicator(),
                            //                 ),
                            //                 ElevatedButton(onPressed: (){
                            //                   setState((){
                            //                     c=true;
                            //                   });
                            //                 }, child: Text('submit')),
                            //                 Switch(
                            //                   onChanged: (bool v) {
                            //                     setState(() => b = v);
                            //                   },
                            //                   value: b,
                            //                 ),
                            //               ],
                            //             );
                            //           }
                            //         );
                            //       },
                            //     );
                            //   },
                            // );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(50.0),
                                border:
                                    Border.all(color: categoryCircularColor)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Container(
                                      alignment: Alignment.center,
                                      height: 30,
                                      width: 30,
                                      decoration: BoxDecoration(
                                          color: Color(0xffe8cd7d),
                                          shape: BoxShape.circle),
                                      child: Image.asset(
                                        "assets/images/category.png",
                                        fit: BoxFit.cover,
                                      )),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 6.0,
                                      bottom: 6.0,
                                      left: 5.0,
                                      right: 5.0),
                                  child: Text(
                                    "Categories",
                                    //"${middleWare.validString(categoryItems.categoryName)}",
                                    style: TextStyle(
                                        color: Colors.black87.withOpacity(0.8),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_drop_down,
                                  size: 30,
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Divider(
                  height: 0,
                  thickness: 0.5,
                  color: Colors.grey.withOpacity(0.5),
                  //color: Colors.yellow,
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    // return null;
  }

  _categoryItemsView(gategoriesTitle) {
    return Padding(
        //padding: const EdgeInsets.only(left: 5.0, right: 5.0, top: 10, bottom: 10.0),
        padding:
            const EdgeInsets.only(left: 10.0, right: 5.0, top: 0, bottom: 0.0),
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(60),
              splashColor: Colors.grey,

              ///ontap-category
              onTap: () {
                try {
                  if (dataConnectionStatus == DataConnectionStatus.connected) {
                    switch (gategoriesTitle['title']) {
                      case "New Releases":
                        return Navigator.pushNamed(
                            context, RoutePaths.MoreBookView,
                            arguments: SeeMoreArguments(
                              title: "New Releases",
                              list1: wooComApihandler.products,
                            )).then((value) async {
                          _getRefresh();
                        });

                      case "Featured":
                        return Navigator.pushNamed(
                            context, RoutePaths.MoreBookView,
                            arguments: SeeMoreArguments(
                              title: "Featured",
                              list1: wooComApihandler.featuredProducts,
                            )).then((value) async {
                          _getRefresh();
                        });
                    }
                  } else {
                    showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
                  }
                } catch (e) {
                  print(e);
                }
              },
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(50.0),
                    border: Border.all(color: categoryCircularColor)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                              color: Color(gategoriesTitle['color_code']),
                              shape: BoxShape.circle),
                          child: gategoriesTitle['img_path'].contains(".png")
                              ? Image.asset(
                                  "${gategoriesTitle['img_path']}",
                                  height: 30,
                                  width: 30,
                                  fit: BoxFit.scaleDown,
                                )
                              : Container()),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 6.0, bottom: 6.0, left: 1.0, right: 12.0),
                      child: Text(
                        "${gategoriesTitle['title']}",
                        //"${middleWare.validString(categoryItems.categoryName)}",
                        style: TextStyle(
                            color: Colors.black87.withOpacity(0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500),
                      ),
                    )
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 30,
            ),
          ],
        ));
  }

  // showcategories(String title, wooComApiHandler model) {
  //   return showCustomBottomSheet(
  //       context: context,
  //       child: StatefulBuilder(
  //           builder: (BuildContext context, StateSetter setState) {
  //         return Column(
  //           children: [
  //             Padding(
  //               padding: const EdgeInsets.only(top: 20, bottom: 20),
  //               child: Text(
  //                 title,
  //                 style: TextStyle(
  //                     color: Colors.black87,
  //                     fontSize: 20,
  //                     fontWeight: FontWeight.w500),
  //               ),
  //             ),
  //             wooComApihandler.categoryList.isNotEmpty
  //                 ? Column(
  //                     children: [
  //                       Container(
  //                         height: 0.5,
  //                         width: double.infinity,
  //                         decoration: BoxDecoration(
  //                           color: Colors.grey.withOpacity(0.5),
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: Colors.black87.withOpacity(0.5),
  //                               spreadRadius: 0.5,
  //                               blurRadius: 1.5,
  //                               offset:
  //                                   Offset(0, 0), // changes position of shadow
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       Container(
  //                         child: Padding(
  //                           padding: const EdgeInsets.all(15),
  //                           child: Column(
  //                             children: [
  //                               wooComApihandler.categoryList.length > 0
  //                                   ? ListView.separated(
  //                                       itemCount: wooComApihandler
  //                                           .categoryList.length,
  //                                       shrinkWrap: true,
  //                                       physics: ClampingScrollPhysics(),
  //                                       itemBuilder: (context, index) {
  //                                         return ListTile(
  //                                             title: Text(
  //                                               wooComApihandler
  //                                                   .categoryList[index].name,
  //                                               style: TextStyle(
  //                                                   fontSize: 16.0,
  //                                                   fontWeight:
  //                                                       FontWeight.w500),
  //                                             ),
  //                                             enabled: categoryLoder,
  //                                             onTap: () {
  //                                               setState(() {
  //                                                 categoryLoder = false;
  //                                               });
  //
  //                                               wooComApihandler
  //                                                       .categoryList[index]
  //                                                       .display
  //                                                       .toLowerCase()
  //                                                       .contains("default")
  //                                                   ? wooComApihandler
  //                                                       .getcategoryProduct(
  //                                                           categoryId:
  //                                                               wooComApihandler
  //                                                                   .categoryList[
  //                                                                       index]
  //                                                                   .id
  //                                                                   .toString(),
  //                                                           currentPage:
  //                                                               categoryCurrentPage)
  //                                                       .then((value) {
  //                                                       setState(() {
  //                                                         categoryLoder = true;
  //                                                       });
  //                                                       Navigator.pushNamed(
  //                                                           context,
  //                                                           RoutePaths
  //                                                               .MoreBookView,
  //                                                           arguments:
  //                                                               SeeMoreArguments(
  //                                                             id: wooComApihandler
  //                                                                 .categoryList[
  //                                                                     index]
  //                                                                 .id,
  //                                                             title: wooComApihandler
  //                                                                 .categoryList[
  //                                                                     index]
  //                                                                 .name,
  //                                                             list1: wooComApihandler
  //                                                                 .categoryProduct,
  //                                                           ));
  //                                                     })
  //                                                   : null;
  //
  //                                               wooComApihandler
  //                                                       .categoryList[index]
  //                                                       .display
  //                                                       .toLowerCase()
  //                                                       .contains(
  //                                                           "subcategories")
  //                                                   ? wooComApihandler
  //                                                       .getCategoryList(
  //                                                           wooComApihandler
  //                                                               .categoryList[
  //                                                                   index]
  //                                                               .id)
  //                                                       .then((value) {
  //                                                       setState(() {
  //                                                         categoryLoder = true;
  //                                                       });
  //                                                       Navigator.pushNamed(
  //                                                           context,
  //                                                           RoutePaths
  //                                                               .SelectCategory,
  //                                                           arguments: categoryListArguments(
  //                                                               wooComApihandler
  //                                                                   .ParentcategoryList));
  //                                                     })
  //                                                   : Container();
  //                                             },
  //                                             trailing: wooComApihandler
  //                                                     .categoryList[index]
  //                                                     .display
  //                                                     .contains("subcategories")
  //                                                 ? Icon(
  //                                                     Icons.arrow_forward_ios,
  //                                                     color: Colors.black87,
  //                                                     size: 20,
  //                                                   )
  //                                                 : SizedBox(
  //                                                     height: 0,
  //                                                     width: 0,
  //                                                   ));
  //                                       },
  //                                       separatorBuilder: (context, index) {
  //                                         return Divider(
  //                                           thickness: 1.5,
  //                                           color: Colors.grey[300],
  //                                         );
  //                                       },
  //                                     )
  //                                   : Container(),
  //                               SizedBox(
  //                                 height: 10,
  //                               )
  //                             ],
  //                           ),
  //                         ),
  //                       )
  //                     ],
  //                   )
  //                 : SizedBox(
  //                     height: 150,
  //                     child: Center(
  //                       child: Column(
  //                         mainAxisAlignment: MainAxisAlignment.center,
  //                         children: [
  //                           Icon(Icons.sms_failed_outlined,
  //                               size: 40, color: Colors.black45),
  //                           Text(
  //                             'Category is Empty!',
  //                             style: TextStyle(
  //                                 color: Colors.black45,
  //                                 fontSize: 20,
  //                                 fontWeight: FontWeight.w500),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   )
  //           ],
  //         );
  //       }));
  // }

  showcategories(String title, wooComApiHandler model) {
    return showCustomBottomSheet(
      context: context,
      child: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 20),
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              wooComApihandler.categoryList.isNotEmpty
                  ? Column(
                children: [
                  Container(
                    height: 0.5,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black87.withOpacity(0.5),
                          spreadRadius: 0.5,
                          blurRadius: 1.5,
                          offset: Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        children: [
                          wooComApihandler.categoryList.length > 0
                              ? ListView.separated(
                            itemCount: wooComApihandler
                                .categoryList.length,
                            shrinkWrap: true,
                            physics: ClampingScrollPhysics(),
                            itemBuilder: (context, index) {
                              return ListTile(
                                title: Text(
                                  wooComApihandler
                                      .categoryList[index].name,
                                  style: TextStyle(
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                enabled: categoryLoder,
                                onTap: () {
                                  showLog(
                                      'Clicked on category: ${wooComApihandler.categoryList[index].name}');

                                  setState(() {
                                    categoryLoder = false;
                                  });

                                  final categoryDisplay =
                                  wooComApihandler
                                      .categoryList[index].display
                                      .toLowerCase();

                                  if (categoryDisplay.contains(
                                      "default")) {
                                    showLog(
                                        'Fetching products for category ID: ${wooComApihandler.categoryList[index].id}');
                                    wooComApihandler
                                        .getcategoryProduct(
                                      categoryId: wooComApihandler
                                          .categoryList[index].id
                                          .toString(),
                                      currentPage: categoryCurrentPage,
                                    )
                                        .then((value) {
                                      setState(() {
                                        categoryLoder = true;
                                      });
                                      showLog(
                                          'Navigating to MoreBookView with ID: ${wooComApihandler.categoryList[index].id}');
                                      Navigator.pushNamed(
                                        context,
                                        RoutePaths.MoreBookView,
                                        arguments: SeeMoreArguments(
                                          id: wooComApihandler
                                              .categoryList[index].id,
                                          title: wooComApihandler
                                              .categoryList[index].name,
                                          list1: wooComApihandler
                                              .categoryProduct,
                                        ),
                                      );
                                    }).catchError((e) {
                                      showLog(
                                          'Error fetching products for category: $e');
                                    });
                                  } else if (categoryDisplay.contains(
                                      "subcategories")) {
                                    showLog(
                                        'Fetching subcategories for parent ID: ${wooComApihandler.categoryList[index].id}');
                                    wooComApihandler
                                        .getCategoryList(
                                        wooComApihandler
                                            .categoryList[index]
                                            .id)
                                        .then((value) {
                                      setState(() {
                                        categoryLoder = true;
                                      });
                                      showLog(
                                          'Navigating to SelectCategory for parent ID: ${wooComApihandler.categoryList[index].id}');
                                      Navigator.pushNamed(
                                        context,
                                        RoutePaths.SelectCategory,
                                        arguments:
                                        categoryListArguments(
                                            wooComApihandler
                                                .ParentcategoryList),
                                      );
                                    }).catchError((e) {
                                      showLog(
                                          'Error fetching subcategories: $e');
                                    });
                                  } else if (categoryDisplay.contains("both")) {
                                    showLog('Handling category type "both" for ID: ${wooComApihandler.categoryList[index].id}');

                                    Future.wait(<Future>[
                                      wooComApihandler.getCategoryList(wooComApihandler.categoryList[index].id),
                                      wooComApihandler.getcategoryProduct(
                                        categoryId: wooComApihandler.categoryList[index].id.toString(),
                                        currentPage: categoryCurrentPage,
                                      ),
                                    ]).then((results) {
                                      setState(() {
                                        categoryLoder = true;
                                      });

                                      // First navigate to SelectCategory (subcategories)
                                      showLog('Navigating to SelectCategory for parent ID: ${wooComApihandler.categoryList[index].id}');
                                      Navigator.pushNamed(
                                        context,
                                        RoutePaths.SelectCategory,
                                        arguments: categoryListArguments(wooComApihandler.ParentcategoryList),
                                      ).then((_) {
                                        // Then navigate to MoreBookView (products)
                                        showLog('Navigating to MoreBookView for categoryId: ${wooComApihandler.categoryList[index].id}');
                                        Navigator.pushNamed(
                                          context,
                                          RoutePaths.MoreBookView,
                                          arguments: SeeMoreArguments(
                                            id: wooComApihandler.categoryList[index].id,
                                            title: wooComApihandler.categoryList[index].name,
                                            list1: wooComApihandler.categoryProduct,
                                          ),
                                        );
                                      });
                                    }).catchError((e) {
                                      showLog('Error fetching data for category type "both": $e');
                                    });
                                  }


                                  else {
                                    showLog(
                                        'Category display type not handled: $categoryDisplay');
                                  }
                                },
                                trailing: wooComApihandler
                                    .categoryList[index]
                                    .display
                                    .contains(
                                    "subcategories")
                                    ? Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.black87,
                                  size: 20,
                                )
                                    : SizedBox(
                                  height: 0,
                                  width: 0,
                                ),
                              );
                            },
                            separatorBuilder: (context, index) {
                              return Divider(
                                thickness: 1.5,
                                color: Colors.grey[300],
                              );
                            },
                          )
                              : Container(),
                          SizedBox(
                            height: 10,
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              )
                  : SizedBox(
                height: 150,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sms_failed_outlined, size: 40, color: Colors.black45),
                      Text(
                        'Category is Empty!',
                        style: TextStyle(
                          color: Colors.black45,
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }


  Column getNewReleaseList(wooComApiHandler model) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          getLabels("New Releases", () {
            ///see more on tap
            try {
              if (dataConnectionStatus == DataConnectionStatus.connected) {
                Navigator.pushNamed(context, RoutePaths.MoreBookView,
                    arguments: SeeMoreArguments(
                      title: "New Releases",
                      list1: wooComApihandler.products,
                    )).then((value) async {
                  _getRefresh();
                });
              } else {
                showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
              }
            } catch (e) {
              print(e);
            }
          }),
          Container(
            width: _width,
            height: 340.0,
            padding: EdgeInsets.fromLTRB(
                0.0, middleWare.minimumPadding, 0.0, middleWare.minimumPadding),
            child: model.state == ViewState.IDLE
                ? ListView.builder(
                    //shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    itemCount: wooComApihandler.products.length,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) =>
                        _newReleaseView(model, index))
                : showShimmerLoader(),
          ),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  _newReleaseView(wooComApiHandler model, int index) {
    return Padding(
      padding: EdgeInsets.only(left: index == 0 ? 8.0 : 0.0),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                wooComApihandler.getBookDetail(
                    wooComApihandler.products[index], context);
              },
              child: Padding(
                padding: EdgeInsets.only(
                  left: middleWare.minimumPadding,
                  right: middleWare.minimumPadding,
                ),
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
                              tag: wooComApihandler.products[index].id,
                              child: wooComApihandler
                                              .products[index].images.length >
                                          0 &&
                                      wooComApihandler.products[index].images[0]
                                          .src.isNotEmpty
                                  ? Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          image: DecorationImage(
                                              image: NetworkImage(middleWare
                                                  .validString(wooComApihandler
                                                      .products[index]
                                                      .images[0]
                                                      .src)),
                                              fit: BoxFit.fill)),
                                    )
                                  : Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                              color: Colors.grey
                                                  .withOpacity(0.4))),
                                      child: Image.asset(
                                        'assets/images/pragati_empty_book.png',
                                        fit: BoxFit.fill,
                                      ))),
                          SizedBox(
                            height: 5,
                          ),

                          // Text(authors_name.toString()),

                          getItemTitle(middleWare.validString(
                              wooComApihandler.products[index].name)),
                          getItemCollegeName(middleWare.validString(
                              wooComApihandler.authornames[index])),
//                           wooComApihandler.uploadtype[index] == ""
//                               ? getItemCollegeName("Paperback")
//                               : getItemCollegeName("eBook"),
                          /*Row(
                            children: [
                              model.wooComapihandler.products[index].price!=''?
                              double.parse(model.wooComapihandler
                                          .products[index].price) <
                                      double.parse(model.wooComapihandler
                                          .products[index].regularPrice)
                                  ? Container(
                                      padding: const EdgeInsets.only(
                                          top: 6.0, left: 4.0, right: 4.0),
                                      child: Text(
                                        middleWare.strRupeeCurrency +
                                            middleWare.validString(model
                                                .wooComapihandler
                                                .products[index]
                                                .regularPrice),
                                        style: TextStyle(
                                            fontSize: 10,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            color: Colors.grey),
                                      ),
                                    )
                                  : Text(""):Text(""),
                              model.wooComapihandler.products[index].price!=''?
                              getItemCollegeName(middleWare.strRupeeCurrency +
                                  middleWare.validString(model
                                      .wooComapihandler.products[index].price)):SizedBox(height: 0,width: 0,),
                            ],
                          ),*/
                          // putRatingsValue("4.0"),
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 8.0, left: 4.0, right: 4.0),
                            child: Row(
                              children: [
                                wooComApihandler.products[index].price != ''
                                    ? double.parse(wooComApihandler
                                                .products[index].price) <
                                            double.parse(wooComApihandler
                                                .products[index].regularPrice)
                                        ? Text(
                                            "${middleWare.strRupeeCurrency} ${wooComApihandler.products[index].regularPrice}",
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
                                  "${middleWare.strRupeeCurrency} ${wooComApihandler.products[index].price}",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: middleWare.customTextStyle(
                                      14.00, Colors.black, 'Roboto', true),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 5.0, left: 4.0, right: 4.0),
                              child: InkWell(
                                onTap: () async {
                                  // wooComApihandler.getCartListForCheckout();
                                  // print('list of order de tails${wooComApihandler.result}');
                                  Navigator.pushNamed(
                                      context, RoutePaths.AddToCart,
                                      arguments: addCartArguments(
                                          productList: wooComApihandler
                                              .products[index]));
                                  // try {
                                  //   if (!homeBooksViewModel.userLogin) {
                                  //     Navigator.pushNamed(
                                  //         context, RoutePaths.Login);
                                  //   } else {
                                  //     if (topSelling.libraryStatus) {
                                  //       Navigator.pushNamed(
                                  //           context,
                                  //           RoutePaths
                                  //               .MyPublisherBookViewPage,
                                  //           arguments:
                                  //           PublisherBookArguments(
                                  //               bookSubjectCode:
                                  //               topSelling.code,
                                  //               bookName:
                                  //               topSelling.name,
                                  //               rootBookID:
                                  //               topSelling.id))
                                  //           .then((value) async {
                                  //         _getRefresh();
                                  //       });
                                  //     } else {
                                  //       try {
                                  //         if (dataConnectionStatus ==
                                  //             DataConnectionStatus
                                  //                 .connected) {
                                  //           if (middleWare.validString(
                                  //               topSelling.price
                                  //                   .toString()) ==
                                  //               '0' &&
                                  //               middleWare.validString(
                                  //                   topSelling.crossPrice
                                  //                       .toString()) ==
                                  //                   '0') {
                                  //             FocusScope.of(context)
                                  //                 .unfocus();
                                  //             var status =
                                  //             await homeBooksViewModel
                                  //                 .addToCart(middleWare
                                  //                 .validString(
                                  //                 topSelling.id));
                                  //             if (status
                                  //                 .toLowerCase()
                                  //                 .contains("success")) {
                                  //               showBottomSheetForBuyStatus(
                                  //                   topSelling,
                                  //                   context,
                                  //                   "Successfully added to My Books");
                                  //             } else {
                                  //               showBottomSheetForBuyStatus(
                                  //                   topSelling,
                                  //                   context,
                                  //                   status);
                                  //             }
                                  //           } else {
                                  //             showBottomSheetForBuyNow(
                                  //                 topSelling,
                                  //                 middleWare,
                                  //                 homeBooksViewModel,
                                  //                 context,
                                  //                 dataConnectionStatus,
                                  //                 middleWare.validString(
                                  //                     topSelling.id));
                                  //           }
                                  //         } else {
                                  //           showOfflineSnackBarUsingScaffoldKey(
                                  //               context, scaffoldKey);
                                  //         }
                                  //       } catch (e) {
                                  //         print(e);
                                  //       }
                                  //     }
                                  //   }
                                  // } catch (e) {
                                  //   print(e);
                                  // }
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
                                    )
                                        /*!topSelling.isBuyNowProcess
                                          ? Text(
                                        topSelling.libraryStatus
                                            ? "Read Book".toUpperCase()
                                            : "Buy Now".toUpperCase(),
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white),
                                      ) :
                                      Container(
                                        width: 15,
                                        height: 15,
                                        child:
                                        CircularProgressIndicator(
                                          strokeWidth: 1.7,
                                          valueColor:
                                          new AlwaysStoppedAnimation<
                                              Color>(Colors.white),
                                        ),
                                      ),*/
                                        ),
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
          ),
          wooComApihandler.products[index].price != ''
              ? double.parse(wooComApihandler.products[index].price) <
                      double.parse(
                          wooComApihandler.products[index].regularPrice)
                  ? Positioned(
                      top: 137,
                      left: 14,
                      child: getdiscountvalue(
                          100 *
                              (double.parse(wooComApihandler
                                      .products[index].regularPrice) -
                                  double.parse(
                                      wooComApihandler.products[index].price)) /
                              double.parse(wooComApihandler
                                  .products[index].regularPrice),
                          wooComApihandler.products[index].onSale == true
                              ? 'New'
                              : ''),
                    )
                  : SizedBox()
              : SizedBox()
        ],
      ),
    );
  }

  Column getFeaturedList(wooComApiHandler model) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          getLabels("Featured", () {
            try {
              if (dataConnectionStatus == DataConnectionStatus.connected) {
                Navigator.pushNamed(context, RoutePaths.MoreBookView,
                    arguments: SeeMoreArguments(
                      title: "Featured",
                      list1: wooComApihandler.featuredProducts,
                    )).then((value) async {
                  _getRefresh();
                });
              } else {
                showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
              }
            } catch (e) {
              print(e);
            }
          }),
          Container(
            width: _width,
            height: 350.0,
            padding: EdgeInsets.fromLTRB(
                0.0, middleWare.minimumPadding, 0.0, middleWare.minimumPadding),
            child: model.state == ViewState.IDLE
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: wooComApihandler.featuredProducts.length,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) =>
                        newFeaturedView(model, index))
                : showShimmerLoader(),
          ),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  newFeaturedView(wooComApiHandler model, int index) {
    return Padding(
      padding: EdgeInsets.only(left: index == 0 ? 8.0 : 0.0),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                /*Navigator.pushNamed(context, RoutePaths.BookDetailViewPage,
                    arguments: BookDetailViewArguments(
                      productsList: model.wooComapihandler.featuredProducts[index],
                        ));*/
                wooComApihandler.getBookDetail(
                    wooComApihandler.featuredProducts[index], context);
              },
              child: Padding(
                padding: EdgeInsets.only(
                  left: middleWare.minimumPadding,
                  right: middleWare.minimumPadding,
                ),
                child: Card(
                  elevation: 5,
                  child: Container(
                    decoration: BoxDecoration(
                        //color: Colors.red,
                        //border: Border.all(color: Colors.grey.withOpacity(0.5))
                        ),
                    width: MediaQuery.of(context).size.width * 0.44,
                    child: Padding(
                      padding: EdgeInsets.all(middleWare.minimumPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Hero(
                              tag: wooComApihandler.featuredProducts[index].id,
                              child: wooComApihandler.featuredProducts[index]
                                              .images.length >
                                          0 &&
                                      middleWare
                                          .validString(wooComApihandler
                                              .featuredProducts[index]
                                              .images[0]
                                              .src)
                                          .isNotEmpty
                                  ? Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          image: DecorationImage(
                                              image: NetworkImage(middleWare
                                                  .validString(wooComApihandler
                                                      .featuredProducts[index]
                                                      .images[0]
                                                      .src)),
                                              fit: BoxFit.fill)),
                                    )
                                  : Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                              color: Colors.grey
                                                  .withOpacity(0.4))),
                                      child: Image.asset(
                                        'assets/images/pragati_empty_book.png',
                                        fit: BoxFit.fill,
                                      ))),
                          middleWare.putSizedBoxHeight(5),
                          getItemTitle(middleWare.validString(
                              wooComApihandler.featuredProducts[index].name)),
                          getItemCollegeName(middleWare.validString(
                              wooComApihandler.Fauthornames[index])),
//                           wooComApihandler.Fuploadtype[index] == ""
//                               ? getItemCollegeName("Paperback")
//                               : getItemCollegeName("eBook"),
                          /*Row(
                            children: [
                              double.parse(model.wooComapihandler
                                          .featuredProducts[index].price) <
                                      double.parse(model.wooComapihandler
                                          .featuredProducts[index].regularPrice)
                                  ? Container(
                                      padding: const EdgeInsets.only(
                                          top: 6.0, left: 4.0, right: 4.0),
                                      child: Text(
                                        middleWare.strRupeeCurrency +
                                            middleWare.validString(model
                                                .wooComapihandler
                                                .featuredProducts[index]
                                                .regularPrice),
                                        style: TextStyle(
                                            fontSize: 10,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            color: Colors.grey),
                                      ),
                                    )
                                  : Text(""),
                              getItemCollegeName(middleWare.strRupeeCurrency +
                                  middleWare.validString(model.wooComapihandler
                                      .featuredProducts[index].price)),
                            ],
                          ),*/
                          // putRatingsValue("4.0"),
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 8.0, left: 4.0, right: 4.0),
                            child: Row(
                              children: [
                                wooComApihandler
                                            .featuredProducts[index].price !=
                                        ''
                                    ? double.parse(wooComApihandler
                                                .featuredProducts[index]
                                                .price) <
                                            double.parse(wooComApihandler
                                                .featuredProducts[index]
                                                .regularPrice)
                                        ? Text(
                                            "${middleWare.strRupeeCurrency} ${wooComApihandler.featuredProducts[index].regularPrice}",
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
                                  "${middleWare.strRupeeCurrency} ${wooComApihandler.featuredProducts[index].price}",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: middleWare.customTextStyle(
                                      14.00, Colors.black, 'Roboto', true),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 10.0, left: 4.0, right: 4.0),
                              child: InkWell(
                                onTap: () async {
                                  try {
                                    Navigator.pushNamed(
                                        context, RoutePaths.AddToCart,
                                        arguments: addCartArguments(
                                            productList: wooComApihandler
                                                .featuredProducts[index]));
                                    /*if (!homeBooksViewModel.userLogin) {
                                      Navigator.pushNamed(
                                          context, RoutePaths.Login);
                                    } else {
                                      if (newArrival.libraryStatus) {
                                        Navigator.pushNamed(
                                                context,
                                                RoutePaths
                                                    .MyPublisherBookViewPage,
                                                arguments:
                                                    PublisherBookArguments(
                                                        bookSubjectCode:
                                                            newArrival.code,
                                                        bookName:
                                                            newArrival.name,
                                                        rootBookID:
                                                            newArrival.id))
                                            .then((value) async {
                                          _getRefresh();
                                        });
                                      } else {
                                        try {
                                          if (dataConnectionStatus ==
                                              DataConnectionStatus.connected) {
                                            if (middleWare.validString(
                                                        newArrival.price
                                                            .toString()) ==
                                                    '0' &&
                                                middleWare.validString(
                                                        newArrival.crossPrice
                                                            .toString()) ==
                                                    '0') {
                                              FocusScope.of(context).unfocus();
                                              var status =
                                                  await homeBooksViewModel
                                                      .addToCart(middleWare
                                                          .validString(
                                                              newArrival.id));
                                              if (status
                                                  .toLowerCase()
                                                  .contains("success")) {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    "Successfully added to My Books");
                                              } else {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    status);
                                              }
                                            } else {
                                              showBottomSheetForBuyNowNewArrival(
                                                  newArrival,
                                                  middleWare,
                                                  homeBooksViewModel,
                                                  context,
                                                  dataConnectionStatus,
                                                  middleWare.validString(
                                                      newArrival.id));
                                            }
                                          } else {
                                            showOfflineSnackBarUsingScaffoldKey(
                                                context, scaffoldKey);
                                          }
                                        } catch (e) {
                                          print(e);
                                        }
                                      }
                                    }*/
                                  } catch (e) {
                                    print(e);
                                  }
                                },
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3.0),
                                      color: buttoncolor),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Center(
                                        child: Text("Add to cart",
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold))
                                        /*!newArrival.isBuyNowProcess
                                          ? Text(
                                              newArrival.libraryStatus
                                                  ? "Read Book".toUpperCase()
                                                  : "Buy Now".toUpperCase(),
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.white),
                                            )
                                          : Container(
                                              width: 15,
                                              height: 15,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.7,
                                                valueColor:
                                                    new AlwaysStoppedAnimation<
                                                        Color>(Colors.white),
                                              ),
                                            ),*/
                                        ),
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
          ),
          double.parse(wooComApihandler.featuredProducts[index].price) <
                  double.parse(
                      wooComApihandler.featuredProducts[index].regularPrice)
              ? Positioned(
                  top: 137,
                  left: 14,
                  child: getdiscountvalue(
                      100 *
                          (double.parse(wooComApihandler
                                  .featuredProducts[index].regularPrice) -
                              double.parse(wooComApihandler
                                  .featuredProducts[index].price)) /
                          double.parse(wooComApihandler
                              .featuredProducts[index].regularPrice),
                      wooComApihandler.featuredProducts[index].onSale == true
                          ? 'New'
                          : ''),
                )
              : SizedBox()
        ],
      ),
    );
  }

  Column getPharmacyList(wooComApiHandler model) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          getLabels("Pharmacy", () {
            try {
              if (dataConnectionStatus == DataConnectionStatus.connected) {
                Navigator.pushNamed(context, RoutePaths.MoreBookView,
                    arguments: SeeMoreArguments(
                      title: "Pharmacy",
                      list1: wooComApihandler.pharmacyList,
                    )).then((value) async {
                  _getRefresh();
                });
              } else {
                showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
              }
            } catch (e) {
              print(e);
            }
          }),
          Container(
            width: _width,
            height: 350.0,
            padding: EdgeInsets.fromLTRB(
                0.0, middleWare.minimumPadding, 0.0, middleWare.minimumPadding),
            child: wooComApihandler.pharmacyList.length > 0
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: wooComApihandler.pharmacyList.length,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) =>
                        newPharmacyListview(model, index))
                : showShimmerLoader(),
          ),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  newPharmacyListview(wooComApiHandler model, int index) {
    return Padding(
      padding: EdgeInsets.only(left: index == 0 ? 8.0 : 0.0),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                wooComApihandler.getBookDetail(
                    wooComApihandler.pharmacyList[index], context);
              },
              child: Padding(
                padding: EdgeInsets.only(
                  left: middleWare.minimumPadding,
                  right: middleWare.minimumPadding,
                ),
                child: Card(
                  elevation: 5,
                  child: Container(
                    decoration: BoxDecoration(
                        //color: Colors.red,
                        //border: Border.all(color: Colors.grey.withOpacity(0.5))
                        ),
                    width: MediaQuery.of(context).size.width * 0.44,
                    child: Padding(
                      padding: EdgeInsets.all(middleWare.minimumPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Hero(
                              tag: wooComApihandler.pharmacyList[index].id,
                              child: wooComApihandler.pharmacyList[index].images
                                              .length >
                                          0 &&
                                      middleWare
                                          .validString(wooComApihandler
                                              .pharmacyList[index]
                                              .images[0]
                                              .src)
                                          .isNotEmpty
                                  ? Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          image: DecorationImage(
                                              image: NetworkImage(middleWare
                                                  .validString(wooComApihandler
                                                      .pharmacyList[index]
                                                      .images[0]
                                                      .src)),
                                              fit: BoxFit.fill)),
                                    )
                                  : Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                              color: Colors.grey
                                                  .withOpacity(0.4))),
                                      child: Image.asset(
                                        'assets/images/pragati_empty_book.png',
                                        fit: BoxFit.fill,
                                      ))),
                          middleWare.putSizedBoxHeight(5),
                          getItemTitle(middleWare.validString(
                              wooComApihandler.pharmacyList[index].name)),
                          getItemCollegeName(middleWare.validString(
                              wooComApihandler.Pauthornames[index])),
//                           wooComApihandler.Puploadtype[index] == ""
//                               ? getItemCollegeName("Paperback")
//                               : getItemCollegeName("eBook"),
                          /*Row(
                            children: [
                              double.parse(model.wooComapihandler
                                          .pharmacyList[index].price) <
                                      double.parse(model.wooComapihandler
                                          .pharmacyList[index].regularPrice)
                                  ? Container(
                                      padding: const EdgeInsets.only(
                                          top: 6.0, left: 4.0, right: 4.0),
                                      child: Text(
                                        middleWare.strRupeeCurrency +
                                            middleWare.validString(model
                                                .wooComapihandler
                                                .pharmacyList[index]
                                                .regularPrice),
                                        style: TextStyle(
                                            fontSize: 10,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            color: Colors.grey),
                                      ),
                                    )
                                  : Text(""),
                              getItemCollegeName(middleWare.strRupeeCurrency +
                                  middleWare.validString(model.wooComapihandler
                                      .pharmacyList[index].price)),
                            ],
                          ),*/
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 8.0, left: 4.0, right: 4.0),
                            child: Row(
                              children: [
                                wooComApihandler.pharmacyList[index].price != ''
                                    ? double.parse(wooComApihandler
                                                .pharmacyList[index].price) <
                                            double.parse(wooComApihandler
                                                .pharmacyList[index]
                                                .regularPrice)
                                        ? Text(
                                            "${middleWare.strRupeeCurrency} ${wooComApihandler.pharmacyList[index].regularPrice}",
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
                                  "${middleWare.strRupeeCurrency} ${wooComApihandler.pharmacyList[index].price}",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: middleWare.customTextStyle(
                                      14.00, Colors.black, 'Roboto', true),
                                ),
                              ],
                            ),
                          ),
                          //putRatingsValue("4.0"),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 10.0, left: 4.0, right: 4.0),
                              child: InkWell(
                                onTap: () async {
                                  try {
                                    Navigator.pushNamed(
                                        context, RoutePaths.AddToCart,
                                        arguments: addCartArguments(
                                            productList: wooComApihandler
                                                .pharmacyList[index]));
                                    /*if (!homeBooksViewModel.userLogin) {
                                      Navigator.pushNamed(
                                          context, RoutePaths.Login);
                                    } else {
                                      if (newArrival.libraryStatus) {
                                        Navigator.pushNamed(
                                                context,
                                                RoutePaths
                                                    .MyPublisherBookViewPage,
                                                arguments:
                                                    PublisherBookArguments(
                                                        bookSubjectCode:
                                                            newArrival.code,
                                                        bookName:
                                                            newArrival.name,
                                                        rootBookID:
                                                            newArrival.id))
                                            .then((value) async {
                                          _getRefresh();
                                        });
                                      } else {
                                        try {
                                          if (dataConnectionStatus ==
                                              DataConnectionStatus.connected) {
                                            if (middleWare.validString(
                                                        newArrival.price
                                                            .toString()) ==
                                                    '0' &&
                                                middleWare.validString(
                                                        newArrival.crossPrice
                                                            .toString()) ==
                                                    '0') {
                                              FocusScope.of(context).unfocus();
                                              var status =
                                                  await homeBooksViewModel
                                                      .addToCart(middleWare
                                                          .validString(
                                                              newArrival.id));
                                              if (status
                                                  .toLowerCase()
                                                  .contains("success")) {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    "Successfully added to My Books");
                                              } else {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    status);
                                              }
                                            } else {
                                              showBottomSheetForBuyNowNewArrival(
                                                  newArrival,
                                                  middleWare,
                                                  homeBooksViewModel,
                                                  context,
                                                  dataConnectionStatus,
                                                  middleWare.validString(
                                                      newArrival.id));
                                            }
                                          } else {
                                            showOfflineSnackBarUsingScaffoldKey(
                                                context, scaffoldKey);
                                          }
                                        } catch (e) {
                                          print(e);
                                        }
                                      }
                                    }*/
                                  } catch (e) {
                                    print(e);
                                  }
                                },
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3.0),
                                      color: buttoncolor),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Center(
                                        child: Text("Add to cart",
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold))
                                        /*!newArrival.isBuyNowProcess
                                          ? Text(
                                              newArrival.libraryStatus
                                                  ? "Read Book".toUpperCase()
                                                  : "Buy Now".toUpperCase(),
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.white),
                                            )
                                          : Container(
                                              width: 15,
                                              height: 15,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.7,
                                                valueColor:
                                                    new AlwaysStoppedAnimation<
                                                        Color>(Colors.white),
                                              ),
                                            ),*/
                                        ),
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
          ),
          double.parse(wooComApihandler.pharmacyList[index].price) <
                  double.parse(
                      wooComApihandler.pharmacyList[index].regularPrice)
              ? Positioned(
                  top: 137,
                  left: 14,
                  child: getdiscountvalue(
                      100 *
                          (double.parse(wooComApihandler
                                  .pharmacyList[index].regularPrice) -
                              double.parse(
                                  wooComApihandler.pharmacyList[index].price)) /
                          double.parse(wooComApihandler
                              .pharmacyList[index].regularPrice),
                      wooComApihandler.pharmacyList[index].onSale == true
                          ? 'New'
                          : ''),
                )
              : SizedBox()
        ],
      ),
    );
  }

  Column getenginneringList(wooComApiHandler model) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          getLabels("Engineering", () {
            try {
              if (dataConnectionStatus == DataConnectionStatus.connected) {
                Navigator.pushNamed(context, RoutePaths.MoreBookView,
                    arguments: SeeMoreArguments(
                      title: "Engineering",
                      list1: wooComApihandler.enginneringList,
                    )).then((value) async {
                  _getRefresh();
                });
              } else {
                showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
              }
            } catch (e) {
              print(e);
            }
          }),
          Container(
            width: _width,
            height: 350.0,
            padding: EdgeInsets.fromLTRB(
                0.0, middleWare.minimumPadding, 0.0, middleWare.minimumPadding),
            child: wooComApihandler.enginneringList.length > 0
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: wooComApihandler.enginneringList.length,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) =>
                        newenginneringListview(model, index))
                : showShimmerLoader(),
          ),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  newenginneringListview(wooComApiHandler model, int index) {
    return Padding(
      padding: EdgeInsets.only(left: index == 0 ? 8.0 : 0.0),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                wooComApihandler.getBookDetail(
                    wooComApihandler.enginneringList[index], context);
              },
              child: Padding(
                padding: EdgeInsets.only(
                  left: middleWare.minimumPadding,
                  right: middleWare.minimumPadding,
                ),
                child: Card(
                  elevation: 5,
                  child: Container(
                    decoration: BoxDecoration(
                        //color: Colors.red,
                        //border: Border.all(color: Colors.grey.withOpacity(0.5))
                        ),
                    width: MediaQuery.of(context).size.width * 0.44,
                    child: Padding(
                      padding: EdgeInsets.all(middleWare.minimumPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Hero(
                              tag: wooComApihandler.enginneringList[index].id,
                              child: wooComApihandler.enginneringList[index]
                                              .images.length >
                                          0 &&
                                      middleWare
                                          .validString(wooComApihandler
                                              .enginneringList[index]
                                              .images[0]
                                              .src)
                                          .isNotEmpty
                                  ? Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          image: DecorationImage(
                                              image: NetworkImage(middleWare
                                                  .validString(wooComApihandler
                                                      .enginneringList[index]
                                                      .images[0]
                                                      .src)),
                                              fit: BoxFit.fill)),
                                    )
                                  : Container(
                                      height: 150,
                                      width: double.infinity,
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
                                    )),
                          middleWare.putSizedBoxHeight(5),
                          getItemTitle(middleWare.validString(
                              wooComApihandler.enginneringList[index].name)),
                          getItemCollegeName(middleWare.validString(
                              wooComApihandler.Eauthornames[index])),
//                           wooComApihandler.Euploadtype[index] == ""
//                               ? getItemCollegeName("Paperback")
//                               : getItemCollegeName("eBook"),
                          /*Row(
                            children: [
                              double.parse(model.wooComapihandler
                                          .enginneringList[index].price) <
                                      double.parse(model.wooComapihandler
                                          .enginneringList[index].regularPrice)
                                  ? Container(
                                      padding: const EdgeInsets.only(
                                          top: 6.0, left: 4.0, right: 4.0),
                                      child: Text(
                                        middleWare.strRupeeCurrency +
                                            middleWare.validString(model
                                                .wooComapihandler
                                                .enginneringList[index]
                                                .regularPrice),
                                        style: TextStyle(
                                            fontSize: 10,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            color: Colors.grey),
                                      ),
                                    )
                                  : Text(""),
                              getItemCollegeName(middleWare.strRupeeCurrency +
                                  middleWare.validString(model.wooComapihandler
                                      .enginneringList[index].price))
                            ],
                          ),*/
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 8.0, left: 4.0, right: 4.0),
                            child: Row(
                              children: [
                                wooComApihandler.enginneringList[index].price !=
                                        ''
                                    ? double.parse(wooComApihandler
                                                .enginneringList[index].price) <
                                            double.parse(wooComApihandler
                                                .enginneringList[index]
                                                .regularPrice)
                                        ? Text(
                                            "${middleWare.strRupeeCurrency} ${wooComApihandler.enginneringList[index].regularPrice}",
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
                                  "${middleWare.strRupeeCurrency} ${wooComApihandler.enginneringList[index].price}",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: middleWare.customTextStyle(
                                      14.00, Colors.black, 'Roboto', true),
                                ),
                              ],
                            ),
                          ),
                          //putRatingsValue("4.0"),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 10.0, left: 4.0, right: 4.0),
                              child: InkWell(
                                onTap: () async {
                                  try {
                                    Navigator.pushNamed(
                                        context, RoutePaths.AddToCart,
                                        arguments: addCartArguments(
                                            productList: wooComApihandler
                                                .enginneringList[index]));
                                    /*if (!homeBooksViewModel.userLogin) {
                                      Navigator.pushNamed(
                                          context, RoutePaths.Login);
                                    } else {
                                      if (newArrival.libraryStatus) {
                                        Navigator.pushNamed(
                                                context,
                                                RoutePaths
                                                    .MyPublisherBookViewPage,
                                                arguments:
                                                    PublisherBookArguments(
                                                        bookSubjectCode:
                                                            newArrival.code,
                                                        bookName:
                                                            newArrival.name,
                                                        rootBookID:
                                                            newArrival.id))
                                            .then((value) async {
                                          _getRefresh();
                                        });
                                      } else {
                                        try {
                                          if (dataConnectionStatus ==
                                              DataConnectionStatus.connected) {
                                            if (middleWare.validString(
                                                        newArrival.price
                                                            .toString()) ==
                                                    '0' &&
                                                middleWare.validString(
                                                        newArrival.crossPrice
                                                            .toString()) ==
                                                    '0') {
                                              FocusScope.of(context).unfocus();
                                              var status =
                                                  await homeBooksViewModel
                                                      .addToCart(middleWare
                                                          .validString(
                                                              newArrival.id));
                                              if (status
                                                  .toLowerCase()
                                                  .contains("success")) {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    "Successfully added to My Books");
                                              } else {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    status);
                                              }
                                            } else {
                                              showBottomSheetForBuyNowNewArrival(
                                                  newArrival,
                                                  middleWare,
                                                  homeBooksViewModel,
                                                  context,
                                                  dataConnectionStatus,
                                                  middleWare.validString(
                                                      newArrival.id));
                                            }
                                          } else {
                                            showOfflineSnackBarUsingScaffoldKey(
                                                context, scaffoldKey);
                                          }
                                        } catch (e) {
                                          print(e);
                                        }
                                      }
                                    }*/
                                  } catch (e) {
                                    print(e);
                                  }
                                },
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3.0),
                                      color: buttoncolor),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Center(
                                        child: Text("Add to cart",
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold))
                                        /*!newArrival.isBuyNowProcess
                                          ? Text(
                                              newArrival.libraryStatus
                                                  ? "Read Book".toUpperCase()
                                                  : "Buy Now".toUpperCase(),
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.white),
                                            )
                                          : Container(
                                              width: 15,
                                              height: 15,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.7,
                                                valueColor:
                                                    new AlwaysStoppedAnimation<
                                                        Color>(Colors.white),
                                              ),
                                            ),*/
                                        ),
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
          ),
          double.parse(wooComApihandler.enginneringList[index].price) <
                  double.parse(
                      wooComApihandler.enginneringList[index].regularPrice)
              ? Positioned(
                  top: 137,
                  left: 14,
                  child: getdiscountvalue(
                      100 *
                          (double.parse(wooComApihandler
                                  .enginneringList[index].regularPrice) -
                              double.parse(wooComApihandler
                                  .enginneringList[index].price)) /
                          double.parse(wooComApihandler
                              .enginneringList[index].regularPrice),
                      wooComApihandler.enginneringList[index].onSale == true
                          ? 'New'
                          : ''),
                )
              : SizedBox()
        ],
      ),
    );
  }

  Column getManagementList(wooComApiHandler model) {
    try {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          getLabels("Management", () {
            try {
              if (dataConnectionStatus == DataConnectionStatus.connected) {
                Navigator.pushNamed(context, RoutePaths.MoreBookView,
                    arguments: SeeMoreArguments(
                      title: "Management",
                      list1: wooComApihandler.ManagementList,
                    )).then((value) async {
                  _getRefresh();
                });
              } else {
                showOfflineSnackBarUsingScaffoldKey(context, scaffoldKey);
              }
            } catch (e) {
              print(e);
            }
          }),
          Container(
            width: _width,
            height: 350.0,
            padding: EdgeInsets.fromLTRB(
                0.0, middleWare.minimumPadding, 0.0, middleWare.minimumPadding),
            child: wooComApihandler.ManagementList.length > 0
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: wooComApihandler.ManagementList.length,
                    physics: BouncingScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) =>
                        newManagementListview(model, index))
                : showShimmerLoader(),
          ),
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  newManagementListview(wooComApiHandler model, int index) {
    return Padding(
      padding: EdgeInsets.only(left: index == 0 ? 8.0 : 0.0),
      child: Stack(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                wooComApihandler.getBookDetail(
                    wooComApihandler.ManagementList[index], context);
              },
              child: Padding(
                padding: EdgeInsets.only(
                  left: middleWare.minimumPadding,
                  right: middleWare.minimumPadding,
                ),
                child: Card(
                  elevation: 5,
                  child: Container(
                    decoration: BoxDecoration(
                        //color: Colors.red,
                        //border: Border.all(color: Colors.grey.withOpacity(0.5))
                        ),
                    width: MediaQuery.of(context).size.width * 0.44,
                    child: Padding(
                      padding: EdgeInsets.all(middleWare.minimumPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Hero(
                              tag: wooComApihandler.ManagementList[index].id,
                              child: wooComApihandler.ManagementList[index]
                                              .images.length >
                                          0 &&
                                      middleWare
                                          .validString(wooComApihandler
                                              .ManagementList[index]
                                              .images[0]
                                              .src)
                                          .isNotEmpty
                                  ? Container(
                                      height: 150,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                          image: DecorationImage(
                                              image: NetworkImage(middleWare
                                                  .validString(wooComApihandler
                                                      .ManagementList[index]
                                                      .images[0]
                                                      .src)),
                                              fit: BoxFit.fill)),
                                    )
                                  : Container(
                                      height: 150,
                                      width: double.infinity,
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
                                    )),
                          middleWare.putSizedBoxHeight(5),
                          getItemTitle(middleWare.validString(
                              wooComApihandler.ManagementList[index].name)),
                          getItemCollegeName(middleWare.validString(
                              wooComApihandler.Mauthornames[index])),
//                           wooComApihandler.Muploadtype[index] == ""
//                               ? getItemCollegeName("Paperback")
//                               : getItemCollegeName("eBook"),
                          /*Row(
                            children: [
                              double.parse(model.wooComapihandler
                                          .ManagementList[index].price) <
                                      double.parse(model.wooComapihandler
                                          .ManagementList[index].regularPrice)
                                  ? Container(
                                      padding: const EdgeInsets.only(
                                          top: 6.0, left: 4.0, right: 4.0),
                                      child: Text(
                                        middleWare.strRupeeCurrency +
                                            middleWare.validString(model
                                                .wooComapihandler
                                                .ManagementList[index]
                                                .regularPrice),
                                        style: TextStyle(
                                            fontSize: 10,
                                            decoration:
                                                TextDecoration.lineThrough,
                                            color: Colors.grey),
                                      ),
                                    )
                                  : Text(""),
                              getItemCollegeName(middleWare.strRupeeCurrency +
                                  middleWare.validString(model.wooComapihandler
                                      .ManagementList[index].price)),
                            ],
                          ),*/
                          Padding(
                            padding: const EdgeInsets.only(
                                top: 8.0, left: 4.0, right: 4.0),
                            child: Row(
                              children: [
                                wooComApihandler.ManagementList[index].price !=
                                        ''
                                    ? double.parse(wooComApihandler
                                                .ManagementList[index].price) <
                                            double.parse(wooComApihandler
                                                .ManagementList[index]
                                                .regularPrice)
                                        ? Text(
                                            "${middleWare.strRupeeCurrency} ${wooComApihandler.ManagementList[index].regularPrice}",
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
                                  "${middleWare.strRupeeCurrency} ${wooComApihandler.ManagementList[index].price}",
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.left,
                                  style: middleWare.customTextStyle(
                                      14.00, Colors.black, 'Roboto', true),
                                ),
                              ],
                            ),
                          ),
                          // putRatingsValue("4.0"),
                          Padding(
                              padding: const EdgeInsets.only(
                                  top: 10.0, left: 4.0, right: 4.0),
                              child: InkWell(
                                onTap: () async {
                                  try {
                                    Navigator.pushNamed(
                                        context, RoutePaths.AddToCart,
                                        arguments: addCartArguments(
                                            productList: wooComApihandler
                                                .ManagementList[index]));
                                    /*if (!homeBooksViewModel.userLogin) {
                                      Navigator.pushNamed(
                                          context, RoutePaths.Login);
                                    } else {
                                      if (newArrival.libraryStatus) {
                                        Navigator.pushNamed(
                                                context,
                                                RoutePaths
                                                    .MyPublisherBookViewPage,
                                                arguments:
                                                    PublisherBookArguments(
                                                        bookSubjectCode:
                                                            newArrival.code,
                                                        bookName:
                                                            newArrival.name,
                                                        rootBookID:
                                                            newArrival.id))
                                            .then((value) async {
                                          _getRefresh();
                                        });
                                      } else {
                                        try {
                                          if (dataConnectionStatus ==
                                              DataConnectionStatus.connected) {
                                            if (middleWare.validString(
                                                        newArrival.price
                                                            .toString()) ==
                                                    '0' &&
                                                middleWare.validString(
                                                        newArrival.crossPrice
                                                            .toString()) ==
                                                    '0') {
                                              FocusScope.of(context).unfocus();
                                              var status =
                                                  await homeBooksViewModel
                                                      .addToCart(middleWare
                                                          .validString(
                                                              newArrival.id));
                                              if (status
                                                  .toLowerCase()
                                                  .contains("success")) {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    "Successfully added to My Books");
                                              } else {
                                                showBottomSheetForBuyStatusNewArrival(
                                                    newArrival,
                                                    context,
                                                    status);
                                              }
                                            } else {
                                              showBottomSheetForBuyNowNewArrival(
                                                  newArrival,
                                                  middleWare,
                                                  homeBooksViewModel,
                                                  context,
                                                  dataConnectionStatus,
                                                  middleWare.validString(
                                                      newArrival.id));
                                            }
                                          } else {
                                            showOfflineSnackBarUsingScaffoldKey(
                                                context, scaffoldKey);
                                          }
                                        } catch (e) {
                                          print(e);
                                        }
                                      }
                                    }*/
                                  } catch (e) {
                                    print(e);
                                  }
                                },
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3.0),
                                      color: buttoncolor),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Center(
                                        child: Text("Add to cart",
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold))
                                        /*!newArrival.isBuyNowProcess
                                          ? Text(
                                              newArrival.libraryStatus
                                                  ? "Read Book".toUpperCase()
                                                  : "Buy Now".toUpperCase(),
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.white),
                                            )
                                          : Container(
                                              width: 15,
                                              height: 15,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.7,
                                                valueColor:
                                                    new AlwaysStoppedAnimation<
                                                        Color>(Colors.white),
                                              ),
                                            ),*/
                                        ),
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
          ),
          double.parse(wooComApihandler.ManagementList[index].price) <
                  double.parse(
                      wooComApihandler.ManagementList[index].regularPrice)
              ? Positioned(
                  top: 137,
                  left: 14,
                  child: getdiscountvalue(
                      100 *
                          (double.parse(wooComApihandler
                                  .ManagementList[index].regularPrice) -
                              double.parse(wooComApihandler
                                  .ManagementList[index].price)) /
                          double.parse(wooComApihandler
                              .ManagementList[index].regularPrice),
                      wooComApihandler.ManagementList[index].onSale == true
                          ? 'New'
                          : ''),
                )
              : SizedBox()
        ],
      ),
    );
  }

  Container getItemTitle(String strTitle) {
    try {
      return Container(
        height: 45,
        padding: const EdgeInsets.only(top: 8.0, left: 4.0, right: 4.0),
        child: Text(
          "$strTitle",
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.start,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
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
        padding: const EdgeInsets.only(top: 6.0, left: 4.0, right: 4.0),
        child: Text(
          "$strCollegeName",
          maxLines: 1,
          textAlign: TextAlign.start,
          overflow: TextOverflow.ellipsis,
          style:
              TextStyle(fontSize: 11.1, color: Colors.black87.withOpacity(0.8)),
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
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

  Container getItemPrice(String strPrice, String strDiscountPrice) {
    try {
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding * 1.5,
        ),
        child: Column(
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
            Text(
              "$strDiscountPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: middleWare.customTextStyle(
                  14.00, Color(0xffe61415), 'Roboto', true),
            ),
          ],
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

// void _showPopupMessage(BuildContext context) {
//   showDialog(
//     context: context,
//     builder: (BuildContext context) {
//       return AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(15.0),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               'Hello due to Diwali, any orders placed on or after 30th Oct, will be couriered on 4th Nov. Orders will be processed in sequential order. Only Prepaid Orders Accepted for this period.',
//               style: TextStyle(fontSize: 19),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop(); // Close the popup
//               },
//               child: const Text('Close'),
//             ),
//           ],
//         ),
//       );
//     },
//   );
// }
void _showPopupMessage(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true, // Close when tapping outside the box
    barrierLabel: 'Popup Dialog',
    barrierColor: Colors.black54, // Background color for dim effect
    transitionDuration: Duration(milliseconds: 0), // No fade-in transition
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: Stack(
          children: [
            Material(
              color: Colors.transparent,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Hello due to Diwali, any orders placed on or after 30th Oct, will be couriered on 4th Nov. Orders will be processed in sequential order. Only Prepaid Orders Accepted for this period.',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.black, // Simple black text
                      ),
                      textAlign: TextAlign.center,
                      softWrap: true,
                      overflow: TextOverflow.clip,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 5,
              right: 5,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop(); // Close the popup
                },
                child: const Icon(
                  Icons.close,
                  size: 24,
                  color: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}


class CurvePainter extends CustomPainter {
  final double value;

  CurvePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final white = Paint()..color = Colors.white.withAlpha(60);
    final path = Path();

    final y1 = sin(value);
    final y2 = sin(value + pi / 2);
    final y3 = sin(value + pi);

    final startPointY = size.height * (0.5 + 0.4 * y1);
    final controlPointY = size.height * (0.5 + 0.4 * y2);
    final endPointY = size.height * (0.5 + 0.4 * y3);

    path.moveTo(size.width * 0, startPointY);
    path.quadraticBezierTo(
        size.width * 0.5, controlPointY, size.width, endPointY);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, white);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}

class _SliverAppBarCategoryDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _SliverAppBarCategoryDelegate({
    @required this.minHeight,
    @required this.maxHeight,
    @required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => max(maxHeight, minHeight);

  // 2
  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  // 3
  @override
  bool shouldRebuild(_SliverAppBarCategoryDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

class CategoryArguments {
  int categoryId;
  String displayName;
  CategoryArguments({this.categoryId, this.displayName});
}
