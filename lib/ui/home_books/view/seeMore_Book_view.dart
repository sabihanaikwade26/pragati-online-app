import 'dart:async';
import 'dart:ui';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/main.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/home_books/model/top_selling_model.dart';
import 'package:ulektz/ui/home_books/view_model/home_books_view_model.dart';
import 'package:ulektz/ui/home_books/view_model/top_selling_view_model.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/rating_Bar.dart';
import 'package:ulektz/wooComm_ApiHandler/wooComApiHandler.dart';
import 'package:woocommerce/models/products.dart';
import '../../AddTo_Cart/View/AddToCart_ButtonView.dart';

class MoreBookView extends StatefulWidget {
  final SeeMoreArguments arguments;
  MoreBookView({this.arguments});

  @override
  _MoreBookState createState() => _MoreBookState();
}

class _MoreBookState extends State<MoreBookView> with RouteAware {
  String _selectedFilterValue = '';

  // Group Value for Radio Button.
  int id = 1;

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
  TopSellingViewModel topSellingViewModel;
  MiddleWare middleWare = MiddleWare();
  int currentPage = 1;
  int categoryCurrentPage = 1;
  ScrollController scrollController = new ScrollController();
  var _isLoading = false;
  bool isEndOfThePage = false;
  DataConnectionStatus dataConnectionStatus;
  GlobalKey<ScaffoldState> scaffoldKey;
  Books globalTopSelling;
  bool isAppBarExpanded = false;
  List<Books> _searchBooksListResult = [];
  var category;

  bool isSearchBarActive = false;
  TextEditingController searchController = TextEditingController();
  wooComApiHandler wooComapihandler = wooComApiHandler();
  HomeBooksViewModel homeBooksViewModel = HomeBooksViewModel();
  int value1;
  Widget appBarTitle =
      Text("New Realease", style: TextStyle(color: Colors.black));
  List printtypelist = ['Print', 'eBooks', 'Both'];
  Icon leadingIcon = Icon(
    Icons.close,
    size: 23,
  );

