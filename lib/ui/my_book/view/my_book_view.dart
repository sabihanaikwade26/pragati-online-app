import 'dart:async';

//import 'package:cached_network_image/cached_network_image.dart';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/services/storage/storage_utils.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/my_book/model/common_library_book_model.dart';
import 'package:ulektz/ui/my_book/model/get_my_book_model.dart';
import 'package:ulektz/ui/my_book/view_model/my_book_view_model.dart';
import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import '../../../wooComm_ApiHandler/wooComApiHandler.dart';
import '../../base_widget.dart';
import 'my_publisher_book_view.dart';
import 'my_sub_book_view.dart';

class MyBookView extends StatefulWidget {
  final bool isBackArrow;

  MyBookView({this.isBackArrow});

  @override
  _MyBookViewState createState() => _MyBookViewState();
}

class _MyBookViewState extends State<MyBookView> {
  MyBookViewModel myBookViewModel;
  DataConnectionStatus dataConnectionStatus;
  bool openBookFirstTime = true;
  wooComApiHandler wooComApiHandle=wooComApiHandler();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Colors.black,
          //change your color here
        ),
        elevation: 1,
       leading:widget.isBackArrow?InkWell(
         onTap: (){
           Navigator.pop(context);
         },
           child: Icon(Icons.arrow_back_ios_outlined,size: 25)):null,
        automaticallyImplyLeading: widget.isBackArrow,
        title: Text("My eBooks",
            style: TextStyle(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.black
                    : Colors.white)),
        actions: <Widget>[
          Padding(
            padding: EdgeInsets.only(
                right: 10.0, bottom: 8.0, top: 8.0, left: 10.0),
            child: InkWell(
              borderRadius: BorderRadius.circular(50),
              onTap: () {
                if (myBookViewModel.commonBookInfo.isNotEmpty) {
                  showSearch(
                      context: context,
                      delegate:
                          MyBooksSearch(myBookViewModel.commonBookInfo));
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
      body: BaseWidgetWithNetworkConnectivity<MyBookViewModel>(
          model: MyBookViewModel(
              ulektzApis: Provider.of(context, listen: false),
              apiHandler: Provider.of(context, listen: false)),
          onModelReady: (model) async {
            await DataBaseHelper().cleanDatabase();
            openBookFirstTime = await PreferenceHelper.getBool(
                PreferenceConst.openBookFirstTime);
            showLog("PPPPP$openBookFirstTime");
            await model.getMyBookDetail(context);
            return true;
          },
          isOffline: true,
          builder: (context, model, child) {
            myBookViewModel = model;
            return
            model.state == ViewState.BUSY
                ?showShimmerLoader()
                : IndexedStack(
                    index: dataConnectionStatus == DataConnectionStatus.connected
                            ? 0
                            : !openBookFirstTime
                                ? 0
                                : 1,
                    children: [
                      Container(
                        color: Theme.of(context).backgroundColor,
                        child: Container(
                            color: lightBackgroundColor,
                            //   Theme.of(context).dividerColor,
                            child:
                                _bookListView(model, model.commonBookInfo,wooComApiHandle)
                        ),
                      ),
                      NoInternetView(
                        onTap: () {
                          if (Provider.of<DataConnectionStatus>(context,
                                  listen: false) ==
                              DataConnectionStatus.connected) {
                            model.getMyBookDetail(context);
                          } else {
                            showSnackBar(context,
                                content: Text("You are Offline"));
                          }
                        },
                      ),
                    ],
                  );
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
                                      height: 15,
                                    ),
                                    Container(
                                      alignment: Alignment.topLeft,
                                      width: 130.0,
                                      height: 10,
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
                                      width: 100.0,
                                      height: 30,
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
  _bookListView(MyBookViewModel model, List<CommonBookInfo> bookInfo, wooComApiHandler wooComApiHandle) {
    return Padding(
      padding: const EdgeInsets.only(top: 10.0),
      child: bookInfo.isNotEmpty
          ? Container(
              //color: Theme.of(context).backgroundColor,
              child: AnimationLimiter(
                child: ListView.builder(
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  physics: const ClampingScrollPhysics(),
                  itemCount: bookInfo.length,
                  itemBuilder: (context, index) =>
                      AnimationConfiguration.staggeredList(
                    position: index,
                    duration: Duration(milliseconds: 400),
                    child: FlipAnimation(
                      child: FadeInAnimation(
                          child: Column(
                        children: [
                          _bookItemView(bookInfo[index], context,wooComApiHandle),
                          SizedBox(
                            height: 10,
                          )
                        ],
                      )),
                    ),
                  ),
                ),
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 26.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Image.asset(
                      'assets/images/cart_empty_icon.png',
                      fit: BoxFit.fitHeight,
                      height: 163,
                    ),
                    Text(
                      "My Books is empty",
                      style: TextStyle(
                          fontSize: 17.6,
                          fontWeight: FontWeight.w300,
                          color: Colors.black.withOpacity(0.45)),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}

_bookItemView(CommonBookInfo bookInfo, BuildContext context, wooComApiHandler wooComApiHandle) {
  return Card(
    elevation: 5,
    child: Container(
      decoration: BoxDecoration(
        border: Border.all(width: 0.5, color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Material(
            color: Colors.transparent,
            child: InkWell(
              splashColor: Colors.grey.withOpacity(0.4),
              onTap: () async {
                if(bookInfo.setBookLibraryType.toLowerCase() == "completed"){

                  bookInfo.lifetimeValidity.contains('0') && bookInfo.buyAgain.contains('true')?

                  await wooComApiHandle.customaddToMyCart(itemId: bookInfo.bookId,
                      quantity: "1",
                      uploadtype: 'ebook').then((value) =>Navigator.pushNamed(
                      context, RoutePaths.PaymentCheckout))
                //  Navigator.pushNamed(context, RoutePaths.Home,)
                      :
                  Navigator.pushNamed(context, RoutePaths.MySubBookViewPage,
                      arguments: SubBookArguments(
                          bookSubjectCode: bookInfo.contentCode,
                          bookName: bookInfo.name,
                          rootBookID: bookInfo.id));


                  // Navigator.pushNamed(context, RoutePaths.MySubBookViewPage,
                  //     arguments: SubBookArguments(
                  //         bookSubjectCode: bookInfo.contentCode,
                  //         bookName: bookInfo.name,
                  //         rootBookID: bookInfo.id));
                }
              },
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 16.0, bottom: 12.0, top: 12.0, right: 10.0),
                child: Row(
                 // mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.start,
                //  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Stack(
                      clipBehavior: Clip.hardEdge, children: <Widget>[
                        bookInfo.imagePath.isNotEmpty
                            ?
                        Container(
                                child: Image.network(
                                    validString(bookInfo.imagePath),),
                                height: 150,
                                width: 100,
                         // color: Colors.orange,
                              )
                            : Container(
                                height: 150,
                                child: Icon(Icons.book),
                              ),

                        /*CachedNetworkImage(
                                imageUrl: "${validString(bookInfo.imagePath)}",
                                height: 100,
                                placeholder: (context, url) => Container(
                                  height: 100,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                          color: Colors.grey.withOpacity(0.4))),
                                  child: Icon(
                                    Icons.image,
                                    color: Colors.grey.withOpacity(0.3),
                                    size: 60,
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  height: 100,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                          color: Colors.grey.withOpacity(0.4))),
                                  child: Icon(
                                    Icons.image,
                                    color: Colors.grey.withOpacity(0.3),
                                    size: 60,
                                  ),
                                ),
                                fit: BoxFit.fitHeight,
                              ),*/
                        ///changes expry tag
                      /*  Positioned(
                            top: 11.0,
                            left: -25,
                            child: RotationTransition(
                                turns: AlwaysStoppedAnimation(-51 / 360),
                                child:
                                bookInfo.expiryStatus == 1
                                    ?
                                Container(
                                        alignment: Alignment.centerRight,
                                        margin: EdgeInsets.all(2.0),
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 20.0, vertical: 3.0),
                                        color: Colors.yellow.withOpacity(0.9),
                                        child: Text(
                                          'Expired',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 11.0),
                                        ))
                                    : Container())),*/
                      ],
                    ),
                    _bookDetailView(bookInfo, context,wooComApiHandle),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

_bookDetailView(CommonBookInfo bookInfo, BuildContext context, wooComApiHandler wooComApiHandle) {
  return Flexible(
    fit: FlexFit.tight,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
       mainAxisAlignment: MainAxisAlignment.center,
      //mainAxisSize: MainAxisSize.max,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: 8.0, left: 12.0, top: 3),
          child: Container(
            child: Opacity(
              opacity: 0.85,
              child: Text(bookInfo.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      //color: Colors.black.withOpacity(0.75),
                      fontWeight: FontWeight.w500,
                      fontSize: 14.0)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0, left: 12.0),
          child: Opacity(
            opacity: 0.7,
            child: Text(bookInfo.institutionName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    //color: Colors.black38.withOpacity(0.5),
                    fontWeight: FontWeight.w500,
                    fontSize: 13.0)),
          ),
        ),
        // Padding(
        //   padding: const EdgeInsets.only(top: 4.0, left: 12.0),
        //   child: Image.asset(
        //     bookInfo.fileType.contains('PDF')
        //         ? 'assets/images/pdf_icon.png'
        //         : 'assets/images/epub_icon.png',
        //     height: 20.0,
        //     fit: BoxFit.fitHeight,
        //   ),
        // ),
        ///author
        Padding(
          padding: const EdgeInsets.only(top: 8.0, left: 12.0),
          child: RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            text: TextSpan(
                text: 'Author : ',
                style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.black38.withOpacity(0.7)
                        : Colors.white.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.0),
                children: <TextSpan>[
                  TextSpan(
                      text: bookInfo.authorName,
                      style: TextStyle(
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? Colors.black38.withOpacity(0.5)
                                  : Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.w500,
                          fontSize: 13.0)),
                ]),
          ),
        ),
        bookInfo.lifetimeValidity.contains('0') && bookInfo.expiresMsg.isNotEmpty  && bookInfo.setBookLibraryType.toLowerCase() == "completed"?
        Padding(
          padding: const EdgeInsets.only(top: 8.0, left: 12.0),
          child: Opacity(
            opacity: 0.7,
            child: Text('${bookInfo.buyAgain.contains("true")?'Expired on':'Expires'} ${bookInfo.expiresMsg}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                    fontSize: 13.0)),
          ),
        ):SizedBox(),

        ///lifetimeValidity
        // Padding(
        //   padding: const EdgeInsets.only(top: 8.0, left: 12.0),
        //   child: Opacity(
        //     opacity: 0.7,
        //     child: Text('lifetimeValidity:${bookInfo.lifetimeValidity}',
        //         maxLines: 1,
        //         overflow: TextOverflow.ellipsis,
        //         style: TextStyle(
        //           //color: Colors.black38.withOpacity(0.5),
        //             fontWeight: FontWeight.w500,
        //             fontSize: 13.0)),
        //   ),
        // ),

        ///buyAgain status
        // Padding(
        //   padding: const EdgeInsets.only(top: 8.0, left: 12.0),
        //   child: Opacity(
        //     opacity: 0.7,
        //     child: Text('buyAgain status:${bookInfo.buyAgain}',
        //         maxLines: 1,
        //         overflow: TextOverflow.ellipsis,
        //         style: TextStyle(
        //           //color: Colors.black38.withOpacity(0.5),
        //             fontWeight: FontWeight.w500,
        //             fontSize: 13.0)),
        //   ),
        // ),


        // Padding(
        //   padding: const EdgeInsets.only(top: 8.0, left: 12.0),
        //   child: Opacity(
        //     opacity: 0.7,
        //     child: Text('buyAgain status:${bookInfo.buyAgain}',
        //         maxLines: 1,
        //         overflow: TextOverflow.ellipsis,
        //         style: TextStyle(
        //           //color: Colors.black38.withOpacity(0.5),
        //             fontWeight: FontWeight.w500,
        //             fontSize: 13.0)),
        //   ),
        // ),
        ///changes
        // Padding(
        //   padding: const EdgeInsets.only(top: 8.0, left: 12.0),
        //   child: Opacity(
        //     opacity: 0.7,
        //     child: Text(bookInfo.bookType,
        //         maxLines: 1,
        //         overflow: TextOverflow.ellipsis,
        //         style: TextStyle(
        //             //color: Colors.black38.withOpacity(0.5),
        //             fontWeight: FontWeight.w500,
        //             fontSize: 13.0)),
        //   ),
        // ),
        Padding(
          padding: const EdgeInsets.only(top: 10.0, left: 12.0),
          child: ElevatedButton(
            onPressed: () async {
              /*if ((bookInfo.setBookCategoryCount > 1 &&
                !bookInfo.setBookLibraryType.contains('Personal') &&
                !bookInfo.bookType.contains("ELibrary"))) {*/
              if(bookInfo.setBookLibraryType.toLowerCase() == "completed"){
                bookInfo.lifetimeValidity.contains('0') && bookInfo.buyAgain.contains('true') ?
                await wooComApiHandle.customaddToMyCart(itemId: bookInfo.bookId,
                    quantity: "1",
                    uploadtype: 'ebook').then((value) =>     Navigator.pushNamed(
                    context, RoutePaths.PaymentCheckout))
             //   Navigator.pushNamed(context, RoutePaths.Home,)
                    :
                Navigator.pushNamed(context, RoutePaths.MySubBookViewPage,
                    arguments: SubBookArguments(
                        bookSubjectCode: bookInfo.contentCode,
                        bookName: bookInfo.name,
                        rootBookID: bookInfo.id));
              }
              /*} else if (bookInfo.expiryStatus == 0) {
              Navigator.pushNamed(context, RoutePaths.MyPublisherBookViewPage,
                  arguments: PublisherBookArguments(
                      bookSubjectCode: bookInfo.contentCode,
                      bookName: bookInfo.name,
                      rootBookID: bookInfo.id));
            }*/
            },
            child: Text(
                bookInfo.setBookLibraryType.toLowerCase() == "completed"
                    ?bookInfo.lifetimeValidity.contains('0') && bookInfo.buyAgain.contains('true')?"Buy Again":"open"
                    : bookInfo.setBookLibraryType,
            style: TextStyle(color:bookInfo.lifetimeValidity.contains('0')&&bookInfo.setBookLibraryType.toLowerCase() == "completed" &&bookInfo.buyAgain.contains('true')?Colors.orange: Colors.white ),
            ),
            style: ElevatedButton.styleFrom(
               side:BorderSide(width: 1.0, color: Colors.orange),
                primary:bookInfo.lifetimeValidity.contains('0')&&bookInfo.setBookLibraryType.toLowerCase() == "completed" && bookInfo.buyAgain.contains('true')?Colors.white: Colors.orange
            ),
          ),
        ),
      ],
    ),
  );
}

class MyBooksSearch extends SearchDelegate<String> {
  StreamController _bookStreamController =
      StreamController<List<CommonBookInfo>>.broadcast();

  List<CommonBookInfo> bookList;
  wooComApiHandler wooComApiHandle=wooComApiHandler();

  MyBooksSearch([this.bookList])
      : super(
          searchFieldLabel: "Search",
          //searchFieldStyle: TextStyle(color: Colors.black),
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
          StreamBuilder<List<CommonBookInfo>>(
            stream: _bookStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<CommonBookInfo> results = snapShot.data
                    .where((book) => book.name.toLowerCase().contains(query.toLowerCase()))
                    .toList();
                return _skillList(results);
              } else {
                if (bookList.isNotEmpty) {
                  final List<CommonBookInfo> results = bookList
                      .where((book) => book.name.toLowerCase().contains(query.toLowerCase()))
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
          StreamBuilder<List<CommonBookInfo>>(
            stream: _bookStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<CommonBookInfo> results = snapShot.data
                    .where((book) => book.name.toLowerCase().contains(query.toLowerCase()))
                    .toList();
                return _skillList(results);
              } else {
                if (bookList.isNotEmpty) {
                  final List<CommonBookInfo> results = bookList
                      .where((book) => book.name.toLowerCase().contains(query.toLowerCase()))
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

  _skillList(List<CommonBookInfo> results) {
    return ListView.builder(
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      itemCount: results.length,
      itemBuilder: (context, index) {
        return _bookItemView(results[index], context,wooComApiHandle);
      },
    );
  }
}
