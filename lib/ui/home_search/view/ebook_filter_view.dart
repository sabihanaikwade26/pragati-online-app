import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/home_search/model/book_search_keys_model.dart';
import 'package:ulektz/ui/home_search/view_model/search_provider.dart';
import 'package:ulektz/widgets/labeled_radio_button.dart';

class EbookFilterView extends StatefulWidget {
  @override
  _EbookFilterViewState createState() => _EbookFilterViewState();
}

class _EbookFilterViewState extends State<EbookFilterView> {
  SearchKeyProvider searchKeyProvider;

  List<BookKey> sortByList = [];
  List<BookKey> categoryNameList = [];
  List<BookKey> universityList = [];
  List<BookKey> publisherList = [];
  List<BookKey> fileFormatList = [];
  bool isLoadFirst = false;
  var scaffoldKey = GlobalKey<ScaffoldState>();
  DataConnectionStatus dataConnectionStatus;
  MiddleWare middleWare = MiddleWare();

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);

    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: Text(
          "Filter",
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white),
        ),
      ),
      body: Consumer<SearchKeyProvider>(builder: (context, model, child) {
        searchKeyProvider = model;
        if (searchKeyProvider != null) {
          if (!isLoadFirst) {
            sortByList = searchKeyProvider.bookSortByList;
            categoryNameList = searchKeyProvider.bookCategoryNameList;
            universityList = searchKeyProvider.bookUniversityList;
            publisherList = searchKeyProvider.bookPublisherList;
            fileFormatList = searchKeyProvider.bookFileFormatList;
            isLoadFirst = true;
          }
        }
        return Container(
          color: Theme.of(context).dividerColor,
          child: Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: Container(
              color: Theme.of(context).backgroundColor,
              child: Stack(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 64.0),
                    child: ListView(
                      children: <Widget>[
                        _filterItemView(SearchKeyType.bookSortBy, () {
                          showBottomSheetForGetSortByKey(model);
                        }),
                        _divider(),
                        _filterItemView(SearchKeyType.bookCategory, () async {
                          var value = await Navigator.pushNamed(
                              context, RoutePaths.PickEbookCategoryKey,
                              arguments: SearchKeyType.bookCategory);
                          if (value != null) {
                            categoryNameList = value;
                            setState(() {});
                          }
                        }),
                        _divider(),
                        _filterItemView(SearchKeyType.bookUniversity, () async {
                          var value = await Navigator.pushNamed(
                              context, RoutePaths.PickEbookKey,
                              arguments: SearchKeyType.bookUniversity);
                          if (value != null) {
                            universityList = value;
                            setState(() {});
                          } else {
                            showLog(
                                "CourseFilterView :: ProviderValue :: 2 :: $value");
                          }
                        }),
                        !middleWare.strPubId.trim().isNotEmpty
                            ? _divider()
                            : Container(),
                        !middleWare.strPubId.trim().isNotEmpty
                            ? _filterItemView(SearchKeyType.bookPublisher,
                                () async {
                                var value = await Navigator.pushNamed(
                                    context, RoutePaths.PickEbookKey,
                                    arguments: SearchKeyType.bookPublisher);
                                if (value != null) {
                                  showLog(
                                      "CourseFilterView :: ProviderValue :: 1 :: $value");
                                  publisherList = value;
                                  setState(() {});
                                } else {
                                  showLog(
                                      "CourseFilterView :: ProviderValue :: 2 :: $value");
                                }
                              })
                            : Container(),
                        _divider(),
                        _filterItemView(SearchKeyType.bookFileFormat, () async {
                          var value = await Navigator.pushNamed(
                              context, RoutePaths.PickEbookKey,
                              arguments: SearchKeyType.bookFileFormat);
                          if (value != null) {
                            fileFormatList = value;

                            setState(() {});
                          } else {
                            showLog(
                                "CourseFilterView :: ProviderValue :: 2 :: $value");
                          }
                        }),
                        _divider(),
                      ],
                    ),
                  ),
                  _bottomView(model)
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  _showKeys(String searchKeyType) {
    List<String> universities = List();
    List<String> publishers = List();
    List<String> fileFormats = List();
    String university = "";
    String publisher = "";
    String fileFormat = "";
    try {
      if (universityList != null || universityList.length > 0) {
        for (var i = 0; i < universityList.length; i++) {
          BookKey bookKey = universityList[i];
          if (middleWare.validString(bookKey.name).trim().isNotEmpty) {
            universities.add(middleWare.validString(bookKey.name));
          }
        }
      }
      if (universities.length > 0) {
        university = universities.join(',');
      }
      if (publisherList != null || publisherList.length > 0) {
        for (var i = 0; i < publisherList.length; i++) {
          BookKey bookKey = publisherList[i];
          if (middleWare.validString(bookKey.name).trim().isNotEmpty) {
            publishers.add(middleWare.validString(bookKey.name));
          }
        }
      }
      if (publishers.length > 0) {
        publisher = publishers.join(',');
      }
      if (fileFormatList != null || fileFormatList.length > 0) {
        for (var i = 0; i < fileFormatList.length; i++) {
          BookKey bookKey = fileFormatList[i];
          if (middleWare.validString(bookKey.name).trim().isNotEmpty) {
            fileFormats.add(middleWare.validString(bookKey.name));
          }
        }
      }
      if (fileFormats.length > 0) {
        fileFormat = fileFormats.join(',');
      }
    } catch (e) {
      print(e);
    }

    return (searchKeyType == SearchKeyType.bookCategory
        ? categoryNameList.isNotEmpty
            ? categoryNameList[0].name
            : ''
        : searchKeyType == SearchKeyType.bookUniversity
            ? universityList.isNotEmpty
                ? university
                : ''
            : searchKeyType == SearchKeyType.bookPublisher
                ? publisherList.isNotEmpty
                    ? publisher
                    : ''
                : searchKeyType == SearchKeyType.bookSortBy
                    ? sortByList.isNotEmpty
                        ? sortByList[0].name
                        : searchKeyProvider.bookSortByHashMap[0]['name']
                    : fileFormatList.isNotEmpty
                        ? fileFormat
                        : '');
  }

  _filterItemView(String searchKeyType, Function onPressed) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onPressed(),
        child: Padding(
          padding: const EdgeInsets.only(
              left: 20.0, top: 20.0, bottom: 20.0, right: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      searchKeyType,
                      style: TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 18.2),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 5.0),
                      child: _showKeys(searchKeyType).toString().isEmpty ||
                              _showKeys(searchKeyType).toString().length == 2
                          ? Text(
                              'Not mentioned',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500),
                            )
                          : Text(
                              _showKeys(searchKeyType),
                              style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w500),
                            ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(13.0),
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey,
                  size: 21,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  _bottomView(SearchKeyProvider model) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {},
              child: Container(
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: 64,
                  color: Theme.of(context).hoverColor,
                  child: FlatButton(
                    onPressed: () {
                      setState(() {
                        sortByList.clear();
                        universityList.clear();
                        publisherList.clear();
                        fileFormatList.clear();
                        categoryNameList.clear();
                        model.bookSortByList.clear();
                        model.bookCategoryNameList.clear();
                        model.bookUniversityList.clear();
                        model.bookPublisherList.clear();
                        model.bookFileFormatList.clear();
                      });
                    },
                    child: Opacity(
                      opacity: 0.7,
                      child: Text(
                        "Clear all",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 17.3,
                        ),
                      ),
                    ),
                  )),
            ),
          ),
          Container(
            height: 64,
            width: MediaQuery.of(context).size.width * 0.5,
            color: Colors.blue[600],
            child: FlatButton(
              onPressed: () {
                if (dataConnectionStatus == DataConnectionStatus.connected) {
                  model.bookSortByList = sortByList;
                  model.bookCategoryNameList = categoryNameList;
                  model.bookUniversityList = universityList;
                  model.bookPublisherList = publisherList;
                  model.bookFileFormatList = fileFormatList;
                  Navigator.pop(context);
                } else {
                  scaffoldKey.currentState
                      .showSnackBar(SnackBar(content: Text("You are Offline")));
                }
              },
              child: Text(
                "Apply Filter",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 17.3,
                  color: Colors.white,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  showBottomSheetForGetSortByKey(SearchKeyProvider model) async {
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
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: searchKeyProvider.bookSortByHashMap.length,
                        scrollDirection: Axis.vertical,
                        itemBuilder: (BuildContext context, int index) {
                          return Column(
                            children: <Widget>[
                              LabeledRadio(
                                label: searchKeyProvider
                                    .bookSortByHashMap[index]['name'],
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 5.0),
                                value: searchKeyProvider
                                    .bookSortByHashMap[index]['id'],
                                groupValue: sortByList.isNotEmpty
                                    ? sortByList[0].id
                                    : searchKeyProvider.bookSortByHashMap[0]
                                        ['id'],
                                onChanged: (String newValue) {
                                  state(() {
                                    sortByList.insert(
                                        0,
                                        BookKey(
                                            name: searchKeyProvider
                                                    .bookSortByHashMap[index]
                                                ['name'],
                                            id: searchKeyProvider
                                                    .bookSortByHashMap[index]
                                                ['id']));
                                    Navigator.pop(context);
                                  });
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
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

  _divider() {
    return Container(
      height: 1,
      color: Colors.grey.withOpacity(0.35),
    );
  }
}

class SearchKeyType {
  static var peopleInstitution = "Institution";
  static var peopleSpecialisation = "Specialisation";
  static var peopleLocation = "Location";

  static var courseCategory = 'Category';
  static var courseSkillCourseProviders = 'Skill Course Providers';
  static var courseDeliveryMode = 'Delivery Mode';
  static var courseStatus = 'Status';
  static var courseLearningPath = 'Learning Path';

  static var bookSortBy = 'Sort By';
  static var bookCategory = 'Category';
  static var bookUniversity = 'University';
  static var bookPublisher = 'Publisher';
  static var bookFileFormat = 'File Format';

  static var eventPlace = 'Place';
  static var eventName = 'Event Name';
}
