import 'dart:async';
import 'dart:convert';

//import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/models/courseslist.dart';
import 'package:ulektz/scoped-models/mainmodel.dart';
import 'package:ulektz/widgets/rating_Bar.dart';

class CoursesScreen extends StatefulWidget {
  CoursesScreen({Key key}) : super(key: key);
  @override
  CoursesScreenState createState() {
    return CoursesScreenState();
  }
}

class CoursesScreenState extends State<CoursesScreen> {
  MiddleWare middleWare = MiddleWare();
  MainModel _model;
  var isCoursesListLoading = false;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  var coursesListMsg = '';
  List<Docs> docsList = List();
  ScrollController scrollController = ScrollController();
  var _isLoading = false;
  bool isEndOfThePage = false;
  int currentPage = 0;
  int rows = 16;

  @override
  void initState() {
    super.initState();
    try {
      _model = ScopedModel.of(this.context);
      loadingCoursesListSetState(true);
      Future.delayed(Duration.zero, () {
        scrollListener();
        middleWare.hideKeyBoard(context);
        Future.delayed(Duration(seconds: 3), () {
          _refreshPage();
        });
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScopedModelDescendant<MainModel>(
      builder: (BuildContext context, Widget child, MainModel model) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
              preferredSize: Size.fromHeight(85.0),
              child: AppBar(
                automaticallyImplyLeading:
                    false, // Don't show the leading button
                flexibleSpace: SafeArea(
                  child: Column(
                    children: [
                      isCoursesListLoading
                          ? Container()
                          : docsList.length > 0
                              ? Container(
                                  padding: EdgeInsets.all(
                                      middleWare.minimumPadding * 2.5),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                              middleWare.minimumPadding * 1.5),
                                          child: Container(
                                            color: Colors.black12,
                                            child: ListTile(
                                              leading: Icon(Icons.search),
                                              title: TextFormField(
                                                style:
                                                    middleWare.customTextStyle(
                                                        13.00,
                                                        middleWare
                                                            .uiNordicColor,
                                                        'Roboto',
                                                        false),
                                                /*controller: searchController,*/
                                                decoration: InputDecoration(
                                                    hintText:
                                                        "Most Popular Skill Course",
                                                    hintStyle: middleWare
                                                        .customTextStyle(
                                                            13.00,
                                                            middleWare
                                                                .uiFordGrayColor,
                                                            'Roboto',
                                                            false),
                                                    border: InputBorder.none),
                                                /*onChanged: onSearchTextChanged,*/
                                              ),
                                            ),
                                          ),
                                        ),
                                        flex: 6,
                                      ),
                                      middleWare.putSizedBoxWidth(
                                          middleWare.minimumPadding * 2),
                                      Expanded(
                                        child: CircleAvatar(
                                          backgroundColor: middleWare.uiBgColor,
                                          radius: 20.0,
                                          child: Icon(
                                            Icons.filter_list,
                                            color: Colors.black,
                                            size: 22,
                                          ),
                                        ),
                                        flex: 1,
                                      )
                                    ],
                                  ),
                                )
                              : Container(),
                    ],
                  ),
                ),
                backgroundColor: Colors.white,
                elevation: 0,
              )),
          body: SafeArea(
            child: Stack(
              children: [
                RefreshIndicator(
                  key: _refreshIndicatorKey,
                  color: middleWare.uiPacificBlueColor,
                  onRefresh: _refreshPage,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: AlwaysScrollableScrollPhysics(),
                    child: getMainColumn(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Column getMainColumn() {
    try {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              height: 10.00,
              color: middleWare.uiBgColor,
            ),
            getCourses(),
          ]);
    } catch (e) {
      print(e);
    }
    return null;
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

  void loadingCoursesListSetState(bool isValue) {
    try {
      setState(() {
        isCoursesListLoading = isValue;
      });
    } catch (e) {
      print(e);
    }
  }

  void isLoadingSetState(bool isValue) {
    try {
      setState(() {
        _isLoading = isValue;
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _refreshPage() async {
    try {
      setState(() {
        isEndOfThePage = false;
        currentPage = 0;
        docsList.clear();
        _fetchCoursesListData();
      });
    } catch (e) {
      print(e);
    }
  }

  _fetchCoursesListData() async {
    try {
      if (_model.isOnline) {
        loadingCoursesListSetState(true);

        var response = await http
            .get(Uri.parse(MiddleWare.COURSES_LIST + "&rows=$rows&start=$currentPage"))
            .timeout(
          Duration(seconds: MiddleWare.CONNECT_TIMEOUT),
          onTimeout: () {
            loadingCoursesListSetState(false);
            middleWare.showToastMsg(middleWare.strPleaseTryAgain, 13.00,
                Colors.black, Colors.white, Toast.LENGTH_SHORT);
            coursesListMsg = middleWare.strPleaseTryAgain;
            return null;
          },
        );

        if (response.statusCode != null && response.statusCode == 200) {
          var coursesListWS = CoursesList.fromJson(jsonDecode(response.body));

          if (coursesListWS != null &&
              (coursesListWS.responseHeader.status == 0) &&
              (coursesListWS.response.docs != null &&
                  coursesListWS.response.docs.length > 0)) {
            docsList = coursesListWS.response.docs;
          } else {
            docsList = List();
            coursesListMsg =
                middleWare.validString(response.body.toString()) != null
                    ? middleWare.validString(response.body.toString())
                    : middleWare.strSorrySomethingWentWrong;
          }

          loadingCoursesListSetState(false);
        } else if (response.statusCode != null && response.statusCode == 401) {
          loadingCoursesListSetState(false);
          middleWare.showToastMsg(
              "${response.statusCode} ${middleWare.validString(response.body.toString())}",
              13.00,
              Colors.black,
              Colors.white,
              Toast.LENGTH_SHORT);
        } else {
          docsList = List();
          coursesListMsg =
              "${middleWare.validString(response.statusCode.toString())} ${middleWare.validString(response.body.toString())}";
          loadingCoursesListSetState(false);
        }
      } else {
        middleWare.showToastMsg(middleWare.strOfflineMsg, 13.00, Colors.red,
            Colors.yellow, Toast.LENGTH_SHORT);
        coursesListMsg = middleWare.strOfflineMsg;
      }
    } catch (e) {
      print(e);
    }
  }

  ClipRRect getItemImage(String strPath, double width, double height) {
    try {
      return ClipRRect(
        borderRadius: BorderRadius.circular(middleWare.minimumPadding),
        child:Image.network(middleWare.validString(strPath)),
        /*CachedNetworkImage(
          imageUrl: middleWare.validString(strPath),
          fit: BoxFit.fill,
          width: width,
          height: height,
          placeholder: (context, url) => Padding(
            padding: EdgeInsets.all(middleWare.minimumPadding * 3),
            child: CircularProgressIndicator(),
          ),
          errorWidget: (context, url, error) => Icon(Icons.error),
        ),*/
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  void navigationPage(Docs docs) {
    try {} catch (e) {
      print(e);
    }
  }

  Container getCourses() {
    try {
      return Container(
          child: isCoursesListLoading
              ? middleWare.circularProgressIndicator(
                  middleWare.strLoadingPleaseWait,
                  middleWare.uiPacificBlueColor,
                  middleWare.uiNordicColor,
                )
              : docsList.length > 0
                  ? ListView.separated(
                      physics: ClampingScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: docsList.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Docs docs = docsList[index];
                        return (index == docsList.length - 1)
                            ? Column(
                                children: <Widget>[
                                  getCourseItem(docs, () {
                                    navigationPage(docs);
                                  }),
                                  _isLoading
                                      ? Center(
                                          child: Padding(
                                            padding: EdgeInsets.all(
                                                middleWare.minimumPadding * 3),
                                            child: Container(
                                              width: 40,
                                              height: 40,
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          ),
                                        )
                                      : Container()
                                ],
                              )
                            : getCourseItem(docs, () {
                                navigationPage(docs);
                              });
                      },
                      separatorBuilder: (context, index) {
                        return getDivider();
                      },
                    )
                  : GestureDetector(
                      onTap: () {
                        _refreshPage();
                      },
                      child: middleWare.setErrorInfo(100.00, 100.00,
                          coursesListMsg, middleWare.uiNordicColor),
                    ));
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container getCourseItem(Docs docs, onClickEvent) {
    try {
      return Container(
        margin: EdgeInsets.only(
          left: middleWare.minimumPadding,
          right: middleWare.minimumPadding,
        ),
        child: ListTile(
          leading: getItemImage(
              middleWare
                  .validString(MiddleWare.IMAGE_BASE_PATH + docs.imagePath),
              70.00,
              70.00),
          title: Text(
            middleWare.validString(docs.name),
            style:
                middleWare.customTextStyle(13.00, Colors.black, "Roboto", true),
          ),
          subtitle: Column(
            children: [
              putRatingsValue("4.0"),
              getItemPrice(
                  middleWare.validString(
                      middleWare.strRupeeCurrency + docs.price.toString()),
                  middleWare.validString(middleWare.strRupeeCurrency +
                      docs.finalPrice.toString())),
            ],
          ),
          onTap: onClickEvent,
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  Container putRatingsValue(String strValue) {
    try {
      double ratingsValue = middleWare.validString(strValue).trim().isNotEmpty
          ? double.parse(middleWare.validString(strValue))
          : "0.0";
      return Container(
        margin: EdgeInsets.only(
          top: middleWare.minimumPadding,
        ),
        child: Row(
          children: [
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
        child: Row(
          children: [
            Text(
              "$strDiscountPrice",
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style:
                  middleWare.customTextStyle(13.00, Colors.red, 'Roboto', true),
            ),
            middleWare.putSizedBoxWidth(middleWare.minimumPadding),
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
          ],
        ),
      );
    } catch (e) {
      print(e);
    }
    return null;
  }

  @override
  void dispose() {
    try {
      scrollController.dispose();
      super.dispose();
    } catch (e) {
      print(e);
    }
  }

  scrollListener() {
    try {
      scrollController.addListener(() async {
        if (!isEndOfThePage) {
          if (!_isLoading &&
              scrollController.position.pixels ==
                  scrollController.position.maxScrollExtent) {
            isLoadingSetState(true);
            Future.delayed(Duration(milliseconds: 10)).then((_) {
              scrollController.animateTo(
                  scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 50),
                  curve: Curves.linear);
            });
            _getCoursesListData();
            Future.delayed(Duration(seconds: 3)).then((_) {
              isLoadingSetState(false);
            });
          }
        }
      });
    } catch (e) {
      print(e);
    }
  }

  _getCoursesListData() async {
    try {
      if (_model.isOnline) {
        currentPage = currentPage + 1;
        var response = await http
            .get(Uri.parse(MiddleWare.COURSES_LIST +
            "&rows=$rows&start=${currentPage * 16}"))
            .timeout(
          Duration(seconds: MiddleWare.CONNECT_TIMEOUT),
          onTimeout: () {
            middleWare.showToastMsg(middleWare.strPleaseTryAgain, 13.00,
                Colors.black, Colors.white, Toast.LENGTH_SHORT);
            coursesListMsg = middleWare.strPleaseTryAgain;
            return null;
          },
        );

        if (response.statusCode != null && response.statusCode == 200) {
          var coursesListWS = CoursesList.fromJson(jsonDecode(response.body));

          if (coursesListWS != null &&
              (coursesListWS.responseHeader.status == 0) &&
              (coursesListWS.response.docs != null &&
                  coursesListWS.response.docs.length > 0)) {
            List<Docs> tempDocsList = coursesListWS.response.docs;
            docsList.addAll(tempDocsList);
          } else {
            isEndOfThePage = true;
          }
        } else if (response.statusCode != null && response.statusCode == 401) {
          middleWare.showToastMsg(
              "${response.statusCode} ${middleWare.validString(response.body.toString())}",
              13.00,
              Colors.black,
              Colors.white,
              Toast.LENGTH_SHORT);
        } else {
          isEndOfThePage = true;
          middleWare.showToastMsg(
              "${response.statusCode} ${middleWare.validString(response.body.toString())}",
              13.00,
              Colors.black,
              Colors.white,
              Toast.LENGTH_SHORT);
        }
      } else {
        middleWare.showToastMsg(middleWare.strOfflineMsg, 13.00, Colors.red,
            Colors.yellow, Toast.LENGTH_SHORT);
        coursesListMsg = middleWare.strOfflineMsg;
      }
    } catch (e) {
      print(e);
    }
  }
}
