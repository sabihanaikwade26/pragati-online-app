import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/AddTo_Cart/View/AddToCart_ButtonView.dart';
import 'package:ulektz/ui/home_books/view_model/home_books_view_model.dart';
import 'package:ulektz/ui/home_search/model/book_search_keys_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/labeled_radio_button.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/product_category.dart';
import 'package:woocommerce/models/products.dart';

import '../../base_widget.dart';

class SearchBooks extends StatefulWidget {
  final SearchArguments arguments;
  SearchBooks({this.arguments});

  @override
  State<SearchBooks> createState() => _SearchBooksState();
}

class _SearchBooksState extends State<SearchBooks> {
  List<Map> bookSortByHashMap = [
    {
      'name': 'Relevance',
      'id': 'relevance',
    },
    {
      'name': 'Sort by Popularity',
      'id': 'popularity',
    },
    {
      'name': 'Price low to high',
      'id': 'asc',
    },
    {
      'name': 'Price high to low',
      'id': 'desc',
    }
  ];

  String choice;
  TextEditingController _queryTextController = TextEditingController();
  WooProduct globalTopSelling;
  int currentPage = 1;
  HomeBooksViewModel homeBooksViewModel = HomeBooksViewModel();
  MiddleWare middleWare = MiddleWare();
  ScrollController scrollController = new ScrollController();

  var text = '';
  var query = '';
  List<WooProduct> _searchBooksListResult = [];

  wooComApiHandler wooComApihandler = wooComApiHandler();

  // onSearchTextChanged(String query) async {
  //   try {
  //     _searchBooksListResult = wooComApihandler.products1;
  //     _searchBooksListResult.clear();
  //
  //     this.query = query;
  //     print(query);
  //
  //     wooComApihandler.getProductsview(context, query);
  //     wooComApihandler.products1.forEach((product) {
  //       if (product.name.toLowerCase().contains(query.toLowerCase()))
  //         _searchBooksListResult.clear();
  //       _searchBooksListResult.add(product);
  //       print(product);
  //       print(_searchBooksListResult);
  //       return _searchBooksListResult;
  //     });
  //   } catch (e) {
  //     print(e);
  //   }
  // }
@override
  void initState() {
    // TODO: implement initState
    super.initState();
    _queryTextController.text = widget.arguments.query;
    print("text of ${_queryTextController.text}");
  }

  @override
  void dispose() {
    _queryTextController.dispose();
    super.dispose();
  }

