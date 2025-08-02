//import 'package:cached_network_image/cached_network_image.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/ui/home_search/model/search_ebooks_model.dart';
import 'package:ulektz/ui/home_search/view_model/home_search_view_model.dart';
import 'package:ulektz/ui/home_search/view_model/search_provider.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/rating_Bar.dart';

import '../../base_widget.dart';

class HomeSearchView extends StatefulWidget {
  //final SearchType searchType;
  final HomeSearchArguments arguments;

  HomeSearchView({this.arguments});

  @override
  _HomeSearchViewState createState() => _HomeSearchViewState();
}

class _HomeSearchViewState extends State<HomeSearchView> {
  int selectedIndex = 2;

  //SearchType searchType;
  var _queryTextController = TextEditingController();
  String query = '';
  String userId = '';

  SearchKeyProvider searchKeyProvider;
  DataConnectionStatus dataConnectionStatus;
  HomeSearchViewModel homeSearchViewModel;
  ScrollController _ebookListScrollController;
  ScrollController _optionListController;
  bool _isLoadingEbookPage = false;

  @override
  void dispose() {
    _queryTextController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    selectedIndex = widget.arguments.searchType.index;
    PreferenceHelper.getString(PreferenceConst.userId).then((value) {
      setState(() {
        userId = value;
      });
    });
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      homeSearchViewModel.setSearchOptionType(widget.arguments.searchType);
    });
  }

  setInitialSearchOption(SearchType searchType) {
    selectedIndex = searchType.index;
    homeSearchViewModel.setSearchOptionType(searchType);
    homeSearchViewModel.search(widget.arguments.query);
  }

  @override
  Widget build(BuildContext context) {
    scrollListener();
    searchKeyProvider = Provider.of(context);
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return Builder(builder: (context) {
      return BaseWidgetWithNetworkConnectivity<HomeSearchViewModel>(
        model: HomeSearchViewModel(
            ulektzApis: Provider.of(context),
            searchKeyProvider: searchKeyProvider),
        builder: (context, model, child) {
          homeSearchViewModel = model;
          return WillPopScope(
            onWillPop: () async {
              searchKeyProvider.bookSortByList.clear();
              searchKeyProvider.bookCategoryNameList.clear();
              searchKeyProvider.bookUniversityList.clear();
              searchKeyProvider.bookPublisherList.clear();
              searchKeyProvider.bookFileFormatList.clear();
              return true;
            },
            child: Scaffold(
              appBar: AppBar(
                title: TextField(
                  controller: _queryTextController,
                  style: TextStyle(fontSize: 20),
                  decoration: InputDecoration(
                      border: InputBorder.none, hintText: 'Search'),
                  onChanged: (String value) {
                    setState(() {
                      query = value;
                    });
                    model.search(value);
                  },
                ),
                actions: [
                  model.searchType == SearchType.Ebooks
                      ? IconButton(
                          icon: Icon(Icons.tune),
                          onPressed: () async {
                            if (model.searchType == SearchType.Ebooks) {
                              await Navigator.pushNamed(
                                  context, RoutePaths.ebookFilter);
                            }
                            model.search(_queryTextController.text);
                          },
                        )
                      : SizedBox(),
                ],
              ),
              body: Container(
                color: Theme.of(context).backgroundColor,
                child: Stack(
                  children: <Widget>[
                    Container(
                      height: 10.0,
                      color: Theme.of(context).dividerColor,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: NetworkConnectivity(
                        onNetworkAvailable: () async {
                          await setInitialSearchOption(
                              homeSearchViewModel.searchType);
                          return true;
                        },
                        onNetworkResume: () async {
                          await setInitialSearchOption(
                              homeSearchViewModel.searchType);
                        },
                        onReadyToShow: (value) => value
                            ? Container(
                                child: model.searchType == SearchType.Ebooks
                                    ? _searchEbooksView(model)
                                    : SizedBox(),
                              )
                            : Container(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }

  _searchEbooksView(HomeSearchViewModel model) {
    return true
        ? model.searchEbookList.isNotEmpty
            ? ListView.builder(
                controller: _ebookListScrollController,
                itemCount: model.searchEbookList.length,
                itemBuilder: (context, index) {
                  return index == model.searchEbookList.length - 1
                      ? Column(
                          children: [
                            _bookItemView(model.searchEbookList[index]),
                            _isLoadingEbookPage
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                  )
                                : SizedBox()
                          ],
                        )
                      : _bookItemView(model.searchEbookList[index]);
                },
              )
            : _circularIndicator(model)
        : Container(color: Theme.of(context).backgroundColor);
  }

  _bookItemView(SearchBook book) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          /*Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      BookDetailView(bookID: book.id.toString())));*/
         /* Navigator.pushNamed(context, RoutePaths.BookDetailViewPage,
              arguments: BookDetailViewArguments(
                  id: book.id,
                  bookName: book.name,
                  imagePath: book.imageS,
                  offeredBy: "",
                  heroTag: '${book.id}'));*/
        },
        child: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: ListTile(
            contentPadding: EdgeInsets.only(top: 0),
            title: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(
                            left: 20.0, right: 17.0, top: 2.0),
                        child: Hero(
                          tag: book.id,
                          child:Image.network(book.imageS)
                          /*CachedNetworkImage(
                            imageUrl: "${book.imageS}",
                            width: 60,
                            placeholder: (context, url) => Container(
                              width: 60,
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 60,
                              height: 80,
                              decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey)),
                              child: Icon(
                                Icons.book,
                                color: Colors.grey,
                                size: 30,
                              ),
                            ),
                            fit: BoxFit.fitWidth,
                          )*/,
                        ),
                      ),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 0.0, left: 0.0, right: 10.0),
                              child: Opacity(
                                opacity: 0.84,
                                child: Text(
                                  book.name,
                                  style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 1.5, left: 0.0, right: 0.0),
                              child: Opacity(
                                opacity: 0.74,
                                child: Text(
                                  //"B.Com III-V (O.U)",
                                  book.contentCode[0],
                                  //maxLines: 2,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  top: 9.0, left: 0.0, right: 0.0),
                              child: Opacity(
                                opacity: 0.6,
                                child: Text(
                                  book.publisherName[0],
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13.2),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            Rating_Bar.readOnly(
                              initialRating: 4,
                              isHalfAllowed: false,
                              //halfFilledIcon: Icons.star_half,
                              filledIcon: Icons.star,
                              emptyIcon: Icons.star,
                              emptyColor: Colors.grey.withOpacity(0.4),
                              filledColor: Colors.amber,
                              size: 18,
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            (book.totalAmt[0] == 0 &&
                                    book.price.toString() == "0")
                                ? Text(
                                    'Free',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 18.5,
                                        color: Color(0xffB5090A)),
                                  )
                                : book.totalAmt[0] == 0 // offer price
                                    ? Text(
                                        "\u20B9${book.price.toString()}",
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 18.5,
                                            color: Color(0xffB5090A)),
                                      )
                                    : Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: <Widget>[
                                          SizedBox(
                                            width: 2,
                                          ),
                                          Text(
                                            "\u20B9${book.totalAmt[0]}",
                                            style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 18.5,
                                                color: Color(0xffB5090A)),
                                          ),
                                          SizedBox(
                                            width: 10,
                                          ),
                                          StrikeThroughWidget(
                                            length: 20,
                                            child: Text(
                                              "\u20B9${book.price.toString()}",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w300,
                                                  fontSize: 13.2),
                                            ),
                                          ),
                                        ],
                                      )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String mHtml(String data) {
    var unescape = new HtmlUnescape();
    var text = unescape.convert(data);
    return text;
  }

  scrollListener() {
    _ebookListScrollController = ScrollController();

    _optionListController = ScrollController();

    // Ebooks
    _ebookListScrollController.addListener(() async {
      if (dataConnectionStatus == DataConnectionStatus.connected) {
        if (!homeSearchViewModel.isEndOfThePageInEbook) {
          if (!_isLoadingEbookPage &&
              _ebookListScrollController.position.pixels ==
                  _ebookListScrollController.position.maxScrollExtent) {
            setState(() {
              _isLoadingEbookPage = true;
            });
            Future.delayed(Duration(milliseconds: 10)).then((_) {
              _ebookListScrollController.animateTo(
                  _ebookListScrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 50),
                  curve: Curves.linear);
            });
            if (homeSearchViewModel != null) {
              await homeSearchViewModel
                  .getMoreSearch(_queryTextController.text);
            }
            Future.delayed(Duration(seconds: 3)).then((_) {
              setState(() {
                _isLoadingEbookPage = false;
              });
            });
          }
        }
      }
    });
  }

  _circularIndicator(HomeSearchViewModel model) {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Container(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            model.state == ViewState.BUSY
                ? CircularProgressIndicator()
                : model.searchEbooksModel != null
                    ? model.searchEbooksModel.statusmsg.contains("Error")
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 26.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Image.asset(
                                    'assets/images/server_error.png',
                                    width: 163,
                                    height: 163,
                                  ),
                                  Text(
                                    "Something went wrong...please try after some time",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 18.6,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black.withOpacity(0.45)),
                                  )
                                ],
                              ),
                            ),
                          )
                        : CircularProgressIndicator()
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 26.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Image.asset(
                                'assets/images/no_search.png',
                                width: 163,
                                height: 163,
                              ),
                              Text(
                                "No result found",
                                style: TextStyle(
                                    fontSize: 17.6,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black.withOpacity(0.45)),
                              )
                            ],
                          ),
                        ),
                      ),
          ],
        ),
      ),
    );
  }
}

enum SearchType {
  People,
  Ebooks,
  Courses,
  Internships,
  Jobs,
  News,
  Events,
  Scholarships
}

extension SearchTypeExtension on SearchType {
  static const positions = {
    SearchType.People: 0,
    SearchType.Ebooks: 1,
    SearchType.Courses: 2,
    SearchType.Internships: 3,
    SearchType.Jobs: 4,
    SearchType.News: 5,
    SearchType.Events: 6,
    SearchType.Scholarships: 7
  };

  int get index => positions[this];
}

class HomeSearchArguments {
  SearchType searchType;
  String query;

  HomeSearchArguments({this.searchType, this.query});
}