  @override
  void didChangeDependencies() {
    try {
      super.didChangeDependencies();
      routeObserver.subscribe(this, ModalRoute.of(context));
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    try {
      super.initState();
      //wooComapihandler.getProducts();
      showLog("TopSellingView :: initState() 1");
      Future.delayed(Duration.zero, () {
        middleWare.hideKeyBoard(context);
        scrollListener();
        this.appBarTitle = Container(
          child: TextField(
            keyboardType: TextInputType.text,
            maxLines: 1,
            style: TextStyle(
                fontSize: 17.00,
                color: Colors.black,
                fontWeight: FontWeight.normal),
            controller: searchController,
            autofocus: true,
            cursorColor: Colors.black,
            decoration: InputDecoration(
                hintText: "Search...",
                hintStyle: TextStyle(
                    fontSize: 17.00,
                    color: middleWare.uiFordGrayColor,
                    fontWeight: FontWeight.normal),
                border: InputBorder.none),
            onChanged: onSearchTextChanged,
          ),
        );
      });
    } catch (e) {
      print(e);
    }
  }

  onSearchTextChanged(String text) async {
    try {
      _searchBooksListResult.clear();

      if (text.trim().isEmpty) {
        setState(() {});
        return;
      }

      topSellingViewModel.topSellingList.forEach((books) {
        if (books.name.toLowerCase().contains(text.toLowerCase()))
          _searchBooksListResult.add(books);
      });
      globalTopSelling = null;
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  @override
  void didPopNext() {
    try {
      // onResume
      topSellingViewModel.connectivityService.isCurrent = true;
      if (!topSellingViewModel.isLoaded &&
          Provider.of<DataConnectionStatus>(context, listen: false) ==
              DataConnectionStatus.connected) {
        //topSellingViewModel.getInitialNotes();
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Scaffold(
      key: scaffoldKey,
      appBar: isSearchBarActive
          ? AppBar(
              iconTheme: IconThemeData(color: Colors.black),
              titleSpacing: 2,
              leading: GestureDetector(
                onTap: () {
                  try {
                    {
                      isSearchBarActive = false;
                      searchController.clear();
                      onSearchTextChanged('');
                      setState(() {});
                    }
                  } catch (e) {
                    print(e);
                  }
                },
                //splashColor: Colors.grey.withOpacity(0.5),
                child: Padding(
                  padding: EdgeInsets.all(middleWare.minimumPadding * 1.8),
                  child: leadingIcon,
                ),
              ),
              backgroundColor: Colors.white,
              actions: [
                Padding(
                  padding: EdgeInsets.only(
                    right: 15.0,
                    bottom: 8.0,
                    top: 8.0,
                  ),
                )
              ],
            )
          : null,
      body: BaseWidgetWithNetworkConnectivity<TopSellingViewModel>(
        model: TopSellingViewModel(
          context: context,
          ulektzApis: Provider.of<UlektzApis>(context, listen: false),
          apiHandler: Provider.of<ApiHandler>(context, listen: false),
        ),
        onModelReady: (model) async {
          // await model.getInitialNotes();
          return true;
        },
        isOffline: true,
        builder: (context, model, child) {
          topSellingViewModel = model;
          return Container(
              color: Theme.of(context).backgroundColor,
              child: isSearchBarActive
                  ? _searchBooksListResult.length > 0 ||
                          middleWare
                              .validString(searchController.text)
                              .trim()
                              .isNotEmpty
                      ? _searchBooksListResult.length > 0
                          ? SingleChildScrollView(
                              child: Container(
                                margin: EdgeInsets.only(
                                  left: middleWare.minimumPadding,
                                  top: middleWare.minimumPadding * 2,
                                  right: middleWare.minimumPadding,
                                  bottom: middleWare.minimumPadding,
                                ),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: ClampingScrollPhysics(),
                                  itemCount: _searchBooksListResult.length,
                                  itemBuilder:
                                      (BuildContext context, int index) =>
                                          getProductGridList(index),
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
                                      width: 163,
                                      height: 163,
                                    ),
                                    Text(
                                      "No books found",
                                      style: TextStyle(
                                          fontSize: 17.6,
                                          fontWeight: FontWeight.w300,
                                          color:
                                              Colors.black.withOpacity(0.45)),
                                    )
                                  ],
                                ),
                              ),
                            )
                      : widget.arguments.list1.length > 0
                          ? SingleChildScrollView(
                              child: Container(
                                margin: EdgeInsets.only(
                                  left: middleWare.minimumPadding,
                                  top: middleWare.minimumPadding * 10,
                                  right: middleWare.minimumPadding,
                                  bottom: middleWare.minimumPadding * 2,
                                ),
                                child: GridView.builder(
                                    shrinkWrap: true,
                                    physics: ClampingScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      mainAxisExtent: 300,
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 5.0,
                                      mainAxisSpacing: 10.0,
                                    ),
                                    itemCount: widget.arguments.list1.length,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      return getProductGridList(index);
                                    }),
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
                                      width: 163,
                                      height: 163,
                                    ),
                                    Text(
                                      "No books found",
                                      style: TextStyle(
                                          fontSize: 17.6,
                                          fontWeight: FontWeight.w300,
                                          color:
                                              Colors.black.withOpacity(0.45)),
                                    )
                                  ],
                                ),
                              ),
                            )
                  : CustomScrollView(
                      reverse: false,
                      controller: scrollController,
                      slivers: <Widget>[
                        SliverAppBar(
                          title: Text(
                            widget.arguments.title,
                            style: TextStyle(
                                color: isAppBarExpanded
                                    ? Colors.black
                                    : Colors.black),
                          ),
                          automaticallyImplyLeading: true,
                          titleSpacing: 2,
                          centerTitle: false,
                          leading: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.arrow_back_ios_outlined,
                              color: isAppBarExpanded
                                  ? Colors.black
                                  : Colors.black,
                            ),
                          ),
                          // BackButton(
                          //
                          //   color:
                          //       isAppBarExpanded ? Colors.black : Colors.white,
                          // ),
                          actions: <Widget>[
                            IconButton(
                              icon: Icon(Icons.filter_alt_outlined),
                              onPressed: () async {
                                showBottomSheetForGetSortByKey(
                                    wooComapihandler);
                                // Navigator.pushNamed(
                                //                      context, RoutePaths.ebookFilter);
                                // wooComApihandler.getProductsview(context, _queryTextController.text);
                                // print(_queryTextController.text);
                              },
                            ),

                            Padding(
                              padding: EdgeInsets.only(
                                right: 15.0,
                                bottom: 8.0,
                                top: 8.0,
                              ),
                              child: Material(
                                  shape: CircleBorder(),
                                  color: Theme.of(context).hoverColor,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(50),
                                    onTap: () {
                                      if (widget.arguments.list1.isNotEmpty) {
                                        setState(() {});
                                        showSearch(
                                            context: context,
                                            delegate: TopSellingSearch(
                                                widget.arguments.list1,
                                                //  topSellingViewModel,
                                                wooComapihandler,
                                                middleWare,
                                                this.dataConnectionStatus,
                                                this.scaffoldKey));
                                      }
                                    },
                                    splashColor: Colors.grey.withOpacity(0.5),
                                    child: Icon(
                                      Icons.search,
                                      size: 30,
                                    ),
                                  )),
                            )
                            // Padding(
                            //    padding: EdgeInsets.only(
                            //      right: 15.0,
                            //      bottom: 8.0,
                            //      top: 8.0,
                            //    ),
                            //    child: InkWell(
                            //      borderRadius: BorderRadius.circular(50),
                            //      onTap: () {
                            //        print('clikked2');
                            //        if (widget.arguments.list1.isNotEmpty) {
                            //          isSearchBarActive = true;
                            //          globalTopSelling = null;
                            //          setState(() {});
                            //          showSearch(
                            //              context: context,
                            //              delegate: TopSellingSearch(
                            //                  // topSellingViewModel
                            //                  // .topSellingList,
                            //                  widget.arguments.list1,
                            //                  //  topSellingViewModel,
                            //                  wooComapihandler,
                            //                  middleWare,
                            //                  this.dataConnectionStatus,
                            //                  this.scaffoldKey));
                            //        }
                            //      },
                            //      child: Icon(Icons.search,
                            //          size: 30, color: Colors.black),
                            //    ),
                            //  ),
                          ],
                          expandedHeight: 140.0,
                          pinned: true,
                          snap: false,
                          floating: false,

                          flexibleSpace: FlexibleSpaceBar(
                            //collapseMode: CollapseMode.pin,
                            centerTitle: false,
                            stretchModes: [
                              StretchMode.zoomBackground,
                              //StretchMode.blurBackground
                            ],
                            background: Stack(
                              children: [
                                Positioned(
                                  right: 20,
                                  bottom: 10,
                                  child: Container(
                                    height: 70,
                                    width: 70,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      //color: Colors.orange,
                                    ),
                                    child: Image.asset(
                                      "assets/images/launch.png",
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          backgroundColor: Color(0xffFFF7F1),
                          elevation: 1,
                          shadowColor: Colors.grey,
                        ),
                        SliverList(
                          delegate: SliverChildListDelegate(
                            <Widget>[
                              model.state == ViewState.BUSY
                                  ? Center(
                                      child: Padding(
                                      padding: const EdgeInsets.all(38.0),
                                      child: CircularProgressIndicator(),
                                    ))
                                  : RefreshIndicator(
                                      onRefresh: () async {
                                        showLog(
                                            "TopSellingView :: _postList() :: onRefresh()");
                                        return await wooComapihandler
                                            .getProducts(context, currentPage);
                                      },
                                      child: widget.arguments.list1.length > 0
                                          ? getTopSellingItems(model)
                                          : Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 18.0),
                                              child: Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          bottom: 26.0),
                                                  child: Column(
                                                    // mainAxisSize: MainAxisSize.min,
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
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            color: Colors.black
                                                                .withOpacity(
                                                                    0.45)),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            )),
                            ],
                          ),
                        ),
                      ],
                    ));
        },
      ),
    );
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

  showBottomSheetForGetSortByKey(wooComApiHandler model) async {
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      isDismissible: false,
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
                            groupValue: _selectedFilterValue,
                            onChanged: (value) async {
                              if (widget.arguments.title == 'New Releases') {
                                var list =
                                    await model.getfilterseemore(value, '', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title == 'Featured') {
                                var list =
                                    await model.getfilterseemore(value, '', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title == 'Pharmacy') {
                                var list = await model.getfilterseemore(
                                    value, '1954', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title ==
                                  'Engineering') {
                                var list = await model.getfilterseemore(
                                    value, '1595', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title ==
                                  'Management') {
                                var list = await model.getfilterseemore(
                                    value, '1835', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else {
                                var list = await model.getfilterseemore(
                                    value, '${widget.arguments.id}', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              }
                              /*setState(() {
                                setState(() async {
                                  if (widget.arguments.title ==
                                      'New Releases') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Featured') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Pharmacy') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1954');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Engineering') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1595');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Management') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1835');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  else {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 =
                                          await model.getfilterseemore(
                                              value, '${widget.arguments.id}');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                });
                              });*/
                            },
                          ),
                          title: const Text('Sort by Popularity'),
                        ),
                        ListTile(
                          leading: Radio<String>(
                            value: 'asc',
                            groupValue: _selectedFilterValue,
                            onChanged: (value) async {
                              if (widget.arguments.title == 'New Releases') {
                                var list =
                                    await model.getfilterseemore(value, '', 1);
                                setState(() {
                                  print("list $list");
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title == 'Featured') {
                                var list =
                                    await model.getfilterseemore(value, '', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title == 'Pharmacy') {
                                var list = await model.getfilterseemore(
                                    value, '1954', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title ==
                                  'Engineering') {
                                var list = await model.getfilterseemore(
                                    value, '1595', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title ==
                                  'Management') {
                                var list = await model.getfilterseemore(
                                    value, '1835', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else {
                                var list = await model.getfilterseemore(
                                    value, '${widget.arguments.id}', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              }
                              /* setState(() {
                                setState(() async {
                                  if (widget.arguments.title ==
                                      'New Releases') {
                                    var list = await model
                                        .getfilterseemore(value, '');
                                    setState(() {
                                      print ("list $list");
                                      _selectedGender = value;
                                      widget.arguments.list1 = list;
                                    });
                                    Navigator.pop(context);
                                  }
                                  if (widget.arguments.title == 'Featured') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Pharmacy') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1954');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Engineering') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1595');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Management') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1835');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  else {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 =
                                          await model.getfilterseemore(
                                              value, '${widget.arguments.id}');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                });
                              });*/
                            },
                          ),
                          title: const Text('Price low to high'),
                        ),
                        ListTile(
                          leading: Radio<String>(
                            value: 'desc',
                            groupValue: _selectedFilterValue,
                            onChanged: (value) async {
                              if (widget.arguments.title == 'New Releases') {
                                var list =
                                    await model.getfilterseemore(value, '', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                  print('list $list');
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title == 'Featured') {
                                var list =
                                    await model.getfilterseemore(value, '', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title == 'Pharmacy') {
                                var list = await model.getfilterseemore(
                                    value, '1954', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title ==
                                  'Engineering') {
                                var list = await model.getfilterseemore(
                                    value, '1595', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else if (widget.arguments.title ==
                                  'Management') {
                                var list = await model.getfilterseemore(
                                    value, '1835', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              } else {
                                var list = await model.getfilterseemore(
                                    value, '${widget.arguments.id}', 1);
                                setState(() {
                                  _selectedFilterValue = value;
                                  widget.arguments.list1 = list;
                                });
                                Navigator.pop(context);
                              }
                              /*setState(() {
                                setState(() async {
                                  if (widget.arguments.title ==
                                      'New Releases') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Featured') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Pharmacy') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1954');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Engineering') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1595');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  if (widget.arguments.title == 'Management') {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 = await model
                                          .getfilterseemore(value, '1835');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                  else {
                                    setState(() async {
                                      _selectedGender = value;
                                      print(value);
                                      print(
                                          '_searchBooksListResult ${widget.arguments.id}');

                                      widget.arguments.list1 =
                                          await model.getfilterseemore(
                                              value, '${widget.arguments.id}');
                                      print(
                                          '_search ${widget.arguments.title}');

                                      Navigator.pop(context);
                                    });
                                  }
                                });
                              });*/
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
                        //             label: bookSortByHashMap[index]['name'],
                        //             padding: const EdgeInsets.symmetric(
                        //                 horizontal: 5.0),
                        //             value: bookSortByHashMap[index]['id'],
                        //             groupValue: bookSortByHashMap[0]['id'],
                        //             onChanged: (String newValue) {
                        //               if (widget.arguments.title ==
                        //                   'New Releases') {
                        //                 setState(() async {
                        //                   bookSortByHashMap[index]['id'] =
                        //                       newValue;
                        //                   print(bookSortByHashMap[index]['id']);
                        //                   print(
                        //                       '_searchBooksListResult ${widget.arguments.id}');
                        //
                        //                   widget.arguments.list1 =
                        //                       await model.getfilterseemore(
                        //                           bookSortByHashMap[index]['id'],
                        //                           '');
                        //                   print(
                        //                       '_search ${widget.arguments.title}');
                        //
                        //                   Navigator.pop(context);
                        //                 }
                        //
                        //                     // else{
                        //                     //                           setState(() async {
                        //                     //
                        //                     //                               // bookSortByHashMap[index]['id'] = newValue;
                        //                     //                               // print(bookSortByHashMap[index]['id']);
                        //                     //                               // print(
                        //                     //                               // '_searchBooksListResul ${widget.arguments.id}');
                        //                     //                               //
                        //                     //                               // widget.arguments.list1 =
                        //                     //                               // await model.getfilterseemore(
                        //                     //                               // bookSortByHashMap[index]['id'],
                        //                     //                               // '${widget.arguments.id}');
                        //                     //                               // print(
                        //                     //                               // '_searc ${widget.arguments.title}');
                        //                     //                               //
                        //                     //                               //
                        //                     //                               // Navigator.pop(context);
                        //                     //
                        //                     //
                        //                     //                               });
                        //                     //                               }
                        //                     );
                        //               }
                        //               if (widget.arguments.title == 'Featured') {
                        //                 setState(() async {
                        //                   bookSortByHashMap[index]['id'] =
                        //                       newValue;
                        //                   print(bookSortByHashMap[index]['id']);
                        //                   print(
                        //                       '_searchBooksListResult ${widget.arguments.id}');
                        //
                        //                   widget.arguments.list1 =
                        //                       await model.getfilterseemore(
                        //                           bookSortByHashMap[index]['id'],
                        //                           '');
                        //                   print(
                        //                       '_search ${widget.arguments.title}');
                        //
                        //                   Navigator.pop(context);
                        //                 });
                        //               }
                        //               if (widget.arguments.title == 'Pharmacy') {
                        //                 setState(() async {
                        //                   bookSortByHashMap[index]['id'] =
                        //                       newValue;
                        //                   print(bookSortByHashMap[index]['id']);
                        //                   print(
                        //                       '_searchBooksListResult ${widget.arguments.id}');
                        //
                        //                   widget.arguments.list1 =
                        //                       await model.getfilterseemore(
                        //                           bookSortByHashMap[index]['id'],
                        //                           '1954');
                        //                   print(
                        //                       '_search ${widget.arguments.title}');
                        //
                        //                   Navigator.pop(context);
                        //                 });
                        //               }
                        //               if (widget.arguments.title ==
                        //                   'Engineering') {
                        //                 setState(() async {
                        //                   bookSortByHashMap[index]['id'] =
                        //                       newValue;
                        //                   print(bookSortByHashMap[index]['id']);
                        //                   print(
                        //                       '_searchBooksListResult ${widget.arguments.id}');
                        //
                        //                   widget.arguments.list1 =
                        //                       await model.getfilterseemore(
                        //                           bookSortByHashMap[index]['id'],
                        //                           '1595');
                        //                   print(
                        //                       '_search ${widget.arguments.title}');
                        //
                        //                   Navigator.pop(context);
                        //                 });
                        //               }
                        //               if (widget.arguments.title ==
                        //                   'Management') {
                        //                 setState(() async {
                        //                   bookSortByHashMap[index]['id'] =
                        //                       newValue;
                        //                   print(bookSortByHashMap[index]['id']);
                        //                   print(
                        //                       '_searchBooksListResult ${widget.arguments.id}');
                        //
                        //                   widget.arguments.list1 =
                        //                       await model.getfilterseemore(
                        //                           bookSortByHashMap[index]['id'],
                        //                           '1835');
                        //                   print(
                        //                       '_search ${widget.arguments.title}');
                        //
                        //                   Navigator.pop(context);
                        //                 });
                        //               } else {
                        //                 setState(() async {
                        //                   bookSortByHashMap[index]['id'] =
                        //                       newValue;
                        //                   print(bookSortByHashMap[index]['id']);
                        //                   print(
                        //                       '_searchBooksListResult ${widget.arguments.id}');
                        //
                        //                   widget.arguments.list1 =
                        //                       await model.getfilterseemore(
                        //                           bookSortByHashMap[index]['id'],
                        //                           '${widget.arguments.id}');
                        //                   print(
                        //                       '_search ${widget.arguments.title}');
                        //
                        //                   Navigator.pop(context);
                        //                 });
                        //               }
                        //             }),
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

  Column getTopSellingItems(TopSellingViewModel model) {
    try {
      globalTopSelling = null;
      return Column(
        children: [
          Container(
            margin: EdgeInsets.only(
              left: middleWare.minimumPadding,
              right: middleWare.minimumPadding,
              bottom: middleWare.minimumPadding,
              top: middleWare.minimumPadding + 5.0,
            ),
            child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: ClampingScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    mainAxisExtent: 315,
                    crossAxisCount: 2,
                    crossAxisSpacing: 5.0,
                    mainAxisSpacing: 10.0,
                  ),
                  itemBuilder: (_, index) => getProductGridList(index),
                  itemCount: widget.arguments.list1.length,
                )),
          ),
          _isLoading
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(middleWare.minimumPadding * 2),
                    child: Container(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(),
                    ),
                  ),
                )
              : Container()
        ],
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  getPagination() async {
    try {
      print("_selectedFiltervalue $_selectedFilterValue");
      if (Provider.of<DataConnectionStatus>(context, listen: false) ==
          DataConnectionStatus.connected) {
        currentPage = currentPage + 1;
        categoryCurrentPage = categoryCurrentPage + 1;
        List<WooProduct> postList;
        if (_selectedFilterValue == '') {
          if (widget.arguments.title.contains("New Releases") ||
              widget.arguments.title.contains("Featured") ||
              widget.arguments.title.contains("Pharmacy") ||
              widget.arguments.title.contains("Engineering") ||
              widget.arguments.title.contains("Management")) {
            await wooComapihandler.getProducts(context, currentPage);
          } else {
            await wooComapihandler.getcategoryProduct(
              currentPage: categoryCurrentPage,
            );
          }
          postList = widget.arguments.title.contains("New Releases")
              ? wooComapihandler.products
              : widget.arguments.title.contains("Featured")
                  ? wooComapihandler.featuredProducts
                  : widget.arguments.title.contains("Pharmacy")
                      ? wooComapihandler.pharmacyList
                      : widget.arguments.title.contains("Engineering")
                          ? wooComapihandler.enginneringList
                          : widget.arguments.title.contains("Management")
                              ? wooComapihandler.ManagementList
                              : wooComapihandler.categoryProduct;
        } else {
          if (widget.arguments.title == 'New Releases' ||
              widget.arguments.title == 'Featured') {
            var list = await wooComapihandler.getfilterseemore(
                _selectedFilterValue, '', currentPage);
            postList = list;
          } else if (widget.arguments.title == 'Pharmacy') {
            var list = await wooComapihandler.getfilterseemore(
                _selectedFilterValue, '1954', currentPage);
            postList = list;
          } else if (widget.arguments.title == 'Engineering') {
            var list = await wooComapihandler.getfilterseemore(
                _selectedFilterValue, '1595', currentPage);
            postList = list;
          } else if (widget.arguments.title == 'Management') {
            var list = await wooComapihandler.getfilterseemore(
                _selectedFilterValue, '1835', currentPage);
            postList = list;
          } else {
            var list = await wooComapihandler.getfilterseemore(
                _selectedFilterValue, '${widget.arguments.id}', currentPage);
            postList = list;
          }
          print("contain filter $_selectedFilterValue");
        }

        if (postList != null && postList.length > 0) {
          widget.arguments.list1.addAll(postList);
        } else {
          isEndOfThePage = true;
        }
        setState(() {
          ViewState.IDLE;
        });
      } else {
        showOfflineSnackBar(context);
      }
    } catch (e) {
      print(e);
    }
  }

  scrollListener() {
    try {
      scrollController.addListener(() async {
        if (widget.arguments.list1.isNotEmpty) {
          if (!_isLoading &&
              scrollController.position.pixels ==
                  scrollController.position.maxScrollExtent) {
            setState(() {
              _isLoading = true;
            });
            Future.delayed(Duration(milliseconds: 10)).then((_) {
              scrollController.animateTo(
                  scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 50),
                  curve: Curves.linear);
            });

            if (widget.arguments.list1 != null) {
              await getPagination();
            }

            if (wooComapihandler.state == ViewState.IDLE) {
              setState(() {
                _isLoading = false;
              });
            }
          }
        }
        var pixels = scrollController.position.pixels;
        scrollController.hasClients &&
                scrollController.position.pixels > (120 - kToolbarHeight)
            ? setState(
                () {
                  isAppBarExpanded = true;
                },
              )
            : setState(
                () {
                  isAppBarExpanded = false;
                },
              );
      });
    } catch (e) {
      print(e);
    }
  }

  getProductGridList(int index) {
    return Stack(
      children: [
        Container(
          //  height: 320.0,
          child: InkWell(
            onTap: () {
              homeBooksViewModel.getBookDetail(
                  widget.arguments.list1[index], context);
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
                      // PinchZoom(
                      //   child: Image.network('https://placekitten.com/640/360'),
                      //   resetDuration: const Duration(milliseconds: 100),
                      //   maxScale: 2.5,
                      //   onZoomStart: (){print('Start zooming');},
                      //   onZoomEnd: (){print('Stop zooming');},
                      // ),
                      Hero(
                          tag: widget.arguments.list1[index].id,
                          child: widget.arguments.list1[index].images.length >
                                      0 &&
                                  widget.arguments.list1[index].images[0].src
                                      .isNotEmpty
                              ? Container(
                                  height: 150,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                      image: DecorationImage(
                                          image: NetworkImage(
                                              middleWare.validString(widget
                                                  .arguments
                                                  .list1[index]
                                                  .images[0]
                                                  .src)),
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
                      getItemCollegeName(middleWare.validString(widget
                          .arguments.list1[index].categories[0].name
                          .trim())),
                      getItemTitle(middleWare
                          .validString(widget.arguments.list1[index].name)),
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
                      // Padding(
                      //   padding: const EdgeInsets.only(
                      //       top: 8.0, left: 4.0, right: 4.0),
                      //   child: Row(
                      //     children: [
                      //       widget.arguments.list1[index].price != ''
                      //           ? double.parse(widget
                      //                       .arguments.list1[index].price) <
                      //                   double.parse(widget.arguments
                      //                       .list1[index].regularPrice)
                      //               ? Text(
                      //                   "${middleWare.strRupeeCurrency} ${widget.arguments.list1[index].regularPrice}",
                      //                   overflow: TextOverflow.ellipsis,
                      //                   textAlign: TextAlign.left,
                      //                   style: TextStyle(
                      //                     fontSize: 11.00,
                      //                     color: Colors.grey,
                      //                     fontWeight: FontWeight.normal,
                      //                     decoration:
                      //                         TextDecoration.lineThrough,
                      //                   ),
                      //                 )
                      //               : Text("")
                      //           : Text(""),
                      //       middleWare.putSizedBoxWidth(10.00),
                      //       Text(
                      //         "${middleWare.strRupeeCurrency} ${widget.arguments.list1[index].price}",
                      //         overflow: TextOverflow.ellipsis,
                      //         textAlign: TextAlign.left,
                      //         style: middleWare.customTextStyle(
                      //             14.00, Colors.black, 'Roboto', true),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, left: 4.0, right: 4.0),
                        child: Row(
                          children: [
                            double.tryParse(widget.arguments.list1[index].price) != null &&
                                double.tryParse(widget.arguments.list1[index].regularPrice) != null &&
                                double.parse(widget.arguments.list1[index].price) <
                                    double.parse(widget.arguments.list1[index].regularPrice)
                                ? Text(
                              "${middleWare.strRupeeCurrency} ${widget.arguments.list1[index].regularPrice}",
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 11.0,
                                color: Colors.grey,
                                fontWeight: FontWeight.normal,
                                decoration: TextDecoration.lineThrough,
                              ),
                            )
                                : const SizedBox.shrink(),
                            middleWare.putSizedBoxWidth(10.0),
                            Text(
                              "${middleWare.strRupeeCurrency} ${widget.arguments.list1[index].price}",
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.left,
                              style: middleWare.customTextStyle(
                                  14.0, Colors.black, 'Roboto', true),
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
                              Navigator.pushNamed(context, RoutePaths.AddToCart,
                                  arguments: addCartArguments(
                                      productList:
                                          widget.arguments.list1[index]));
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
        widget.arguments.list1[index].price != '' &&
                widget.arguments.list1[index].regularPrice != ''
            ? double.parse(widget.arguments.list1[index].price) <
                    double.parse(widget.arguments.list1[index].regularPrice)
                ? Positioned(
                    top: 138,
                    left: 9,
                    child: getdiscountvalue(
                        100 *
                            (double.parse(widget
                                    .arguments.list1[index].regularPrice) -
                                double.parse(
                                    widget.arguments.list1[index].price)) /
                            double.parse(
                                widget.arguments.list1[index].regularPrice),
                        widget.arguments.list1[index].onSale == true
                            ? 'New'
                            : ''),
                  )
                : SizedBox()
            : SizedBox()
      ],
    );
  }

  showBottomSheetForBuyNow(BuildContext context,
      DataConnectionStatus dataConnectionStatus, String strId) async {
    bool isBusy = false;
    showModalBottomSheet<bool>(
      isScrollControlled: true,
      context: context,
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
                    middleWare.putSizedBoxHeight(5.00),
                    Text(
                      "No physical copy will be delivered. The ebooks offered through uLektz platform are "
                      "designed to be read-only through web-browsers or uLektz ebook reader apps.",
                      style: TextStyle(
                          fontSize: 15.50,
                          color: Colors.black,
                          fontWeight: FontWeight.w400),
                    ),
                    middleWare.putSizedBoxHeight(10.00),
                    Center(
                      child: Text(
                        "For any queries write to",
                        style: TextStyle(
                            fontSize: 13.50,
                            color: Colors.black.withOpacity(0.5),
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                    Center(
                      child: Text(
                        middleWare.strEmailSupport,
                        style: TextStyle(
                            fontSize: 13.50,
                            color: Colors.blue,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                    middleWare.putSizedBoxHeight(20.00),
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
                                var status =
                                    await topSellingViewModel.addToCart(strId);
                                Navigator.pop(context);
                                state(() {
                                  isBusy = false;
                                });
                                if (status.toLowerCase().contains("success")) {
                                  showToast(status);
                                  Navigator.pushNamed(
                                      context, RoutePaths.BookCartViewPage);
                                } else {
                                  showToast(status);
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

  showBottomSheetForBuyStatus(
      Books books, BuildContext context, String alertMessage) async {
    showModalBottomSheet<bool>(
      isScrollControlled: true,
      context: context,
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
                            try {
                              topSellingViewModel.buyNowStatus(books);
                              Navigator.pop(context);
                            } catch (e) {
                              print(e);
                            }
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
                            try {
                              topSellingViewModel.buyNowStatus(books);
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

  showToast(String strMsg) {
    try {
      middleWare.showToastMsg("${middleWare.validString(strMsg)}", 13.00,
          Colors.black, Colors.white, Toast.LENGTH_SHORT);
    } catch (e) {
      print(e);
    }
  }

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
            Rating_Bar.readOnly(
              initialRating: 4,
              isHalfAllowed: false,
              //halfFilledIcon: Icons.star_half,
              filledIcon: Icons.star,
              emptyIcon: Icons.star,
              emptyColor: Colors.grey.withOpacity(0.45),
              filledColor: Colors.amber,
              size: 16,
            ),
          ],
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
}

class SeeMoreArguments {
  int id;
  String title;
  List<WooProduct> list1;

  SeeMoreArguments({
    this.id,
    this.title,
    this.list1,
  });
}

class TopSellingSearch extends SearchDelegate<String> {
  StreamController _bookStreamController =
      StreamController<List<WooProduct>>.broadcast();

  List<WooProduct> bookList;

  wooComApiHandler wooComApihandler;
  MiddleWare middleWare;
  DataConnectionStatus dataConnectionStatus;
  GlobalKey<ScaffoldState> scaffoldKey;
  //Books globalTopSelling;

  TopSellingSearch(
      [this.bookList,
      this.wooComApihandler,
      this.middleWare,
      this.dataConnectionStatus,
      this.scaffoldKey])
      : super(
          searchFieldLabel: "Search...",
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
          middleWare.putSizedBoxHeight(8.00),
          StreamBuilder<List<WooProduct>>(
            stream: _bookStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<WooProduct> results = snapShot.data
                    .where((book) =>
                        book.name.toLowerCase().contains(query) ||
                        book.name.toLowerCase() == query.toLowerCase())
                    .toList();
                return _topSellingSearchList(results, context);
              } else {
                if (bookList.isNotEmpty) {
                  final List<WooProduct> results = bookList
                      .where((book) =>
                          book.name.toLowerCase().contains(query) ||
                          book.name.toLowerCase() == query.toLowerCase())
                      .toList();
                  return _topSellingSearchList(results, context);
                } else {
                  return Padding(
                    padding: EdgeInsets.all(30.0),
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
          middleWare.putSizedBoxHeight(8.00),
          StreamBuilder<List<WooProduct>>(
            stream: _bookStreamController.stream,
            builder: (context, snapShot) {
              if (snapShot.hasData) {
                final List<WooProduct> results = snapShot.data
                    .where((book) =>
                        book.name.toLowerCase().contains(query) ||
                        book.name.toLowerCase() == query.toLowerCase())
                    .toList();
                return _topSellingSearchList(results, context);
              } else {
                if (bookList.isNotEmpty) {
                  final List<WooProduct> results = bookList
                      .where((book) =>
                          book.name.toLowerCase().contains(query) ||
                          book.name.toLowerCase() == query.toLowerCase())
                      .toList();
                  return _topSellingSearchList(results, context);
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

  _topSellingSearchList(List<WooProduct> results, BuildContext context) {
    //  globalTopSelling = null;
    print("results count ${results.length}");
    return Container(
        margin: EdgeInsets.only(
          left: middleWare.minimumPadding,
          right: middleWare.minimumPadding,
          bottom: middleWare.minimumPadding,
        ),
        child: GridView.builder(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            mainAxisExtent: 290,
            crossAxisCount: 2,
            crossAxisSpacing: 5.0,
            mainAxisSpacing: 10.0,
          ),
          itemBuilder: (_, index) =>
              getProductGridList(index, results, context),
          itemCount: results.length,
        )

        // ListView.builder(
        //     shrinkWrap: true,
        //     physics: ClampingScrollPhysics(),
        //     itemCount: results.length,
        //     itemBuilder: (BuildContext context, int index) =>
        //         getProductGridList(index, results, context)),
        );
  }

  getProductGridList(
    int index,
    List<WooProduct> results,
    BuildContext context,
  ) {
    HomeBooksViewModel homeBooksViewModel = HomeBooksViewModel();
    return results.isNotEmpty
        ? Stack(
            children: [
              Container(
                height: 290.0,
                child: InkWell(
                  onTap: () {
                    homeBooksViewModel.getBookDetail(results[index], context);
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
                            // PinchZoom(
                            //   child: Image.network('https://placekitten.com/640/360'),
                            //   resetDuration: const Duration(milliseconds: 100),
                            //   maxScale: 2.5,
                            //   onZoomStart: (){print('Start zooming');},
                            //   onZoomEnd: (){print('Stop zooming');},
                            // ),
                            Hero(
                                tag: results[index].id,
                                child: results[index].images.length > 0 &&
                                        results[index].images[0].src.isNotEmpty
                                    ? Container(
                                        height: 150,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                            image: DecorationImage(
                                                image: NetworkImage(middleWare
                                                    .validString(results[index]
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
                            SizedBox(
                              height: 5,
                            ),
                            getItemCollegeName(middleWare.validString(
                                results[index].categories[0].name.trim())),
                            getItemTitle(
                                middleWare.validString(results[index].name)),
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
                                            productList: results[index]));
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
              results[index].price != '' && results[index].regularPrice != ''
                  ? double.parse(results[index].price) <
                          double.parse(results[index].regularPrice)
                      ? Positioned(
                          top: 138,
                          left: 9,
                          child: getdiscountvalue(
                              100 *
                                  (double.parse(results[index].regularPrice) -
                                      double.parse(results[index].price)) /
                                  double.parse(results[index].regularPrice),
                              results[index].onSale == true ? 'New' : ''),
                        )
                      : SizedBox()
                  : SizedBox()
            ],
          )
        : CircularProgressIndicator();
  }

  topSellingView(
    int index,
    List<WooProduct> results,
    BuildContext context,
  ) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 340,
            child: InkWell(
              onTap: () {
                // topSellingViewModel.getBookDetail(
                //     topSellingFirst.id,
                //     topSellingFirst.name,
                //     topSellingFirst.imagePath,
                //     topSellingFirst.id + 'top_selling',
                //     context);
              },
              child: Padding(
                padding: EdgeInsets.only(
                  left: 1.5,
                  right: 1.5,
                ),
                child: Container(
                  margin: EdgeInsets.symmetric(
                      vertical: middleWare.minimumPadding,
                      horizontal: middleWare.minimumPadding),
                  decoration: BoxDecoration(
                      //color: Colors.red,
                      border: Border.all(color: Colors.grey.withOpacity(0.5))),
                  width: MediaQuery.of(context).size.width * 0.44,
                  child: Padding(
                    padding: EdgeInsets.all(middleWare.minimumPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Hero(
                          tag: results[index].id,
                          child: results[index].images.isEmpty
                              ? Image.asset(
                                  'assets/images/pragati_empty_book.png',
                                  fit: BoxFit.fill,
                                )
                              : SizedBox(
                                  height: 100,
                                  width: 100,
                                  child: Image.network(
                                      results[index].images[index].src)),
                        ),
                        Text(
                          middleWare.validString(results[index].name),
                        ),
                        Text(
                          middleWare.validString(results[index].name),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                              top: 6.0, left: 4.0, right: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            children: <Widget>[
                              middleWare.validString(results[index]
                                              .price
                                              .toString()) ==
                                          '0' &&
                                      middleWare.validString(results[index]
                                              .salePrice
                                              .toString()) ==
                                          '0'
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          'FREE',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16.0,
                                              color: Color(0xffe61415)),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Opacity(
                                          opacity: 0.5,
                                          child: Text(
                                            middleWare.validString(
                                                        results[index]
                                                            .salePrice
                                                            .toString()) ==
                                                    '0'
                                                ? ''
                                                : '\u20B9${middleWare.validString(results[index].salePrice.toString())}',
                                            style: TextStyle(
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14.0,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 2),
                                        Text(
                                          '\u20B9${middleWare.validString(results[index].price.toString())}',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16.0,
                                              color: Color(0xffe61415)),
                                        ),
                                      ],
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        //)
      ],
    );
  }
}