  String _selectedGender = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 1,
          leading: InkWell(
              onTap: () {
                Navigator.pop(context, true);
              },
              child:Icon(Icons.arrow_back_ios_outlined,size: 25,)),
          automaticallyImplyLeading: true,
          title: TextFormField(
            controller: _queryTextController,
            style: TextStyle(fontSize: 20),
            onChanged: (value) {},
            decoration:
                InputDecoration(border: InputBorder.none, hintText: 'Search'),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.filter_alt_outlined),
              onPressed: () async {
                //wooComApihandler.getfilterProducts( 'Maths','1954' , bookSortByHashMap.toString(), '100', '500');

                showBottomSheetForGetSortByKey(globalTopSelling);
              },
            ),

            IconButton(
              icon: Icon(Icons.search),
              onPressed: () async {
                print('stte1${_queryTextController.text}');
if(_queryTextController.text.isNotEmpty){
  print("true");
  _searchBooksListResult = await wooComApihandler
      .getProductsview(_queryTextController.text);
  setState(() {
    print('query${_queryTextController.text}');
    //_queryTextController.clear();
    _searchBooksListResult = wooComApihandler.products1;
    print("before");

    print("after");
    print('_searchBooksListResult$_searchBooksListResult');
  });
}else {
  print("false");
}

                // _searchBooksListResult = await wooComApihandler.getProductsview(
                //   context,
                //   _queryTextController.text,
                // );
              },
            )
            // : wooComApihandler.state == ViewState.BUSY
            //     ? Padding(
            //         padding: EdgeInsets.only(
            //             right: 10, top: 10, left: 10, bottom: 10),
            //         child: Container(
            //           height: 20,
            //           width: 20,
            //           margin: EdgeInsets.all(5),
            //           child: CircularProgressIndicator(
            //             strokeWidth: 2.0,
            //             valueColor: AlwaysStoppedAnimation(Colors.black),
            //           ),
            //         ),
            //       )
            //     : Container(),

            // : SizedBox(),
          ],
        ),
        body: BaseWidgetWithNetworkConnectivity<wooComApiHandler>(
            model: wooComApiHandler(),
            onModelReady: (model) async {
              _searchBooksListResult =
                  await model.getProductsview(_queryTextController.text);

              print('stte${wooComApihandler.state}');

              // widget.arguments.list1.isNotEmpty
              //     ? _searchBooksListResult = await widget.arguments.list1
              //     : _searchBooksListResult = await wooComApihandler.products1;
              // print('_searchBooksListResult');

              return true;
            },
            builder: (context, model, child) {
              wooComApihandler = model;
              return Container(
                  color: Theme.of(context).backgroundColor,
                  child: model.state == ViewState.BUSY
                      //&& customer.billing.phone != null
                      ? Container(
                          child: Center(child: showShimmerLoader()),
                        )
                      : Container(
                          color: Colors.white,

                          //Theme.of(context).dividerColor,
                          child: model.state == ViewState.IDLE
                              ? _searchBooksListResult.length > 0
                                  ? Stack(
                                      children: [
                                        bookitemview(
                                            context, _searchBooksListResult),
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
                                              width: 163,
                                              height: 163,
                                            ),
                                            Text(
                                              "No books found",
                                              style: TextStyle(
                                                  fontSize: 17.6,
                                                  fontWeight: FontWeight.w300,
                                                  color: Colors.black
                                                      .withOpacity(0.45)),
                                            )
                                          ],
                                        ),
                                      ),
                                    )
                              : Container(
                                  child: Center(child: showShimmerLoader()),
                                )));
            }));
  }

  showShimmerLoader() {
    return Padding(
      padding: const EdgeInsets.only(right: 10, left: 10, top: 10),
      child: Shimmer.fromColors(
        child: ListView.builder(
            itemCount: 4,
            itemBuilder: (context, index) {
              return Column(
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

  showBottomSheetForGetSortByKey(WooProduct model) async {
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      //isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter state) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              child: Padding(
                padding:
                    const EdgeInsets.only(top: 16.0, bottom: 16.0, left: 2.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      height: 0,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "Sort by",
                            style: TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 6,
                    ),
                    Container(
                        //color: Colors.red,
                        child: Column(
                      children: [
                        // ListTile(
                        //   leading: Radio<String>(
                        //     value: 'desc',
                        //     groupValue: _selectedGender,
                        //     onChanged: (value) {
                        //       setState(() {
                        //         setState(() async {
                        //           _selectedGender = value;
                        //
                        //           _searchBooksListResult =
                        //           await wooComApihandler.getfilterProducts(
                        //               _queryTextController.text,
                        //               value);
                        //           print(
                        //               '_searchBooksListResult ${_searchBooksListResult}');
                        //
                        //           Navigator.pop(context);
                        //         });
                        //       });
                        //     },
                        //   ),
                        //   title: const Text('Relevance'),
                        // ),
                        ListTile(
                          leading: Radio<String>(
                            value: 'popularity',
                            groupValue: _selectedGender,
                            onChanged: (value) async {
                              Navigator.pop(context);
                              var list = await wooComApihandler.getfilterProducts(
                                  _queryTextController.text, value);
                              setState(() {
                                _selectedGender = value;
                                _searchBooksListResult = list;
                              });
                            },
                          ),
                          title: const Text('Sort by Popularity'),
                        ),
                        ListTile(
                          leading: Radio<String>(
                            value: 'asc',
                            groupValue: _selectedGender,
                            onChanged: (value) async {
                              Navigator.pop(context);
                              var list =  await wooComApihandler.getfilterProducts(
                                  _queryTextController.text, value);
                              setState(() {
                                _selectedGender = value;
                                _searchBooksListResult = list;
                              });
                            },
                          ),
                          title: const Text('Price low to high'),
                        ),
                        ListTile(
                          leading: Radio<String>(
                            value: 'desc',
                            groupValue: _selectedGender,
                            onChanged: (value) async {
                              Navigator.pop(context);
                              var list = await wooComApihandler.getfilterProducts(
                                  _queryTextController.text, value);
                              setState(() {
                                _selectedGender = value;
                                _searchBooksListResult = list;
                              });
                            },
                          ),
                          title: const Text('Price high to low'),
                        ),
                      ],
                    )

                        // ListView.builder(
                        //   shrinkWrap: true,
                        //   itemCount: bookSortByHashMap.length,
                        //   scrollDirection: Axis.vertical,
                        //   itemBuilder: (BuildContext context, int index) {
                        //     return Column(
                        //       children: <Widget>[
                        //         LabeledRadio(
                        //           label: bookSortByHashMap[index]['name'],
                        //           padding:
                        //               const EdgeInsets.symmetric(horizontal: 5.0),
                        //           value: bookSortByHashMap[index]['id'],
                        //           groupValue: bookSortByHashMap[0]['id'],
                        //           onChanged: (String newValue) {
                        //             setState(() async {
                        //               bookSortByHashMap[index]['id'] = newValue;
                        //
                        //               _searchBooksListResult =
                        //                   await wooComApihandler
                        //                       .getfilterProducts(
                        //                           _queryTextController.text,
                        //                           bookSortByHashMap[index]['id']);
                        //               print(
                        //                   '_searchBooksListResult ${_searchBooksListResult}');
                        //
                        //               Navigator.pop(context);
                        //             });
                        //           },
                        //         ),
                        //       ],
                        //     );
                        //   },
                        // ),

                        // ListView.builder(
                        //   shrinkWrap: true,
                        //   itemCount:bookSortByHashMap.length,
                        //   scrollDirection: Axis.vertical,
                        //   itemBuilder: (BuildContext context, int index) {
                        //     return Column(
                        //       children: <Widget>[
                        //         LabeledRadio(
                        //           label: bookSortByHashMap[index]['name'],
                        //           padding:
                        //           const EdgeInsets.symmetric(horizontal: 5.0),
                        //           value: bookSortByHashMap[index]['id'],
                        //           groupValue:bookSortByHashMap[index]['id'],
                        //
                        //           onChanged: (dynamic newValue) {
                        //             setState(() {
                        //
                        //
                        //
                        //
                        //               sortByList.insert(0, globalTopSelling);
                        //               bookSortByHashMap[index]['id']=newValue;
                        //
                        //               wooComApihandler.getfilterProducts( _queryTextController.text,bookSortByHashMap[index]['id'],bookSortByHashMap[index]['id']);
                        //
                        //               //wooComApihandler.popularityProducts;
                        //
                        //               // sortByList.insert(
                        //               //     0,
                        //               //     WooProduct(
                        //               //         name: bookSortByHashMap[index]
                        //               //         ['name'],
                        //               //         id: bookSortByHashMap[index]
                        //               //         ['id'])
                        //               //          );
                        //
                        //             });
                        //           },
                        //         ),
                        //
                        //       ],
                        //     );
                        //   },
                        // ),
                        ),
                    // _divider(),
                    SizedBox(height: 11),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
    setState(() {});
  }
}

bookitemview(BuildContext context, List<WooProduct> model) {
  HomeBooksViewModel homeBooksViewModel = HomeBooksViewModel();
  MiddleWare middleWare = MiddleWare();

  Container getItemTitle(String strTitle) {
    try {
      return Container(
        height: 45.0,
        padding: const EdgeInsets.only(
          top: 8.0,
          left: 4.0,
          right: 4.0,
        ),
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

  return Container(
    color: Theme.of(context).backgroundColor,
    child: Stack(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 10.0,left: 8,right: 8),
          child: GridView.builder(
              shrinkWrap: true,
              physics: ClampingScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                mainAxisExtent: 300,
                crossAxisCount: 2,
                crossAxisSpacing: 5.0,
                mainAxisSpacing: 0.0,
              ),
              itemCount: model.length,
              itemBuilder: (BuildContext context, int index) {
                return Stack(
                  children: [
                    Container(
                      height: 290.0,
                      child: InkWell(
                        onTap: () {
                          homeBooksViewModel.getBookDetail(
                              model[index], context);
                        },
                        child: Card(
                          elevation: 5,
                          child: Container(
                            decoration: BoxDecoration(

                                // border: Border.all(color: Colors.grey.withOpacity(0.5)
                                ),
                            width: MediaQuery.of(context).size.width * 0.44,
                            child: Padding(
                              padding:
                                  EdgeInsets.all(middleWare.minimumPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  // PinchZoom(
                                  //   child: Image.network('https://placekitten.com/640/360'),
                                  //   resetDuration: const Duration(milliseconds: 100),
                                  //   maxScale: 2.5,
                                  //   onZoomStart: (){print('Start zooming');},
                                  //   onZoomEnd: (){print('Stop zooming');},
                                  // ),
                                  Hero(
                                      tag: model[index].id,
                                      child: model[index].images.length > 0 &&
                                              model[index]
                                                  .images[0]
                                                  .src
                                                  .isNotEmpty
                                          ? Container(
                                              height: 150,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                  image: DecorationImage(
                                                      image: NetworkImage(
                                                          middleWare
                                                              .validString(
                                                                  model[index]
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
                                              child: Image.asset('assets/images/pragati_empty_book.png',fit: BoxFit.fill,),
                                            )),
                                  SizedBox(
                                    height: 5,
                                  ),
                                  getItemCollegeName(middleWare.validString(
                                      model[index].categories[0].name.trim())),
                                  getItemTitle(middleWare
                                      .validString(model[index].name)),
                                  /*Row(
                            children: [
                              widget.arguments.list1[index].price!=''?
                              double.parse(widget.arguments.list1[index].price) <
                                  double.parse(widget.arguments.list1[index].regularPrice)
                                  ? Container(
                                padding: const EdgeInsets.only(
                                    top: 6.0, left: 4.0, right: 4.0),
                                child: Text(
                                  middleWare.strRupeeCurrency +
                                      middleWare.validString(widget.arguments.list1[index]
                                          .regularPrice),
                                  style: TextStyle(
                                      fontSize: 10,
                                      decoration:
                                      TextDecoration.lineThrough,
                                      color: Colors.grey),
                                ),
                              )
                                  : Text(""):Text(""),
                              widget.arguments.list1[index].price!=''?
                              getItemCollegeName(middleWare.strRupeeCurrency +
                                  middleWare.validString(widget.arguments.list1[index].price)):SizedBox(height: 0,width: 0,),
                            ],
                          ),*/
                                  // putRatingsValue("4.0"),
                                  Padding(
                                      padding: const EdgeInsets.only(
                                          top: 10.0, left: 4.0, right: 4.0),
                                      child: InkWell(
                                        onTap: () async {
                                          Navigator.pushNamed(
                                              context, RoutePaths.AddToCart,
                                              arguments: addCartArguments(
                                                  productList: model[index]));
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
                                              borderRadius:
                                                  BorderRadius.circular(3.0),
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
                    model[index].price != ''
                        ? double.parse(model[index].price) <
                                double.parse(model[index].regularPrice)
                            ? Positioned(
                                top: 138,
                                left: 9,
                                child: getdiscountvalue(
                                    100 *
                                        (double.parse(
                                                model[index].regularPrice) -
                                            double.parse(model[index].price)) /
                                        double.parse(model[index].regularPrice),
                                    model[index].onSale == true ? 'New' : ''),
                              )
                            : SizedBox()
                        : SizedBox()
                  ],
                );
              }),
        )
      ],
    ),
  );
}

class SearchArguments {
  String query;
  List<WooProduct> list1;

  SearchArguments({
    this.query,
    this.list1,
  });
}
