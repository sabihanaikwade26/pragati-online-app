//import 'dart:convert';
//import 'dart:io';
//
////import 'package:carousel_slider/carousel_slider.dart';
//import 'package:cached_network_image/cached_network_image.dart';
//import 'package:connect/core/constants/common_const.dart';
//import 'package:connect/core/utils/ael_utils.dart';
//import 'package:connect/ui/routes/base_widget.dart';
//import 'package:connect/ui/routes/my_book/epub/model/database_model/highlight_table.dart';
//import 'package:connect/ui/routes/my_book/epub/view/bookmark_list_dialog_view.dart';
//import 'package:connect/ui/routes/my_book/epub/view/highlights_list_dialog_view.dart';
//import 'package:connect/ui/routes/my_book/epub/view/notes_list_dialog_view.dart';
//import 'package:connect/ui/routes/my_book/epub/view_model/epub_view_page_view_model.dart';
//import 'package:connect/ui/routes/my_book/utils/decrypt_file.dart';
//import 'package:connect/ui/routes/my_book/utils/epub_book_analyser.dart';
//import 'package:connect/ui/routes/skill_courses/view/my_course_view.dart';
//import 'package:connect/ui/themes/app_colors.dart';
//import 'package:connect/ui/themes/theme.dart';
//import 'package:connect/ui/widgets/custom_widgets/custom_raised_button.dart';
//import 'package:flutter/cupertino.dart';
//import 'package:flutter/foundation.dart';
//import 'package:flutter/gestures.dart';
//import 'package:flutter/material.dart';
//import 'package:flutter/rendering.dart';
//import 'package:flutter/services.dart';
//
//import 'package:flutter_inappwebview/flutter_inappwebview.dart';
//import 'package:flutter_web_browser/flutter_web_browser.dart';
//
////import 'package:youtube_player_flutter/youtube_player_flutter.dart';
//import 'package:provider/provider.dart';
//import 'package:sliding_up_panel/sliding_up_panel.dart';
//
////import 'package:flutter_webview_plugin/flutter_webview_plugin.dart';
////import 'package:swipedetector/swipedetector.dart';
//
//class EpubView extends StatefulWidget {
//  //final BookAnalyser bookAnalyser;
//  final EpubViewArguments arguments;
//
//  EpubView({this.arguments});
//
//  @override
//  _EpubViewState createState() => _EpubViewState();
//}
//
//class _EpubViewState extends State<EpubView> {
//  PageController pageController;
//  ValueNotifier<bool> isVisible = ValueNotifier(true);
//  final GlobalKey _menuKey = new GlobalKey<PopupMenuButtonState>();
//  PanelController panelController = PanelController();
//  ValueNotifier<int> currentPage = ValueNotifier(0);
//  ValueNotifier<bool> isBookmark = ValueNotifier(false);
//
//  List<GlobalKey<EpubPageViewState>> epubPageViewStateList = [];
//  EpubViewPageViewModel epubViewPageViewModel;
//
//  @override
//  void initState() {
//    super.initState();
//    pageController =
//        PageController(initialPage: widget.arguments.initialPage - 1);
//    currentPage.value = widget.arguments.initialPage - 1;
//    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
//      /*epubViewPageViewModel
//          .getLastReadPage(widget.arguments.bookAnalyser.bookId)
//          .then((value) {
//        pageController.jumpToPage(value - 1);
//      });*/
//      panelController.hide();
//      pageController.addListener(() {
//        currentPage.value = pageController.page.toInt();
//        showLog(
//            "EpubView :: initState() :: ${pageController.page} :: ${currentPage.value}");
//        if (epubViewPageViewModel != null) {
//          if (epubViewPageViewModel.bookmarkPageNumberList
//              .contains(pageController.page.toInt()))
//            isBookmark.value = true;
//          else
//            isBookmark.value = false;
//        }
//      });
//    });
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    widget.arguments.bookAnalyser.bookReadingOrdersMap.entries
//        .forEach((element) {
//      epubPageViewStateList.add(GlobalKey<EpubPageViewState>());
//    });
//    return BaseWidget<EpubViewPageViewModel>(
//        model: EpubViewPageViewModel(
//            ulektzApis: Provider.of(context),
//            bookId: widget.arguments.bookAnalyser.bookId),
//        onModelReady: (model) async {
//          await model.getBookmarkPageNumbers(
//              int.parse(widget.arguments.bookAnalyser.bookId));
//        },
//        builder: (context, model, child) {
//          epubViewPageViewModel = model;
//          if (epubViewPageViewModel.bookmarkPageNumberList.contains(0))
//            isBookmark.value = true;
//          return WillPopScope(
//            onWillPop: () async {
//              if (panelController.isPanelShown) {
//                panelController.hide();
//                return false;
//              } else {
//                await model.addLastReadBookDetails(
//                    widget.arguments.bookAnalyser.title,
//                    pageController.page.toInt() + 1,
//                    widget.arguments.bookAnalyser.bookReadingOrdersMap.entries
//                        .length);
//              }
//              return true;
//            },
//            child: Scaffold(
//              body: Container(
//                color: Colors.white,
//                child: Stack(
//                  children: [
//                    Padding(
//                      padding: const EdgeInsets.only(top: 32.0),
//                      child: PageView(
//                        //pageSnapping: false,
//                        controller: pageController,
//                        physics: NeverScrollableScrollPhysics(),
//                        //children: List.generate(1000, (index) => PdfView(path: widget.path)),
//                        children: Iterable<int>.generate(widget
//                            .arguments
//                            .bookAnalyser
//                            .bookReadingOrdersMap
//                            .entries
//                            .length)
//                            .toList()
//                            .map((index) {
//                          return EpubPageView(
//                            key: epubPageViewStateList[index],
//                            currentPage: index,
//                            drmBook: widget.arguments.bookAnalyser.drmBook,
//                            bookId: widget.arguments.bookAnalyser.bookId,
//                            rootPath: widget.arguments.bookAnalyser.rootPath,
//                            path: widget.arguments.bookAnalyser
//                                .bookReadingOrdersMap.entries
//                                .toList()[index]
//                                .value,
//                            fileKey: widget.arguments.bookAnalyser.aelId,
//                            //cssFileList: widget.bookAnalyser.cssFileList,
//                            //imageFileList: widget.bookAnalyser.imageFileList,
//                            onSwipeChanged: (bool value) {
//                              isVisible.value = value;
//                            },
//                          );
//                        }).toList(),
//                      ),
//                    ),
//                    ValueListenableBuilder<Object>(
//                      valueListenable: isVisible,
//                      builder: (context, value, child) {
//                        return AnimatedPositioned(
//                          duration: Duration(milliseconds: 500),
//                          top: value ? 0 : -200,
//                          child: _topView(),
//                        );
//                      },
//                    ),
//                    ValueListenableBuilder<Object>(
//                      valueListenable: isVisible,
//                      builder: (context, value, child) {
//                        return AnimatedPositioned(
//                          duration: Duration(milliseconds: 500),
//                          bottom: value ? 0 : -88,
//                          child: _bottomView(model),
//                        );
//                      },
//                    ),
//                    SlidingUpPanel(
//                      controller: panelController,
//                      maxHeight: CustomAppTheme.fullHeight(context) * 0.7,
//                      minHeight: 200.0,
//                      parallaxEnabled: true,
//                      parallaxOffset: .5,
//                      body: Container(),
//                      panelBuilder: (sc) => _contentsBottomSheet(sc),
//                      borderRadius: BorderRadius.only(
//                          topLeft: Radius.circular(20.0),
//                          topRight: Radius.circular(20.0)),
//                      onPanelSlide: (double pos) {
//                        //if(pos == 0) panelController.hide();
//                      },
//                      onPanelClosed: () {
//                        //panelController.hide();
//                      },
//                    ),
//                  ],
//                ),
//              ),
//              //body: SlideHomePage(),
//              /*body: CarouselSlider.builder(
//              itemCount: widget.bookAnalyser.bookReadingOrdersMap.entries.length,
//              options: CarouselOptions(
//                initialPage: 0,
//                enableInfiniteScroll: false,
//                viewportFraction: 1,
//                height: MediaQuery.of(context).size.height,
//              ),
//              itemBuilder: (BuildContext context, int itemIndex) => EpubPageView(
//                rootPath: widget.bookAnalyser.rootPath,
//                path: widget.bookAnalyser.bookReadingOrdersMap.entries
//                    .toList()[itemIndex]
//                    .value,
//                fileKey: widget.bookAnalyser.aelId,
//                cssFileList: widget.bookAnalyser.cssFileList,
//                imageFileList: widget.bookAnalyser.imageFileList,
//              ),
//            ),*/
//            ),
//          );
//        });
//  }
//
//  Widget _contentsBottomSheet(ScrollController sc) {
//    return MediaQuery.removePadding(
//      context: context,
//      removeTop: true,
//      child: Stack(
//        children: [
//          ListView(
//            controller: sc,
//            children: <Widget>[
//              SizedBox(height: 12.0),
//              Row(
//                mainAxisAlignment: MainAxisAlignment.center,
//                children: <Widget>[
//                  Container(
//                    width: 33,
//                    height: 5,
//                    decoration: BoxDecoration(
//                        color: Colors.grey[300],
//                        borderRadius: BorderRadius.all(Radius.circular(12.0))),
//                  ),
//                ],
//              ),
//              SizedBox(height: 18.0),
//              Row(
//                mainAxisAlignment: MainAxisAlignment.center,
//                children: <Widget>[
//                  Text(
//                    "Contents",
//                    style: TextStyle(
//                      fontWeight: FontWeight.normal,
//                      fontSize: 24.0,
//                    ),
//                  ),
//                ],
//              ),
//              SizedBox(height: 15.0),
//              ListView.builder(
//                shrinkWrap: true,
//                physics: ClampingScrollPhysics(),
//                itemCount:
//                widget.arguments.bookAnalyser.tableOfContentItemList.length,
//                itemBuilder: (context, index) {
//                  return Material(
//                    color: Colors.transparent,
//                    child: InkWell(
//                      onTap: () {
//                        var fileName = widget.arguments.bookAnalyser
//                            .tableOfContentItemList[index].key
//                            .substring(
//                            0,
//                            widget.arguments.bookAnalyser
//                                .tableOfContentItemList[index].key
//                                .lastIndexOf('#'));
//                        Iterable<int>.generate(widget.arguments.bookAnalyser
//                            .bookReadingOrdersMap.entries.length)
//                            .toList()
//                            .forEach((index) {
//                          if (fileName ==
//                              widget.arguments.bookAnalyser.bookReadingOrdersMap
//                                  .entries
//                                  .toList()[index]
//                                  .value) {
//                            panelController.hide();
//                            pageController.animateToPage(index,
//                                duration: Duration(milliseconds: 500),
//                                curve: Curves.easeInOut);
//                            currentPage.value = index;
//                          }
//                        });
//                      },
//                      child: Padding(
//                        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
//                        child: Row(
//                          crossAxisAlignment: CrossAxisAlignment.start,
//                          children: [
//                            SizedBox(width: 14),
//                            Padding(
//                              padding: const EdgeInsets.only(top: 5.0),
//                              child: Container(
//                                width: 7,
//                                height: 7,
//                                decoration: BoxDecoration(
//                                    color: orangeColor, shape: BoxShape.circle),
//                                //child: Center(child: Text('${index + 1}', style: TextStyle(color: Colors.white),)),
//                              ),
//                            ),
//                            SizedBox(width: 12),
//                            Expanded(
//                              child: pageController.page.toInt() == index
//                                  ? Text(
//                                widget.arguments.bookAnalyser
//                                    .tableOfContentItemList[index].value,
//                                style: TextStyle(
//                                    fontSize: 16,
//                                    color: Colors.green,
//                                    fontWeight: FontWeight.w500),
//                              )
//                                  : Text(
//                                widget.arguments.bookAnalyser
//                                    .tableOfContentItemList[index].value,
//                                style: TextStyle(fontSize: 16),
//                              ),
//                            ),
//                          ],
//                        ),
//                      ),
//                    ),
//                  );
//                },
//              ),
//              SizedBox(height: 24),
//            ],
//          ),
//          Row(
//            mainAxisAlignment: MainAxisAlignment.end,
//            children: [
//              Padding(
//                padding: const EdgeInsets.all(4.0),
//                child: IconButton(
//                  icon: Icon(Icons.close),
//                  onPressed: () => panelController.hide(),
//                ),
//              ),
//            ],
//          ),
//        ],
//      ),
//    );
//  }
//
//  _topView() {
//    return Container(
//      color: Colors.white.withOpacity(0.8),
//      width: MediaQuery.of(context).size.width,
//      child: Column(
//        crossAxisAlignment: CrossAxisAlignment.start,
//        mainAxisSize: MainAxisSize.min,
//        children: <Widget>[
//          Container(height: 4),
//          Opacity(
//            opacity: 0.7,
//            child: AppBar(
//              backgroundColor: Colors.white,
//              titleSpacing: 2,
//              title: Text(
//                widget.arguments.bookAnalyser.title,
//                style: TextStyle(color: Colors.black),
//              ),
//              actions: _appBarActions(),
//            ),
//          )
//        ],
//      ),
//    );
//  }
//
//  _appBarActions() {
//    return [
//      Padding(
//        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
//        child: Material(
//            shape: CircleBorder(),
//            //color: Color(0xffF1F2F6),
//            color: Theme.of(context).hoverColor,
//            child: InkWell(
//              borderRadius: BorderRadius.circular(50),
//              onTap: () async {
//                if (Platform.isAndroid) {
//                  epubPageViewStateList[pageController.page.toInt()]
//                      .currentState
//                      ._webController1
//                      .android
//                      .zoomIn();
//                } else {
//                  epubPageViewStateList[pageController.page.toInt()]
//                      .currentState
//                      ._webController1
//                      .zoomBy(1.3);
//                }
//                Future.delayed(Duration(milliseconds: 100), () {
//                  isVisible.value = true;
//                });
//              },
//              splashColor: Colors.grey.withOpacity(0.5),
//              child: Padding(
//                padding: const EdgeInsets.all(8.0),
//                child: Center(
//                  child: Text(
//                    'A+',
//                    style:
//                    TextStyle(fontSize: 17.6, fontWeight: FontWeight.w500),
//                  ),
//                ),
//              ),
//            )),
//      ),
//      Padding(
//        padding:
//        const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 8.0, right: 8.0),
//        child: Material(
//          shape: CircleBorder(),
//          //color: Color(0xffF1F2F6),
//          color: Theme.of(context).hoverColor,
//          child: InkWell(
//            borderRadius: BorderRadius.circular(50),
//            onTap: () {
//              if (Platform.isAndroid) {
//                epubPageViewStateList[pageController.page.toInt()]
//                    .currentState
//                    ._webController1
//                    .android
//                    .zoomOut();
//              } else {
//                epubPageViewStateList[pageController.page.toInt()]
//                    .currentState
//                    ._webController1
//                    .zoomBy(-1.3);
//              }
//              Future.delayed(Duration(milliseconds: 10), () {
//                isVisible.value = true;
//              });
//            },
//            splashColor: Colors.grey.withOpacity(0.5),
//            child: Padding(
//              padding: const EdgeInsets.all(7.7),
//              child: Center(
//                child: Stack(
//                  children: [
//                    Text(
//                      'A',
//                      style: TextStyle(
//                          fontSize: 17.6, fontWeight: FontWeight.w500),
//                    ),
//                    Padding(
//                      padding: const EdgeInsets.only(top: 3.0, left: 9.0),
//                      child: Icon(
//                        Icons.remove,
//                        size: 15,
//                      ),
//                    ),
//                  ],
//                ),
//              ),
//            ),
//          ),
//        ),
//      ),
//      Padding(
//        padding: const EdgeInsets.only(
//            top: 8.0, bottom: 8.0, left: 0.0, right: 10.0),
//        child: Material(
//          shape: CircleBorder(),
//          //color: Color(0xffF1F2F6),
//          color: Theme.of(context).hoverColor,
//          child: InkWell(
//            borderRadius: BorderRadius.circular(50),
//            onTap: () => _showPopupMenu(),
//            splashColor: Colors.grey.withOpacity(0.5),
//            child: Padding(
//              padding: const EdgeInsets.all(8.0),
//              child: Icon(
//                Icons.format_list_bulleted,
//                size: 23,
//              ),
//            ),
//          ),
//        ),
//      ),
//    ];
//  }
//
//  _bottomView(EpubViewPageViewModel model) {
//    showLog("EpubView :: _bottomView() :: ${pageController.page}");
//    return Column(
//      crossAxisAlignment: CrossAxisAlignment.end,
//      children: [
//        Opacity(
//          opacity: 0.88,
//          child: ValueListenableBuilder<bool>(
//              valueListenable: isBookmark,
//              builder: (context, value, child) {
//                return IconButton(
//                  icon: Icon(value ? Icons.bookmark : Icons.bookmark_border,
//                      color: Colors.green, size: 26),
//                  onPressed: () async {
//                    if (!isBookmark.value) {
//                      await model.addBookmark(
//                          pageController.page.toInt(),
//                          DateTime.now().toString(),
//                          widget
//                              .arguments
//                              .bookAnalyser
//                              .tableOfContentItemList[
//                          pageController.page.toInt()]
//                              .value);
//                    } else {
//                      await model.deleteBookmark(pageController.page.toInt());
//                    }
//                    isBookmark.value = !isBookmark.value;
//                  },
//                );
//              }),
//        ),
//        Opacity(
//          opacity: 0.88,
//          child: Container(
//            width: CustomAppTheme.fullWidth(context),
//            height: 80,
//            decoration: BoxDecoration(
//              color: Colors.white,
//              boxShadow: [
//                BoxShadow(
//                  offset: Offset(0, 3),
//                  blurRadius: 3,
//                )
//              ],
//            ),
//            child: Row(
//              children: [
//                Material(
//                  shape: CircleBorder(),
//                  child: InkWell(
//                    borderRadius: BorderRadius.circular(50),
//                    onTap: () {
//                      pageController.animateToPage(
//                          pageController.page.toInt() - 1,
//                          duration: Duration(milliseconds: 500),
//                          curve: Curves.easeInOut);
//                    },
//                    child: Padding(
//                      padding:
//                      const EdgeInsets.fromLTRB(18.0, 12.0, 12.0, 12.0),
//                      child: Icon(Icons.arrow_back_ios),
//                    ),
//                  ),
//                ),
//                Expanded(
//                  child: Container(
//                    height: 15,
//                    child: ValueListenableBuilder<int>(
//                        valueListenable: currentPage,
//                        builder: (context, value, child) {
//                          return Slider(
//                            value: value.toDouble() + 1.0,
//                            min: 1,
//                            max: widget.arguments.bookAnalyser
//                                .bookReadingOrdersMap.entries.length
//                                .toDouble(),
//                            divisions: widget.arguments.bookAnalyser
//                                .bookReadingOrdersMap.entries.length ==
//                                1
//                                ? 1
//                                : widget.arguments.bookAnalyser
//                                .bookReadingOrdersMap.entries.length -
//                                1,
//                            activeColor: Colors.blue,
//                            inactiveColor: Colors.grey.withOpacity(0.4),
//                            //label: '${valueHolder.round()}',
//                            onChanged: (double newValue) {},
//                          );
//                        }),
//                  ),
//                ),
//                Row(
//                  children: [
//                    Container(
//                      //color: Colors.red,
//                      child: Padding(
//                        padding: const EdgeInsets.only(left: 15.0),
//                        child: ValueListenableBuilder<int>(
//                            valueListenable: currentPage,
//                            builder: (context, value, child) {
//                              return Text(
//                                '${value + 1}/${widget.arguments.bookAnalyser.bookReadingOrdersMap.length}',
//                                style: TextStyle(fontSize: 16),
//                              );
//                            }),
//                      ),
//                    ),
//                    SizedBox(width: 2),
//                    Material(
//                      child: InkWell(
//                        borderRadius: BorderRadius.circular(50),
//                        onTap: () {
//                          pageController.animateToPage(
//                              pageController.page.toInt() + 1,
//                              duration: Duration(milliseconds: 500),
//                              curve: Curves.easeInOut);
//                        },
//                        child: Padding(
//                          padding: const EdgeInsets.all(13.0),
//                          child: Icon(Icons.arrow_forward_ios),
//                        ),
//                      ),
//                    ),
//                  ],
//                ),
//              ],
//            ),
//          ),
//        ),
//      ],
//    );
//  }
//
//  void _showPopupMenu() async {
//    var selectedItem = await showMenu(
//      context: context,
//      position:
//      RelativeRect.fromLTRB(MediaQuery.of(context).size.width, 85, 0, 0),
//      items: [
//        PopupMenuItem<String>(
//          height: 37,
//          child: const Text('Search'),
//          value: 'Search',
//        ),
//        PopupMenuItem<String>(
//          height: 37,
//          child: const Text('Contents'),
//          value: 'Contents',
//        ),
//        PopupMenuItem<String>(
//          height: 37,
//          child: const Text('Bookmarks'),
//          value: 'Bookmarks',
//        ),
//        PopupMenuItem<String>(
//          height: 37,
//          child: const Text('Notes'),
//          value: 'Notes',
//        ),
//        PopupMenuItem<String>(
//          height: 37,
//          child: const Text('Highlights'),
//          value: 'Highlights',
//        ),
//      ],
//      elevation: 8.0,
//    );
//    int navigationPageNumber;
//    if (selectedItem == 'Search') {
//      showSearch(
//          context: context,
//          delegate: SearchTextOnBookPage(
//              rootPath: widget.arguments.bookAnalyser.rootPath,
//              path: widget.arguments.bookAnalyser.bookReadingOrdersMap.entries
//                  .toList()[pageController.page.toInt()]
//                  .value,
//              aelId: widget.arguments.bookAnalyser.aelId));
//    } else if (selectedItem == 'Contents') {
//      panelController.show();
//    } else if (selectedItem == 'Bookmarks') {
//      var pageNumber = await Navigator.of(context).push(new MaterialPageRoute(
//          builder: (BuildContext context) {
//            return BookmarkListDialog(
//                bookAnalyser: widget.arguments.bookAnalyser);
//          },
//          fullscreenDialog: true));
//      if (pageNumber != null) navigationPageNumber = pageNumber;
//    } else if (selectedItem == 'Notes') {
//      var pageNumber = await Navigator.of(context).push(new MaterialPageRoute(
//          builder: (BuildContext context) {
//            return NotesListDialogView(
//                bookAnalyser: widget.arguments.bookAnalyser);
//          },
//          fullscreenDialog: true));
//      if (pageNumber != null) navigationPageNumber = int.parse(pageNumber);
//    } else if (selectedItem == 'Highlights') {
//      var pageNumber = await Navigator.of(context).push(new MaterialPageRoute(
//          builder: (BuildContext context) {
//            return HighlightsListDialogView(
//                bookAnalyser: widget.arguments.bookAnalyser);
//          },
//          fullscreenDialog: true));
//      if (pageNumber != null) navigationPageNumber = int.parse(pageNumber);
//    }
//    if (navigationPageNumber != null)
//      pageController.animateToPage(navigationPageNumber,
//          duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
//  }
//}
//
//class EpubPageView extends StatefulWidget {
//  final Key key;
//  final int currentPage;
//  final String bookId;
//  final String rootPath;
//  final String path;
//  final String fileKey;
//  final int drmBook;
//  final Function(bool value) onSwipeChanged;
//
//  EpubPageView({
//    this.key,
//    this.currentPage,
//    this.bookId,
//    this.rootPath,
//    this.path,
//    this.fileKey,
//    this.drmBook,
//    this.onSwipeChanged,
//  }) : super(key: key);
//
//  @override
//  EpubPageViewState createState() => EpubPageViewState();
//}
//
//class EpubPageViewState extends State<EpubPageView> {
//  //WebViewController _webController;
//
//  InAppWebViewController _webController1;
//  double webViewHeight = 100;
//  bool isAbleToLoad = false;
//  int oldScrollValue = 0;
//  TextEditingController _textEditingController = TextEditingController();
//
//  @override
//  void initState() {
//    super.initState();
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    return Container(
//      color: Colors.white,
//      child: BaseWidget<EpubViewPageViewModel>(
//        model: EpubViewPageViewModel(
//            ulektzApis: Provider.of(context), bookId: widget.bookId),
//        builder: (context, model, child) {
//          return webView2(model);
//        },
//      ),
//    );
//    //return webView2();
//  }
//
//  webView2(EpubViewPageViewModel model) {
//    return FutureBuilder<String>(
//        future: DecryptFile().html(
//            drmBook: widget.drmBook,
//            key: '${widget.fileKey}AelCreaM',
//            filePath: File('${widget.rootPath}/${widget.path}').path,
//            rootPath: File('${widget.rootPath}').path),
//        builder: (context, snapshot) {
//          if (snapshot.hasData) {
//            showLog(
//                "EpubView :: webView2() :: URL :: file://${widget.rootPath}/sample.xhtml");
//            return InAppWebView(
//              /*gestureRecognizers: {
//                Factory<TapGestureRecognizer>(() => TapGestureRecognizer()
//                  ..onTap = () {
//                    showLog(
//                        "EpubView :: webView2() :: gestureRecognizers() onTap");
//                  }
//                  ..onTapDown = (tap) {
//                    showLog(
//                        "EpubView :: webView2() :: gestureRecognizers() onTapDown");
//                    _webController1.loadUrl(url: "javascript:android.selection.longTouch();");
//                  })
//              },*/
//              /*onLongPressHitTestResult: (InAppWebViewController controller,
//                  InAppWebViewHitTestResult hitTestResult) async {
//                showLog(
//                    "EpubView :: webView2() :: gestureRecognizers() onLongPressHitTestResult");
////                var result = await _webController1.evaluateJavascript(
////                    source: "javascript:android.selection.longTouch();");
////                var result = await _webController1.loadUrl(
////                    url: "javascript:android.selection.longTouch();");
//                showLog(
//                    "EpubView :: webView2() :: gestureRecognizers() onLongPressHitTestResult :: ");
//              },*/
//              /*gestureRecognizers: Set()
//                ..add(Factory<TapGestureRecognizer>(() => TapGestureRecognizer()
//                  ..onTapDown = (tap) {
//                    showLog("EpubView :: webView2() :: gestureRecognizers() onTapDown");
//                    //_webController.loadUrl("javascript:android.selection.longTouch();");
//                  })),*/
//              onScrollChanged:
//                  (InAppWebViewController controller, int x, int y) {
//                if (oldScrollValue > y)
//                  widget.onSwipeChanged(true); // up
//                else
//                  widget.onSwipeChanged(false); // down
//                oldScrollValue = y;
//              },
//              androidOnScaleChanged: (InAppWebViewController controller,
//                  double oldScale, double newScale) {
//                widget.onSwipeChanged(true);
//              },
//              contextMenu: ContextMenu(
//                options:
//                ContextMenuOptions(hideDefaultSystemContextMenuItems: true),
//                menuItems: [
//                  ContextMenuItem(
//                    androidId: 1,
//                    iosId: '2',
//                    title: 'Highlight',
//                    action: () => _addHighlight(model),
//                  ),
//                  ContextMenuItem(
//                    androidId: 3,
//                    iosId: '4',
//                    title: 'Note',
//                    action: () => _showAddOrEditNotesDialog(model),
//                  )
//                ],
//              ),
//              //initialUrl: 'data:text/html;base64,${base64Encode(const Utf8Encoder().convert(snapshot.data))}',
////              initialData: InAppWebViewInitialData(
////                  //data: Uri.dataFromString(snapshot.data).toString()
////                  data: snapshot.data),
//              //initialUrl: 'https://flutter.io/',
//              //initialUrl: "file:///android_asset/flutter_assets/assets/test.html",
//              //initialUrl: "file:///android_asset/flutter_assets/assets/java_script/css/ch01.xhtml",
//              //webView.loadUrl("file:///android_asset/flutter_assets/" + url);
//              //initialUrl: 'file://${widget.rootPath}/sample.xhtml',
//              initialUrl: snapshot.data,
//              //initialData: InAppWebViewInitialData(data: javaScriptSampleCode),
//              initialOptions: InAppWebViewGroupOptions(
//                android: AndroidInAppWebViewOptions(
//                  allowFileAccess: true,
//                  allowContentAccess: true,
//                  allowFileAccessFromFileURLs: true,
//                  allowUniversalAccessFromFileURLs: true,
//                  //forceDark: AndroidForceDark.FORCE_DARK_ON,
//                  //blockNetworkImage: true
//                ),
//                crossPlatform: InAppWebViewOptions(
//                  useOnLoadResource: true,
//                  horizontalScrollBarEnabled: false,
//                  verticalScrollBarEnabled: false,
//                  debuggingEnabled: true,
//                  javaScriptEnabled: true,
//                  //minimumFontSize: 20,
//                  preferredContentMode: UserPreferredContentMode.MOBILE,
//                ),
//              ),
//              onWebViewCreated: (InAppWebViewController controller) async {
//                _webController1 = controller;
//                showLog("EpubView :: onWebViewCreated() 1");
//                //await _webController1.injectJavascriptFileFromAsset(assetFilePath: 'assets/java_script/HighlightedString.js');
//                //_webController1.loadUrl(url: "javascript:(function(){setselectionrange(document.body,100,100,highlight,yellow);})()");
//                showLog("EpubView :: onWebViewCreated() 2");
//              },
//              onLoadStart: (InAppWebViewController controller, String url) {},
//              /*onConsoleMessage: (controller, consoleMessage) {
//                showLog("onConsoleMessage :: $consoleMessage");
//                // it will print: {message: {"bar":"bar_value","baz":"baz_value"}, messageLevel: 1}
//              },*/
//              onLoadStop:
//                  (InAppWebViewController controller, String url) async {
//                //await _webController1.loadUrl(url: Uri.dataFromString(snapshot.data).toString());
//
//                await _loadResources(model);
//                await _highlightText(model);
//                /* _webController1.addJavaScriptHandler(
//                    handlerName: 'handlerFooWithArgs',
//                    callback: (args) {
//                      // return data to JavaScript side!
//                      showLog(
//                          "EpubView :: webView2() :: onWebViewCreated() addJavaScriptHandler");
//                      //return {'bar': 'bar_value', 'baz': 'baz_value'};
//                    });*/
//                showLog("EpubView :: onLoadStop() ");
//              },
//            );
//          }
//          return Container(
//              color: Colors.white,
//              child: Center(child: CircularProgressIndicator()));
//        });
//  }
//
//  _loadResources(EpubViewPageViewModel model) async {
//    //showLog("EpubView :: onLoadStop() ");
////    for (String filePath in widget.imageFileList) {
////      _webController1.injectJavascriptFileFromUrl(
////          urlFile: File('${widget.rootPath}/$filePath').path);
////    }
//
////                _webController1.loadUrl(
////                    url:
////                        "javascript:(function(){setselectionrange(document.body,1131,1500,'highlight','yellow');})()");
//
//
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/HighlightedString.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/android.selection.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/jquery-3.4.1.min.js');
//
//    //String source = await rootBundle.loadString('assets/java_script/android.selection.js');
//    //await _webController1.evaluateJavascript(source: '''<script type='text/javascript'>$source</script>''');
//    //await _webController1.evaluateJavascript(source: javaScriptSampleCode);
//
//    /*await _webController1.addJavaScriptHandler(handlerName:'handlerFoo', callback: (args) {
//      // return data to JavaScript side!
//      showLog(
//          "EpubView :: webView2() :: onWebViewCreated() addJavaScriptHandler1");
//      return {
//        'bar': 'bar_value', 'baz': 'baz_value'
//      };
//    });
//
//    _webController1.evaluateJavascript(source: """
//    window.flutter_inappwebview.callHandler('handlerFoo', 'Text from Javascript').then(function(result) {
//      console.log(result);
//    });
//  """);*/
//
////    await _webController1.injectJavascriptFileFromAsset(
////        assetFilePath: 'assets/java_script/ael.js');
////    await _webController1.injectJavascriptFileFromAsset(
////        assetFilePath: 'assets/java_script/FixedlayoutSearch.js');
////    await _webController1.injectJavascriptFileFromAsset(
////        assetFilePath: 'assets/java_script/fixlayael.js');
////    await _webController1.injectJavascriptFileFromAsset(
////        assetFilePath: 'assets/java_script/HtmlPrefs.js');
////    await _webController1.injectJavascriptFileFromAsset(
////        assetFilePath: 'assets/java_script/scorm_12.js');
////    await _webController1.injectJavascriptFileFromAsset(
////        assetFilePath: 'assets/java_script/scorm_13.js');
////    await _webController1.injectJavascriptFileFromAsset(
////        assetFilePath: 'assets/java_script/searchselectedtext.js');
//
//    /*await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/Bridge.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/jsface.min.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/rangefix.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/rangy-classapplier.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/rangy-core.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/rangy-highlighter.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/rangy-serializer.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/js/readium-cfi.umd.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/css/Style.css');*/
//
//    showLog("EpubView :: onLoadStop() ${widget.rootPath}/css/common.css");
////    _webController1.injectCSSFileFromUrl(
////                    urlFile: '${widget.rootPath}/css/common.css');
//    //_webController1.loadFile(assetFilePath: '${widget.rootPath}/css/common.css');
//
//    // 1131 :: 1276
//  }
//
//  _highlightText(EpubViewPageViewModel model) async {
//    var highlightTextList =
//    await model.getHighlightAndNotesDetails(widget.currentPage);
//    for (var highlightText in highlightTextList) {
//      _webController1.loadUrl(
//          url:
//          "javascript:(function(){setselectionrange(document.body,${highlightText.startPos},${highlightText.endPos},'highlight','${highlightText.colorCode}');})()");
//    }
//  }
//
//  _addHighlight(EpubViewPageViewModel model) async {
//    var result = await _webController1.evaluateJavascript(
//        source: "javascript:android.selection.getSelectedTextRange();");
//    await model.addHighlight(
//        currentPageNumber: widget.currentPage,
//        statingPosition: result[0],
//        endingPosition: result[1],
//        selectedText: await _webController1.getSelectedText(),
//        bookId: widget.bookId,
//        timeStamp: DateTime.now().toString(),
//        highlightType: HighlightType.Highlight.name,
//        noteTitle: '',
//        colorCode: 'yellow',
//        pageNumber: widget.currentPage);
//    _webController1.loadUrl(
//        url:
//        "javascript:(function(){setselectionrange(document.body,${result[0]},${result[1]},'highlight','yellow');})()");
//    //_webController1.loadUrl(url: "document.execCommand( 'underline',false,null);");
//    /*_webController1.loadUrl(
//        url: "window.TextSelection.style.textDecoration = 'underline'");*/
//    /* _webController1.loadUrl(
//        url: "javascript: documenteditor.editor.toggleBold()");*/
//    //document.getElementById(txt).style.textDecoration = 'underline'
//  }
//
//  _addNotes(EpubViewPageViewModel model, String selectedText, String title,
//      List<dynamic> result) async {
//    /*var result = await _webController1.evaluateJavascript(
//        source: "javascript:android.selection.getSelectedTextRange();");*/
//    await model.addHighlight(
//        currentPageNumber: widget.currentPage,
//        statingPosition: result[0],
//        endingPosition: result[1],
//        selectedText: selectedText,
//        bookId: widget.bookId,
//        timeStamp: DateTime.now().toString(),
//        highlightType: HighlightType.Notes.name,
//        noteTitle: title,
//        colorCode: 'Aquamarine',
//        pageNumber: widget.currentPage);
//    _webController1.loadUrl(
//        url:
//        "javascript:(function(){setselectionrange(document.body,${result[0]},${result[1]},'highlight','Aquamarine');})()");
//  }
//
//  _showAddOrEditNotesDialog(EpubViewPageViewModel model,
//      {bool forEdit = false}) async {
//    ValueNotifier<bool> isError = ValueNotifier(false);
//    var result = await _webController1.evaluateJavascript(
//        source: "javascript:android.selection.getSelectedTextRange();");
//    var selectedText = await _webController1.getSelectedText();
//    await showDialog<void>(
//      context: context,
//      barrierDismissible: true,
//      builder: (BuildContext dialogContext) {
//        return Dialog(
//          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//          child: Padding(
//            padding: const EdgeInsets.only(
//                top: 10.0, left: 16.0, right: 10.0, bottom: 4.0),
//            child: Container(
//              child: Column(
//                mainAxisSize: MainAxisSize.min,
//                crossAxisAlignment: CrossAxisAlignment.start,
//                children: [
//                  Row(
//                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                    children: [
//                      Padding(
//                        padding: const EdgeInsets.only(left: 2.0),
//                        child: Text(
//                          forEdit ? 'Edit Notes' : 'Add Notes',
//                          textAlign: TextAlign.center,
//                          style: TextStyle(
//                              fontSize: 23, fontWeight: FontWeight.w500),
//                        ),
//                      ),
//                      InkWell(
//                        onTap: () => Navigator.pop(context),
//                        child: Padding(
//                          padding: const EdgeInsets.all(8.0),
//                          child: Icon(Icons.close),
//                        ),
//                      )
//                    ],
//                  ),
//                  SizedBox(height: 5),
//                  Padding(
//                    padding: const EdgeInsets.only(right: 6.0),
//                    child: Container(
//                      height: 100,
//                      width: double.infinity,
//                      decoration: BoxDecoration(
//                          color: lightIconBackgroundColor,
//                          borderRadius: BorderRadius.circular(8),
//                          border: Border.all(width: 0.2, color: Colors.black)),
//                      child: Padding(
//                        padding: const EdgeInsets.only(top: 8.0, bottom: 10.0),
//                        child: SingleChildScrollView(
//                          child: Padding(
//                            padding:
//                            const EdgeInsets.fromLTRB(14.0, 4.0, 12.0, 4.0),
//                            child: Text(
//                              selectedText,
//                              style: TextStyle(fontSize: 15),
//                            ),
//                          ),
//                        ),
//                      ),
//                    ),
//                  ),
//                  SizedBox(height: 15),
//                  Padding(
//                    padding: const EdgeInsets.only(left: 3.0),
//                    child: TextFormField(
//                      controller: _textEditingController,
//                      style:
//                      TextStyle(fontSize: 19, fontWeight: FontWeight.w300),
//                      maxLines: null,
//                      decoration: InputDecoration.collapsed(
//                        hintText: 'Enter Title',
//                        hintStyle: TextStyle(
//                            fontSize: 19, fontWeight: FontWeight.w300),
//                      ),
//                      onChanged: (String value) {
//                        //_validateDescriptionText(value, model);
//                      },
//                    ),
//                  ),
//                  SizedBox(height: 25),
//                  ValueListenableBuilder<bool>(
//                    valueListenable: isError,
//                    builder: (context, value, child) {
//                      return value
//                          ? Padding(
//                        padding: const EdgeInsets.only(left: 3.0),
//                        child: Text(
//                          "Please enter notes title",
//                          style: TextStyle(
//                            color: Colors.red,
//                            fontSize: 12,
//                          ),
//                        ),
//                      )
//                          : SizedBox();
//                    },
//                  ),
//                  SizedBox(height: 10),
//                  Container(
//                    width: double.infinity,
//                    height: 43,
//                    child: Padding(
//                      padding: const EdgeInsets.only(right: 3.0),
//                      child: CustomRaisedButton(
//                        text: 'SAVE',
//                        borderRadius: 7.6,
//                        onPressed: () async {
//                          if (_textEditingController.text.isNotEmpty) {
//                            await _addNotes(model, selectedText,
//                                _textEditingController.text, result);
//                            Navigator.pop(context);
//                          } else {
//                            isError.value = true;
//                          }
//                        },
//                      ),
//                    ),
//                  ),
//                  forEdit
//                      ? Column(
//                    children: [
//                      SizedBox(height: 10),
//                      Container(
//                        width: double.infinity,
//                        height: 42,
//                        child: Padding(
//                          padding: const EdgeInsets.only(right: 3.0),
//                          child: FlatButton(
//                            shape: RoundedRectangleBorder(
//                              borderRadius: BorderRadius.circular(7.6),
//                            ),
//                            color: Theme.of(context).hoverColor,
//                            child: Text(
//                              "DELETE",
//                              style: TextStyle(
//                                  fontSize: 16.2, color: primaryColor),
//                            ),
//                            onPressed: () async {
//                              Navigator.pop(context);
//                            },
//                          ),
//                        ),
//                      ),
//                    ],
//                  )
//                      : SizedBox(),
//                  SizedBox(height: 12),
//                ],
//              ),
//            ),
//          ),
//        );
//      },
//    );
//    _textEditingController.text = '';
//  }
//
//  /*webView1() {
//    return FutureBuilder<String>(
//      future: DecryptFile().html(
//        key: '${widget.fileKey}AelCreaM',
//        filePath: File('${widget.rootPath}/${widget.path}').path,
//        rootPath: widget.rootPath,
//      ),
//      builder: (context, snapshot) {
//        if (snapshot.hasData) {
//          showLog("EpubView :: ");
//          return WebView(
//            javascriptMode: JavascriptMode.unrestricted,
//            gestureRecognizers: Set()
//              ..add(Factory<TapGestureRecognizer>(() => TapGestureRecognizer()
//                ..onTapDown = (tap) {
//                  print("This one prints");
//                  _webController
//                      .loadUrl("javascript:android.selection.longTouch();");
//                })),
//            //initialData: WebDa(data),
////            initialUrl: //Uri.dataFromString(htmlData, mimeType: 'text/javascript').toString(),
////                'data:text/html;base64,${base64Encode(const Utf8Encoder().convert(snapshot.data))}',
//          initialUrl: '${widget.rootPath}/sample.xhtml',
//
//            onWebViewCreated: (WebViewController webViewController) async {
//              _webController = webViewController;
//              final uri = Uri.directory("${widget.rootPath}/sample.xhtml");
//              final uriString = uri.toString().substring(0, uri.toString().length - 1); /// Remove final slash symbol
//              showLog("EpubView :: onWebViewCreated() $uriString");
//              _webController.loadUrl(uriString);
//            },
//            onPageFinished: (some) async {
////              double height = double.tryParse(
////                  await _webController.evaluateJavascript(
////                      "document.documentElement.scrollHeight;"));
////              showLog("NewsDetailsPage :: Webview :: $height");
//
//              //_webController.loadUrl(Uri.dataFromString(data, mimeType: 'text/javascript').toString());
//              //_webController.loadUrl(data);
//              //_webController.evaluateJavascript(Uri.dataFromString(data, mimeType: 'text/javascript').toString());
//              //_webController.evaluateJavascript(data);
//              //_webController.evaluateJavascript(data);
//              // _webController.loadData(Uri.dataFromString(data, mimeType: 'text/javascript').toString());
//              var url = await _webController.currentUrl();
//              showLog("EpubView :: onPageFinished() $url");
//              var matchCase = false; // default false
//              var searchUpward = false; // default false
//              var wrapAround = false; // default false
//              var wholeWord = false; // default false
//              var searchInFrames = false; // default false
//              var showDialog = false; // default false
//              _webController.evaluateJavascript(
//                  'self.find("the",$matchCase,$searchUpward,$wrapAround,$wholeWord,$searchInFrames,$showDialog)');
//            },
//            navigationDelegate: (NavigationRequest request) {
//              FlutterWebBrowser.openWebPage(
//                  url: request.url, androidToolbarColor: Colors.white);
//              return NavigationDecision.prevent;
//            },
//          );
//        }
//        return CircularProgressIndicator();
//      },
//    );
//  }*/
//
//  /*webView3() {
//    return FutureBuilder<String>(
//        future: DecryptFile().run(
//            key: '${widget.fileKey}AelCreaM',
//            filePath: File('${widget.rootPath}/${widget.path}').path),
//        builder: (context, snapshot) {
//          if (snapshot.hasData) {
//            return WebviewScaffold(
//              url: 'data:text/html;base64,${base64Encode(const Utf8Encoder().convert(snapshot.data))}',
//              //javascriptChannels: jsChannels,
//              mediaPlaybackRequiresUserGesture: false,
//              appBar: AppBar(
//                title: const Text('Widget WebView'),
//              ),
//              withZoom: true,
//              withLocalStorage: true,
//              withLocalUrl: true,
//              hidden: true,
//              allowFileURLs: true,
//              initialChild: Container(
//                color: Colors.redAccent,
//                child: const Center(
//                  child: Text('Waiting.....'),
//                ),
//              ),
//            );
//          }
//          return CircularProgressIndicator();
//        });
//  }*/
//
//  Future<String> getFileData(String path) async {
//    return await rootBundle.loadString(path);
//  }
//}
//
//class SearchTextOnBookPage extends SearchDelegate {
//  String rootPath;
//  String path;
//  String aelId;
//
//  SearchTextOnBookPage({
//    this.rootPath,
//    this.path,
//    this.aelId,
//    String hintText,
//  }) : super(
//    searchFieldLabel: hintText,
//    keyboardType: TextInputType.text,
//    textInputAction: TextInputAction.search,
//  );
//
//  GlobalKey<EpubPageViewState> globalKey = GlobalKey<EpubPageViewState>();
//
//  @override
//  Widget buildLeading(BuildContext context) {
//    return IconButton(
//      icon: AnimatedIcon(
//        icon: AnimatedIcons.menu_arrow,
//        color: Colors.black,
//        progress: transitionAnimation,
//      ),
//      onPressed: () {
//        close(context, null);
//      },
//    );
//  }
//
//  epubPage() {
//    showLog("SearchTextOnBookPage :: buildSuggestions() $query");
//    if (globalKey.currentState != null) {
//      if (query.length >= 3)
//        globalKey.currentState._webController1.findAllAsync(find: query);
//      else
//        globalKey.currentState._webController1.clearMatches();
//    }
//    return EpubPageView(
//      key: globalKey,
//      rootPath: rootPath,
//      path: path,
//      fileKey: aelId,
//      //cssFileList: widget.bookAnalyser.cssFileList,
//      //imageFileList: widget.bookAnalyser.imageFileList,
//      onSwipeChanged: (bool value) {
//        //isVisible.value = value;
//      },
//    );
//  }
//
//  @override
//  Widget buildResults(BuildContext context) {
//    /*showLog("SearchTextOnBookPage :: buildResults() $query");
//    if(globalKey.currentState._webController1 != null) {
//      if (query.length >= 3)
//        globalKey.currentState._webController1.findAllAsync(find: query);
//      else
//        globalKey.currentState._webController1.clearMatches();
//    }*/
//    return epubPage();
//  }
//
//  @override
//  Widget buildSuggestions(BuildContext context) {
//    return epubPage();
//  }
//
//  @override
//  List<Widget> buildActions(BuildContext context) => [
//    Padding(
//      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
//      child: Material(
//        shape: CircleBorder(),
//        //color: Color(0xffF1F2F6),
//        color: Theme.of(context).hoverColor,
//        child: InkWell(
//          borderRadius: BorderRadius.circular(50),
//          onTap: query.length >= 3
//              ? () async {
//            globalKey.currentState._webController1
//                .findNext(forward: true);
//          }
//              : null,
//          splashColor: Colors.grey.withOpacity(0.5),
//          child: Padding(
//            padding: const EdgeInsets.all(8.0),
//            child: Center(
//              child: Icon(
//                Icons.arrow_downward,
//                color: query.length >= 3 ? Colors.black : Colors.grey,
//              ),
//            ),
//          ),
//        ),
//      ),
//    ),
//    Padding(
//      padding: const EdgeInsets.only(
//          top: 8.0, bottom: 8.0, left: 8.0, right: 8.0),
//      child: Material(
//        shape: CircleBorder(),
//        //color: Color(0xffF1F2F6),
//        color: Theme.of(context).hoverColor,
//        child: InkWell(
//          borderRadius: BorderRadius.circular(50),
//          onTap: query.length >= 3
//              ? () async {
//            globalKey.currentState._webController1
//                .findNext(forward: false);
//          }
//              : null,
//          splashColor: Colors.grey.withOpacity(0.5),
//          child: Padding(
//            padding: const EdgeInsets.all(8),
//            child: Center(
//              child: Icon(
//                Icons.arrow_upward,
//                color: query.length >= 3 ? Colors.black : Colors.grey,
//              ),
//            ),
//          ),
//        ),
//      ),
//    ),
//  ];
//}
//
//enum HighlightType {
//  Highlight,
//  Notes,
//}
//
//extension HighlightTypeExtension on HighlightType {
//  static const positions = {
//    HighlightType.Highlight: 'highlight',
//    HighlightType.Notes: 'notes',
//  };
//
//  String get name => positions[this];
//}
//
//class EpubViewArguments {
//  EpubBookAnalyser bookAnalyser;
//  int initialPage;
//
//  EpubViewArguments({this.bookAnalyser, this.initialPage});
//}
//
//var htmlData = '''<?xml version="1.0" encoding="UTF-8"?>
//<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
//<head>
//<title>Book</title>
//<link type="text/css" href="css/common.css" media="all" rel="stylesheet"/>
//<meta name="viewport" content="width=750px, height=670px"/>
//</head>
//<body style="width:device-width;height:670px;text-align:justify; ">
//<div style="padding:5%; border:5px solid #4365B1;">
//<p class="center" style="margin-top:50px;"><img src="images/ulektz_logo.png" alt="image"/></p>
//<p class="center" style="font-size:16px;">Book ID : ANU-MA6151-001-2013-V3-22102016</p>
//<p class="center" style="margin-top:80px; background:#4365B1; color:#FFF; padding:5px 0; font-size:30px; font-weight:bold;"> MATHEMATICS-I<br/>MA6151<br/> </p>
//<p style=" margin-top:50px; font-size:19px;" class="center">This book has been prepared as per Anna University syllabus, 2013 regulation.</p>
//<p style="font-size:8pt;margin-top:50px;"><b>Disclaimer:</b><br/>
//This book is created by a team of Subject Matter Experts (SMEs) having rich experience in teaching and writing educational books. This book is the exclusive property of uLektz Learning Private Limited, and is protected by copyright and other intellectual property laws.
//This book may have certain videos, which are provided as references from reliable third-party sources for extended learning. uLektz Learning Private Limited does not own or host these reference videos, and assumes no responsibility or liability over the quality, accuracy and reliability of the content presented in the videos.</p>
//</div>
//</body>
//</html>''';
//
//var javascriptData = "javascript:{" +
//    "var script = document.createElement('script');" +
//    "script.type = 'text/javascript';" +
//    //"script.src = 'file:///android_asset/jquery-3.4.1.min.js';" +
//    "script.src = 'file:///android_asset/flutter_assets/jquery-3.4.1.min.js';" +
//    "document.getElementsByTagName('head').item(0).appendChild(script);" +
//    "" +
//    "var script = document.createElement('script');" +
//    "script.type = 'text/javascript';" +
//    //"script.src = 'file:///android_asset/HighlightedString.js';" +
//    "script.src = 'file:///android_asset/flutter_assets/HighlightedString.js';" +
//    "document.getElementsByTagName('head').item(0).appendChild(script);" +
//    "" +
//    "var script = document.createElement('script');" +
//    "script.type = 'text/javascript';" +
//    //"script.src = 'file:///android_asset/android.selection.js';" +
//    "script.src = 'file:///android_asset/flutter_assets/android.selection.js';" +
//    "document.getElementsByTagName('head').item(0).appendChild(script); };";
//
//var df = '''<?xml version="1.0" encoding="UTF-8"?>
//<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
//<head>
//<title>Book</title>
//<link type="text/css" href="css/common.css" media="all" rel="stylesheet"/>
//<meta name="viewport" content="width=750px, height=670px"/>
//</head>
//<body style="width:750px;height:670px;text-align:justify;">
//<div style=" padding:5%;">
//<p class="Answer Tps"></p>
//
//<p class="Topics"><a id="UNIT_01_06">1.6 Reduction of a quadratic form to canonical form by orthogonal transformation</a></p>
//<p><span style="font-weight:bold;color:#000000;">Quadratic form</span></p>
//<p><span style="color:#000000;">A quadratic form is a homogeneous polynomial of degree two. The following are quadratic forms in one, two and three variables</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">F(x) </span><span style="color:#000000;">= ax</span><span style="color:#000000;vertical-align: super">2</span></p>
//<p><span style="color:#000000;">F(x,y) = ax</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + by</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + cxy</span><span style="color:#000000;"> </span></p>
//<p><span style="color:#000000;">F(x,y,z) = ax</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + by</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + cz</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + dxy + exz + fyz</span></p>
//<p><span style="color:#000000;">The polynomial consists of squared terms for each of the variables plus cross-products terms for all </span><span style="color:#000000;">the </span><span style="color:#000000;">combinations of the variables.</span></p>
//<p><span style="color:#000000;">Quadratic forms occur in many branches of m</span><span style="color:#000000;">athematics and its applications. They are encountered in the theory of numbers in crystallography in the study of surfaces in analytic geometry</span><span style="color:#000000;"> </span><span style="color:#000000;">and in various problems of physics and mechanics.</span></p>
//<p><span class="SubTopics">Problems</span></p>
//<p><span style="font-weight:bold;color:#000000;">1. </span><span style="font-weight:bold;color:#000000;">Let us solve the quadratic form 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;"> –2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;">.</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;">Given:</span></p>
//<p><span style="color:#000000;">The equation is given by </span><span style="color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> –2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Formula to be used:</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A – λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the minors of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = |A|</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image190.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step1</span><span style="color:#000000;">: </span></p>
//<p><span style="color:#000000;">The m</span><span style="color:#000000;">atrix of the Q.F is</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image191.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 2</span><span style="color:#000000;">:</span><span style="color:#000000;"> </span></p>
//<p><span style="color:#000000;">To find the characteristic equation of A.</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A – λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">(i.e) λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">λ – S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Where</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">= 0 + 0 + 0 = 0</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the minors of the main di</span><span style="color:#000000;">agonal elements</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image192.png"/></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = |A| = 0 – 1 – 1 = – 2</span></p>
//<p><span style="color:#000000;">∴ The characteristic equation of A is λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> + 0λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> – 3λ + 2 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 3:</span><span style="font-weight:bold;color:#000000;"> </span></p>
//<p><span style="color:#000000;">To solve the characteristic equation,</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 3λ + 2 = 0</span></p>
//<p><span style="color:#000000;">If λ = 1, then λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 3λ + 2 = 0</span></p>
//<p><span style="color:#000000;">∴ λ = 1 is a root</span></p>
//<p><span style="color:#000000;">(∵ The sum of co-eff. is 1 – 3 + 2 = </span><span style="color:#000000;">0)</span></p>
//<p><span style="color:#000000;">By synthetic division</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image193.png"/></p>
//<p><span style="color:#000000;">Other roots are given by λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + λ – 2 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">(λ + 2) (λ – 1) = 0</span></p>
//<p><span style="color:#000000;">(i.e) λ = 1, λ = – 2</span></p>
//<p><span style="color:#000000;">Hence, the eigen values are 1,1,–2.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 4:</span><span style="font-weight:bold;color:#000000;"> </span></p>
//<p><span style="color:#000000;">To find the eigen vector.</span></p>
//<p><span style="color:#000000;">To get the eigen vector, solve (A – λI)X = 0</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image194.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i) </span><span style="color:#000000;">W</span><span style="color:#000000;">hen λ = –2, we ge</span><span style="color:#000000;">t</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image195.png"/></p>
//<p><span style="color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">+ x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">......</span><span style="color:#000000;">.(1)</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2 </span><span style="color:#000000;">–</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3 </span><span style="font-weight:bold;color:#000000;">=</span><span style="color:#000000;"> 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">.......(</span><span style="color:#000000;">2)</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> –</span><span style="color:#000000;"> </span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2 x</span><span style="color:#000000;vertical-align: sub">3 </span><span style="color:#000000;">= 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">.......</span><span style="color:#000000;">.(3)</span></p>
//<p><span style="color:#000000;">Solving (1) and (2) by rule of cross multiplication, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image196.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image197.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii)</span><span style="color:#000000;"> </span><span style="color:#000000;">W</span><span style="color:#000000;">hen λ = 1 we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image198.png"/></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> </span><span style="color:#000000;">+ x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> =0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">.....</span><span style="color:#000000;">.(4)</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> –x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">......</span><span style="color:#000000;">(5)</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> –x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> =</span><span style="color:#000000;"> </span><span style="color:#000000;">0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">...</span><span style="color:#000000;">.....</span><span style="color:#000000;">(6)</span></p>
//<p><span style="color:#000000;">Solving (4), (5) and (6) are same equations.</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2 </span><span style="color:#000000;">– x</span><span style="color:#000000;vertical-align: sub">3 </span><span style="color:#000000;">= 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">P</span><span style="color:#000000;">ut x</span><span style="color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">= 0 ⇒x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3 </span><span style="color:#000000;">= 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = x</span><span style="color:#000000;vertical-align: sub">3</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image199.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image200.png"/></p>
//<p><span style="color:#000000;">To find the third eigen vecto</span><span style="color:#000000;">r orthogonal to X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> and X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> since the matrix A is symmetric</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">–l + m + n = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">.......</span><span style="color:#000000;">..(7)</span></p>
//<p><span style="color:#000000;">[∵ X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">, X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> are orthogonal to each other.]</span></p>
//<p><span style="color:#000000;">l + 0m + n = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">........</span><span style="color:#000000;">..(8)</span></p>
//<p><span style="color:#000000;">Solving (7) and (8) by rule of cross multiplication, we get,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image201.png"/></p>
//<p><span style="color:#000000;">Hence, the correspondin</span><span style="color:#000000;">g eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image202.jpeg"/></p>
//<p><span style="color:#000000;">∴ Eigen vector matrix</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image203.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 5:</span><span style="color:#000000;"> Form </span><span style="color:#000000;">n</span><span style="color:#000000;">ormalized matrix N and f</span><span style="color:#000000;">ind N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image204.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 6:</span><span style="color:#000000;"> </span><span style="color:#000000;"> </span><span style="color:#000000;">Find AN</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image205.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image206.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 7:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Calculate D = N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AN</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image207.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 8</span><span style="color:#000000;">:</span><span style="color:#000000;"> </span><span style="color:#000000;">Canonical form is (y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">,</span><span style="color:#000000;vertical-align: sub"> </span><span style="color:#000000;">y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">, y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;">) (D)</span><span style="font-weight:bold;color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image208.jpeg"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image209.png"/></p>
//<p><span style="color:#000000;">= –2y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">2 </span><span style="color:#000000;">+ y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> +</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 9:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Nature of the Q.F</span></p>
//<p><span style="color:#000000;">Since Q.F contains positive and negative terms.</span></p>
//<p><span style="color:#000000;">∴ Q.F. is said to be indefinite.</span></p>
//<p><span style="font-weight:bold;color:#000000;">2. </span><span style="font-weight:bold;color:#000000;">Let us see the canonical form of Q = x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> + 3y</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> + 3z</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> – 2yz.</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;">Given:</span></p>
//<p><span style="color:#000000;">The equation is given by,</span><span style="color:#000000;"> </span><span style="color:#000000;">Q = x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 3y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 3z</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – 2yz.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Formula to be used:</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A – λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the minors of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = |A|</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image210.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 1:</span></p>
//<p><span style="color:#000000;">The matrix of the </span><span style="color:#000000;">q</span><span style="color:#000000;">uadratic </span><span style="color:#000000;">f</span><span style="color:#000000;">orm is </span><img src="images/MA6151_MATHEMATICS-I_image211.jpeg"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image212.jpeg"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 2</span><span style="font-weight:bold;color:#000000;">:</span></p>
//<p><span style="color:#000000;">To find the characteristic equation of A. The characteristic equation of A is | A – λI| = 0.</span></p>
//<p><span style="color:#000000;">i. e., λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">λ – S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Where</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = Sum of the main diagonal el</span><span style="color:#000000;">ements</span></p>
//<p><span style="color:#000000;">= 1 + 3 + 3 = 7</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = Sum of the minors of the main diagonal elements</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image213.jpeg"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image214.jpeg"/></p>
//<p><span style="color:#000000;">∴ The characteristic equation is λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 7λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 14λ – 8 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 3:</span></p>
//<p><span style="color:#000000;">To solve the characte</span><span style="color:#000000;">ristic equation λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 7λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 14λ – 8 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i) </span><span style="color:#000000;">If </span><span style="color:#000000;">λ = 1</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">T</span><span style="color:#000000;">hen 1 – 7 + 14 – 8 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">∴ λ = 1 is a root</span></p>
//<p><span style="color:#000000;">By synthetic division </span><img src="images/MA6151_MATHEMATICS-I_image215.jpeg"/></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> – 6λ + 8 = 0</span></p>
//<p><span style="color:#000000;">(λ – 4)(λ – 2) = 0 ⇒ λ = 2, 4</span></p>
//<p><span style="color:#000000;">∴ The eigen values are 1, 2 and 4.</span></p>
//<p><span style="font-weight:bold;color:#000000;"><br/></span><span style="font-weight:bold;color:#000000;">Step 4:</span></p>
//<p><span style="color:#000000;">To find the eigen vectors to get the eigen vector, solve (A – λI) X = 0</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image216.jpeg"/></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">......</span><span style="color:#000000;">... (1)</span></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> =0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">...</span><span style="color:#000000;">........</span><span style="color:#000000;">. (2)</span></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">...</span><span style="color:#000000;">.......</span><span style="color:#000000;">..</span><span style="color:#000000;">.(</span><span style="color:#000000;">3)</span></p>
//<p><span style="color:#000000;">Solving (2</span><span style="color:#000000;">) &amp; (3) by rule of cross multiplication, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image217.jpeg"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen v</span><span style="color:#000000;">ector is </span><img src="images/MA6151_MATHEMATICS-I_image218.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">C</span><span style="font-weight:bold;color:#000000;">ase (ii)</span><span style="color:#000000;"> </span><span style="color:#000000;">W</span><span style="color:#000000;">hen λ = 2 we get,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image219.png"/></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">.......</span><span style="color:#000000;">..(4)</span></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">...</span><span style="color:#000000;">....</span><span style="color:#000000;">..</span><span style="color:#000000;">..</span><span style="color:#000000;">(5)</span></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">.....</span><span style="color:#000000;">....</span><span style="color:#000000;">.</span><span style="color:#000000;">(6)</span></p>
//<p><span style="color:#000000;">Solving (4) and (5) by rule of cross multiplication, we get,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image220.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vecto</span><span style="color:#000000;">r is</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image221.jpeg"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (iii)</span><span style="color:#000000;"> When λ = 4 we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image222.png"/></p>
//<p><span style="color:#000000;">–3x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – 0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">....</span><span style="color:#000000;">....</span><span style="color:#000000;">(7)</span></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> =0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">......</span><span style="color:#000000;">.(8)</span></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;">=0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">....</span><span style="color:#000000;">....</span><span style="color:#000000;">(9)</span></p>
//<p><span style="color:#000000;">Solving (7) and (8) by rule of cross multiplication, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image223.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image224.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image225.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 5:</span></p>
//<p><span style="color:#000000;">To find </span><span style="color:#000000;">n</span><span style="color:#000000;">ormalized matrix N and N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image226.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 6</span><span style="color:#000000;">: Find AN</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image227.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image228.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 7:</span><span style="color:#000000;"> Find N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AN</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image229.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">St</span><span style="font-weight:bold;color:#000000;">ep 8</span><span style="color:#000000;">: Canonical form</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image230.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">3. </span><span style="font-weight:bold;color:#000000;">Let us reduce the quadratic form 10x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 5x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 6x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;"> -10x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> - 4x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> to a canonical form through an orthogonal transformation and hence</span><span style="font-weight:bold;color:#000000;"> determine the</span><span style="font-weight:bold;color:#000000;"> rank, index, signature, nature and also given non-zero set of values fo</span><span style="font-weight:bold;color:#000000;">r x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;">, x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;">, x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;">, that will make the quadratic form zero.</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;color:#000000;">Given</span><span style="font-weight:bold;color:#000000;">:</span></p>
//<p><span style="color:#000000;">T</span><span style="color:#000000;">he quadratic form</span><span style="color:#000000;"> is given as,</span></p>
//<p><span style="color:#000000;"> 10x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 5x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 6x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> -10x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - 4x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Real symmetric matrix of quadratic form is</span><span style="color:#000000;"> </span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image231.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Formula to be used:</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |Α-λΙ</span><span style="color:#000000;">| = 0</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image232.png"/></p>
//<p>(10-<span style="color:#000000;">λ</span><span style="color:#000000;">)[(2-</span><span style="color:#000000;">λ</span><span style="color:#000000;">)(5-</span><span style="color:#000000;">λ</span><span style="color:#000000;">)-9]+2[-2(5-</span><span style="color:#000000;">λ</span><span style="color:#000000;">)+15]-5[-6+5(2-</span><span style="color:#000000;">λ</span><span style="color:#000000;">)]=0</span></p>
//<p><span style="color:#000000;">⟹</span><span style="color:#000000;"> -70</span><span style="color:#000000;">λ</span><span style="color:#000000;">+10</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">+10+7</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">-</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;">-</span><span style="color:#000000;">λ</span><span style="color:#000000;">+10+4</span><span style="color:#000000;">λ</span><span style="color:#000000;">-20+25</span><span style="color:#000000;">λ</span><span style="color:#000000;">=0</span></p>
//<p><span style="color:#000000;">⟹</span><span style="color:#000000;">-</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;">+17</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">-42</span><span style="color:#000000;">λ</span><span style="color:#000000;">=0</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;">-17</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">+42</span><span style="color:#000000;">λ</span><span style="color:#000000;">=0</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;">(</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">-17</span><span style="color:#000000;">λ</span><span style="color:#000000;">+42)=0</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;">(</span><span style="color:#000000;">λ</span><span style="color:#000000;">-14)(</span><span style="color:#000000;">λ</span><span style="color:#000000;">-3)=0</span></p>
//<p><span style="color:#000000;">∴λ</span><span style="color:#000000;">=0,3,14</span></p>
//<p><span style="color:#000000;">∴ The eigen values of A are λ</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = 0, λ</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 3 and λ</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 14</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">To find the eigen vectors i.e., </span><span style="color:#000000;">to solve (A - λI) X = 0</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image233.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i)</span><span style="color:#000000;"> When λ = 0, equation (2) becomes</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image234.png"/></p>
//<p><span style="color:#000000;">10x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> - 5x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">, + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 3x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">-5x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 3x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 5x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving, </span><span style="color:#000000;">w</span><span style="color:#000000;">e get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image235.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii) </span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">When λ = 3, equation (2) becomes</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image236.png"/></p>
//<p><span style="color:#000000;">7x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> -5x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> -x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 3x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> =0</span></p>
//<p><span style="color:#000000;">-5x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 3x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> </span><span style="color:#000000;">= 0</span></p>
//<p><span style="color:#000000;">Solving, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image237.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (iii)</span><span style="color:#000000;"> When λ = 14, equation (2) becomes</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image238.png"/></p>
//<p><span style="color:#000000;">-4x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> - 5x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">-12x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">-3x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">-5x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 3x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> -9x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving the above equations, we get,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image239.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image240.png"/></p>
//<p><span style="color:#000000;">The eigen values of A are λ</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = 0, λ</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 3 and λ</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 4</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">The eigen vectors of A are </span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image241.png"/></p>
//<p><span style="color:#000000;">No</span><span style="color:#000000;">w X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> = X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> = X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">∴ Eigen vectors are linearly independent and also pairwise orthogonal.</span></p>
//<p><span style="color:#000000;">∴ Normalized modal matrix</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image242.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image243.png"/></p>
//<p><span style="color:#000000;">By the orthogonal transformation X = NY where</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image244.png"/>.</p>
//<p><span style="color:#000000;">QF = X</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AX = (NY)</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> A(NY) = Y</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">(N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AN) Y</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image245.png"/></p>
//<p><span style="color:#000000;">= 3y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 14y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> which is the required c</span><span style="color:#000000;">anonical form.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Nature of the Q.F: </span><span style="color:#000000;">Positive semi-definite</span></p>
//<p><span style="color:#000000;">Rank = 2</span></p>
//<p><span style="color:#000000;">Index = 2</span></p>
//<p><span style="color:#000000;">Signature = 2</span></p>
//<p><span style="color:#000000;">Let X =NY</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image246.png"/></p>
//<p><span style="color:#000000;">(Choose the values of y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">,</span><span style="color:#000000;vertical-align: sub"> </span><span style="color:#000000;">y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">, y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> which will make the canonical form zero)</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Assume </span><img src="images/MA6151_MATHEMATICS-I_image247.jpeg"/><span style="color:#000000;"> and y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">We get x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = 1; x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = -5; x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 4 which makes the quadratic form zero.</span></p>
//<p><span style="font-weight:bold;color:#000000;">4. </span><span style="font-weight:bold;color:#000000;">Let us determine the change of variables that reduces the quadrat</span><span style="font-weight:bold;color:#000000;">ic form</span><span style="font-weight:bold;color:#000000;"> 3x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">+5x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">+3x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">-</span><span style="font-weight:bold;color:#000000;">2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;"> – 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;"> to a sum of squares and</span><span style="font-weight:bold;color:#000000;"> also</span><span style="font-weight:bold;color:#000000;"> express the quadratic form in terms of new variables.</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;color:#000000;">Given</span><span style="font-weight:bold;color:#000000;">:</span></p>
//<p><span style="color:#000000;">Q</span><span style="color:#000000;">uadratic form</span><span style="color:#000000;"> is</span><span style="font-weight:bold;color:#000000;"> </span><span style="font-weight:bold;color:#000000;">3x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">+5x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">+3x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">-</span><span style="font-weight:bold;color:#000000;">2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;"> – 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span></p>
//<p><span style="font-weight:bold;color:#000000;">Formula to be used:</span></p>
//<p><span style="color:#000000;">The characteristic equation of</span><span style="color:#000000;"> A is |A – λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the minors of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = |A|</span></p>
//<p><span style="color:#000000;">Let A be the matrix of given Q.F then Q = X</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> A X, where </span><img src="images/MA6151_MATHEMATICS-I_image248.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image249.png"/></p>
//<p><span style="color:#000000;">Let the characteristic equation of A be λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">λ - S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image250.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image251.png"/></p>
//<p><span style="color:#000000;">The</span><span style="color:#000000;"> equation is λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 11λ</span><span style="color:#000000;vertical-align: super"> 2</span><span style="color:#000000;"> + 36λ -36 = 0</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image252.png"/></p>
//<p><span style="color:#000000;">λ = 2 is a root.</span></p>
//<p><span style="color:#000000;">O</span><span style="color:#000000;">ther factor is λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> - 9λ + 18 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">(λ-6) (λ -3) = 0</span></p>
//<p><span style="color:#000000;">∴ λ = 6, 3</span></p>
//<p><span style="color:#000000;">Eigen values are 2, 3 and 6.</span></p>
//<p><span style="color:#000000;">To find eigen vectors</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">We know that, (A–λI)</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">X = 0 where </span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image253.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image254.png"/></p>
//<p><span style="font-weight:bold;">Case(i)</span> when λ = 2</p>
//<p><img src="images/MA6151_MATHEMATICS-I_image255.png"/></p>
//<p><span style="color:#000000;">⇒ x</span><span style="color:#000000;vertical-align: sub">1 </span><span style="color:#000000;">- x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">⇒ –x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> </span><span style="color:#000000;">+</span><span style="color:#000000;"> </span><span style="color:#000000;">3x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> –x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">⇒ x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> -</span><span style="color:#000000;"> </span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving the above equations, we get</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image256.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image257.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii) </span><span style="color:#000000;">when λ= 3</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image258.png"/></p>
//<p><span style="color:#000000;">⇒ 0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">⇒ -x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> - x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">⇒ x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> -x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving the above equations, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image259.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (iii) </span><span style="color:#000000;">when λ =6</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image260.png"/></p>
//<p><span style="color:#000000;">⇒–3x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">⇒–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = </span><span style="color:#000000;">0</span></p>
//<p><span style="color:#000000;">⇒x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – 3x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p></p>
//<p><span style="color:#000000;">Solve the above equations, we get</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image261.png"/></p>
//<p><span style="color:#000000;">Clearly X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">, X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">, X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> are pairwise orthogonal vectors since </span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><img src="images/MA6151_MATHEMATICS-I_image262.png"/>.</p>
//<p><img src="images/MA6151_MATHEMATICS-I_image263.png"/></p>
//<p><span style="color:#000000;">∴ Normalized modal matrix</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image264.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image265.png"/></p>
//<p><span style="color:#000000;">To reduce the given quadratic form to sum of square of new variables</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Let X = NY be the orthogonal trans</span><span style="color:#000000;">formation where </span><img src="images/MA6151_MATHEMATICS-I_image266.png"/></p>
//<p><span style="color:#000000;">Q = X</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> AX = (NY)</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> A (NY)</span></p>
//<p><span style="color:#000000;">= Y</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">(N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AN)Y</span></p>
//<p><span style="color:#000000;">= Y</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;"> DY</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image267.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image268.png"/></p>
//<p>Also X = NY</p>
//<p><img src="images/MA6151_MATHEMATICS-I_image269.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image270.png"/>.</p>
//<p><span style="font-weight:bold;color:#000000;">Let us reduce the quadratic form 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;">+ 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;">x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;">.</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;">Given:</span></p>
//<p><span style="color:#000000;">Q = 2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: sub">.</span></p>
//<p><span style="color:#000000;">Matrix of the Q.F. is </span><img src="images/MA6151_MATHEMATICS-I_image271.png"/></p>
//<p><span style="color:#000000;">Characteristics equation of A is </span><img src="images/MA6151_MATHEMATICS-I_image272.png"/></p>
//<p><span style="color:#000000;">-λ(λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">-1)-1(-λ-1</span><span style="color:#000000;">)+1(1 + λ) = 0</span></p>
//<p><span style="color:#000000;">-λ</span><span style="color:#000000;vertical-align: super">3 </span><span style="color:#000000;">+λ+λ+λ+λ+λ,=0</span></p>
//<p><span style="color:#000000;">-λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> + 3λ+2 =0</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> -3λ-2 =0</span></p>
//<p><span style="color:#000000;">By </span><span style="color:#000000;">s</span><span style="color:#000000;">ynthetic division</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image273.png"/></p>
//<p><span style="color:#000000;">(λ+l) (λ+l) (λ-2) = 0</span></p>
//<p><span style="color:#000000;">∴ λ = -1,-1,2</span></p>
//<p><span style="color:#000000;">∴The eigen values of A are -1, -1 and 2</span></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i)</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">When λ = 2</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">The eigen vector is given by</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving </span><span style="color:#000000;">by cross multiplication rule, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image274.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image275.png"/>.</p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii)</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">When λ = -1, the eigen vector is given by the single equation</span><span style="color:#000000;"> </span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Let us choose x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 and x</span><span style="color:#000000;vertical-align: sub">1 </span><span style="color:#000000;">= 1, x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = -1</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image276.png"/></p>
//<p><span style="color:#000000;">Let</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image277.png"/> <span style="color:#000000;">is orthogonal to both X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> &amp; X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">∴ </span><span style="color:#000000;">a + b + c =0 and a</span><span style="color:#000000;"> </span><span style="color:#000000;">-</span><span style="color:#000000;"> </span><span style="color:#000000;">b = 0</span></p>
//<p><span style="color:#000000;">Let a = b = 1, so that c</span><span style="color:#000000;"> </span><span style="color:#000000;">=</span><span style="color:#000000;"> </span><span style="color:#000000;">-2</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image278.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image279.png"/></p>
//<p>Normal model matrix N is given by, <img src="images/MA6151_MATHEMATICS-I_image280.png"/></p>
//<p>The orthogonal transformation X = NY.</p>
//<p><img src="images/MA6151_MATHEMATICS-I_image281.png"/></p>
//<p>     <img src="images/MA6151_MATHEMATICS-I_image282.png"/></p>
//<p><span style="color:#000000;">W</span><span style="color:#000000;">ill reduce the given quadratic form to the canonical form</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">2y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">-y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">-y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span></p>
//<p><span style="font-weight:bold;color:#000000;"><br/></span><span style="font-weight:bold;color:#000000;">6. </span><span style="font-weight:bold;color:#000000;">Let us </span><span style="font-weight:bold;color:#000000;">reduce</span><span style="font-weight:bold;color:#000000;"> 6x</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 3y</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 3z</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> -</span><span style="font-weight:bold;color:#000000;"> </span><span style="font-weight:bold;color:#000000;">4x</span><span style="font-weight:bold;color:#000000;">y </span><span style="font-weight:bold;color:#000000;">- </span><span style="font-weight:bold;color:#000000;">2yz + 4xz</span><span style="font-weight:bold;color:#000000;"> using </span><span style="font-weight:bold;color:#000000;">orthogonal reduction</span><span style="font-weight:bold;color:#000000;">.</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;">Given:</span></p>
//<p><span style="color:#000000;">The equation is given by, </span><span style="color:#000000;">6x</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 3y</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 3z</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> -4xy —2yz + 4xz</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Formula to be used:</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A – λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the minors of th</span><span style="color:#000000;">e main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = |A|</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image283.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 1:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">The matrix of the Q.F is</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image284.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step </span><span style="color:#000000;">2:</span><span style="color:#000000;"> </span><span style="color:#000000;">To find the characteristic equation of A.</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A-λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">i,e., λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> - S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">λ - S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Where</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = Sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">= 6 + 3</span><span style="color:#000000;"> + 3 = 12</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = Sum of the minors of the main diagonal elements.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image285.png"/></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;">= |A| = 6 (9 - 1) + 2 (-6 + 2) + 2(2 - 6) = 48 - 8 - 8 = 32</span></p>
//<p><span style="color:#000000;">∴ The characteristic equation is λ</span><span style="color:#000000;vertical-align: super">3</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">- 12λ</span><span style="color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">+ 36λ, - 32 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 3</span><span style="color:#000000;">:</span><span style="color:#000000;"> </span></p>
//<p><span style="color:#000000;">To solve the characteristic equation λ</span><span style="color:#000000;vertical-align: super">3</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">- 12λ</span><span style="color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">+ 36λ - 32 =</span><span style="color:#000000;"> 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">By</span><span style="color:#000000;"> S</span><span style="color:#000000;">ynthetic division</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image286.png"/><span style="color:#000000;"> </span><span style="color:#000000;">s</span></p>
//<p><span style="color:#000000;">Other root is λ - 8 = 0 ⇒ λ = 8</span></p>
//<p><span style="color:#000000;">∴ The roots are λ = 2, 2, 8</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Hence, the eigen values are 2, 2 and 8</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 4</span><span style="color:#000000;">:</span><span style="color:#000000;"> </span><span style="color:#000000;">To find the eigen vectors.</span></p>
//<p><span style="color:#000000;">(A-λI) X = 0</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image287.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i)</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">When λ = 8 in (A) becomes</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.....</span><span style="color:#000000;">.....</span><span style="color:#000000;">..(1</span><span style="color:#000000;">)</span></p>
//<p><span style="color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - 5x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> -x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">...</span><span style="color:#000000;">......</span><span style="color:#000000;">...(2)</span></p>
//<p><span style="color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> -5x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..........</span><span style="color:#000000;">...(3)</span></p>
//<p><span style="color:#000000;">Solving (1) and (2) by cross multiplication rule, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image288.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image289.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii)</span><span style="color:#000000;"> When λ = 2 then the equation (A) becomes</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image290.png"/></p>
//<p><span style="color:#000000;">4x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> -2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">..</span><span style="color:#000000;">..........</span><span style="color:#000000;">(4)</span></p>
//<p><span style="color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> - x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">...........</span><span style="color:#000000;">(5)</span></p>
//<p><span style="color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">............(</span><span style="color:#000000;">6)</span></p>
//<p><span style="color:#000000;">(4), (5) and (6) are same equations.</span></p>
//<p><span style="color:#000000;">i.e., 2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> - x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Put x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">, = 0 in the above equation</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">-x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = -x</span><span style="color:#000000;vertical-align: sub">3</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = x</span><span style="color:#000000;vertical-align: sub">3</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image291.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image292.png"/>.</p>
//<p><span style="color:#000000;">To find the third Eigen vector orthogonal to X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> and X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> since the matrix A is symmetric.</span></p>
//<p><span style="color:#000000;">Let</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image293.png"/><span style="color:#000000;"> </span><span style="color:#000000;">as X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> is orthogonal to X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> and X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: sub">.</span></p>
//<p><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 0 ⇒ 2l - m + n = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">....</span><span style="color:#000000;">............</span><span style="color:#000000;">.(7)</span></p>
//<p><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 ⇒ 0l + m + n = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">....</span><span style="color:#000000;">...........</span><span style="color:#000000;">.(8)</span></p>
//<p><span style="color:#000000;">Solving (7) and (8) by cr</span><span style="color:#000000;">oss multiplication rule, we get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image294.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image295.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Eigen vector </span><span style="font-weight:bold;color:#000000;">n</span><span style="font-weight:bold;color:#000000;">ormalized form</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image296.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image297.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image298.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 5:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Form </span><span style="color:#000000;">n</span><span style="color:#000000;">ormali</span><span style="color:#000000;">z</span><span style="color:#000000;">ed matrix N and find N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image299.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 6:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Find AN</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image300.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image301.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 7:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Find</span><span style="color:#000000;"> </span><span style="color:#000000;">N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AN</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image302.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 8:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Canonical form</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image303.png"/></p>
//<p><span style="color:#000000;">Thus the Q.F X'AX through </span><span style="color:#000000;">the transformation X = NY reduced to the canonical form is</span><span style="color:#000000;"> 8y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">+2y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">+2y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">.</span><span style="color:#000000;"> </span>.</p>
//<p><span style="color:#000000;">Rank of the Q.F = 3</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Q.F is positive definite in nature, as the canonical form contains only positive terms, i.e.. Principal minors of A are all positive, i.e., D</span><span style="color:#000000;vertical-align: sub">n</span><span style="color:#000000;"> &gt; 0 ∀ n</span></p>
//<p><span style="font-weight:bold;color:#000000;">7. </span><span style="font-weight:bold;color:#000000;">Let </span><span style="font-weight:bold;color:#000000;">us </span><span style="font-weight:bold;color:#000000;">solve the</span><span style="font-weight:bold;color:#000000;"> orthogonal transformation x</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> +y</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">+z</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;">–2xy–2yz–2zx</span><span style="font-weight:bold;color:#000000;">.</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;">Given:</span></p>
//<p><span style="color:#000000;">The equation is given by,</span><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> +y</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">+z</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">–2xy–2yz–2zx</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Formula to be used:</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A – λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the min</span><span style="color:#000000;">ors of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = |A|</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image304.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step1:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">The matrix of the Q.F.</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">i</span><span style="color:#000000;">s</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image305.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image306.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step2</span><span style="color:#000000;">:</span><span style="color:#000000;"> </span><span style="color:#000000;">To find the characteristic equation of A.</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A - λI| =0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">(i.e.,) λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> λ – S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;">= 0</span></p>
//<p><span style="color:#000000;">Where</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = Sum of the main diagonal ele</span><span style="color:#000000;">ments</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">=1+1+1 =3</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = Sum of the minors of the main diagonal elements.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image307.png"/></p>
//<p><span style="color:#000000;">∴ The characteristic equation is λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 3λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 4 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 3</span><span style="color:#000000;">: </span></p>
//<p><span style="color:#000000;">To solve the characteristic equation λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 3λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 4 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">If λ = 1, then 1 – 3 + 4 ≠ 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">If λ = –1, then –1 – 3 + 4 = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">∴λ = –</span><span style="color:#000000;">1 is a root.</span></p>
//<p><span style="color:#000000;">By synthetic division</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image308.jpeg"/></p>
//<p><span style="color:#000000;">Other roots are given by</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> – 4λ+4 = 0</span></p>
//<p><span style="color:#000000;">(λ-2)</span><span style="color:#000000;">(λ-2) = 0</span></p>
//<p><span style="color:#000000;">λ = 2,2</span></p>
//<p><span style="color:#000000;">Hence, the eigen values are 2,2, –1.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 4:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">To find the eigen vectors.</span></p>
//<p><span style="color:#000000;">To get the eigen vectors, solve (A - λI) X = 0</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image309.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i): </span><span style="color:#000000;">If λ</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">= –1, then the equation (A) becomes</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.</span><span style="color:#000000;">..........</span><span style="color:#000000;">..(1)</span></p>
//<p><span style="color:#000000;">-x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 </span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">...</span><span style="color:#000000;">........</span><span style="color:#000000;">(2)</span></p>
//<p><span style="color:#000000;">-x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">-x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.........</span><span style="color:#000000;">..</span><span style="color:#000000;">..</span><span style="color:#000000;">(3)</span></p>
//<p><span style="color:#000000;">Solving (1) and (2) by rule of cross multiplication. </span></p>
//<p><span style="color:#000000;">We get</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image310.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image311.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii): </span><span style="color:#000000;">If λ = 2</span><span style="font-weight:bold;color:#000000;">, </span><span style="color:#000000;">then the equation (A) becomes</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image312.png"/></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">...</span><span style="color:#000000;">.........</span><span style="color:#000000;">..</span><span style="color:#000000;">.</span><span style="color:#000000;">(4)</span></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.....</span><span style="color:#000000;">..........</span><span style="color:#000000;">(5)</span></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">.....</span><span style="color:#000000;">..........</span><span style="color:#000000;">(6)</span></p>
//<p><span style="color:#000000;">Equation (4), (5) and (6) are same.</span></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">If x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = 0, then we get</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = –x</span><span style="color:#000000;vertical-align: sub">3</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image313.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector </span><img src="images/MA6151_MATHEMATICS-I_image314.jpeg"/></p>
//<p><span style="color:#000000;">To find the third eigen vector orthogonal to X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> and X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> since the matrix A is symmetric.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image315.jpeg"/></p>
//<p><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">T </span><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 ⇒ l + m + n = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..............</span><span style="color:#000000;">(7)</span></p>
//<p><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">X</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 ⇒ 0l + m – n = 0</span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;"><span style="margin-left:24px;"></span></span><span style="color:#000000;">..</span><span style="color:#000000;">........</span><span style="color:#000000;">...</span><span style="color:#000000;">.</span><span style="color:#000000;">(8)</span></p>
//<p><span style="color:#000000;">Solving (7) and (8) by rule of cross mu</span><span style="color:#000000;">ltiplication</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image316.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image317.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image318.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 5:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Form normalized matrix N and find N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image319.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 6:</span><span style="color:#000000;"> Find N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AN.</span></p>
//<p><span style="color:#000000;">D = N</span><span style="color:#000000;vertical-align: super">T</span><span style="color:#000000;">AN.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image320.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image321.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 7:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">Canonical form</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image322.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Let us reduce the quadratic form x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> – 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> + 2x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> x</span><span style="font-weight:bold;color:#000000;vertical-align: sub">3</span></p>
//<p></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="font-weight:bold;color:#000000;">Given:</span></p>
//<p><span style="color:#000000;">Q</span><span style="color:#000000;">uadratic form is</span><span style="color:#000000;"> x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> – 2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> x</span><span style="color:#000000;vertical-align: sub">3</span></p>
//<p><span style="font-weight:bold;color:#000000;">Formula to be used:</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A – λI| = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the minors of the main diagonal elements</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = |A|</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image323.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step: 1</span></p>
//<p><span style="color:#000000;">The matrix of the Q.F is</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image324.png"/></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image325.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 2:</span></p>
//<p><span style="color:#000000;">To find the characteristi</span><span style="color:#000000;">c equation of A</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">The characteristic equation of A is |A – λI| = 0 (i.e.,) λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> λ – S</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">Where</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = sum of the main diagonal elements.</span></p>
//<p><span style="color:#000000;">= 1 + 2 + 1 = 4</span></p>
//<p><span style="color:#000000;">S</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = sum of the minors of the main diagonal elements.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image326.png"/></p>
//<p><span style="color:#000000;">The characteristic equation is λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> –</span><span style="color:#000000;"> 4λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 3λ = 0</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 3:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">To solve the characteristic equation</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 4λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 3λ = 0</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">3</span><span style="color:#000000;"> – 3λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> – λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 3λ = 0</span></p>
//<p><span style="color:#000000;">λ</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> (λ – 3)– λ (λ – 3) = 0</span></p>
//<p><span style="color:#000000;">(λ – 3) (λ</span><span style="color:#000000;vertical-align: super">2 </span><span style="color:#000000;">– λ) = 0</span></p>
//<p><span style="color:#000000;">λ (λ – 1) (λ – 3) = 0</span></p>
//<p><span style="color:#000000;">λ = 0, λ = 1, λ = 3</span></p>
//<p><span style="color:#000000;">The eigen values of A are 0,1 and 3</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Step 4:</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">To find the eigen ve</span><span style="color:#000000;">ctors</span><span style="color:#000000;">.</span></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i)</span><span style="font-weight:bold;color:#000000;">: </span><span style="color:#000000;">When x = 0, the elements of the eigen vector are given by x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 0, x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 and x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving the above equations by cross multiplication rule</span><span style="color:#000000;">,</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image327.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector</span><span style="color:#000000;"> is </span><img src="images/MA6151_MATHEMATICS-I_image328.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii)</span><span style="font-weight:bold;color:#000000;">: </span><span style="color:#000000;">W</span><span style="color:#000000;">hen λ = 1, the elements of the eigen vector are given by –x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 0, –x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">+ x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 and x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 0.</span></p>
//<p><span style="color:#000000;">0x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving these equations by cross multiplication rule.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image329.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image330.png"/>.</p>
//<p><span style="font-weight:bold;color:#000000;">Case (</span><span style="font-weight:bold;color:#000000;">iii)</span><span style="font-weight:bold;color:#000000;">:  </span><span style="color:#000000;">When λ = 3, the elements of the eigen vector are given by</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">–2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 0, – x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 and x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> – 2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">–2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + 0x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">–x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> – x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> + x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">Solving the above equations by cross multiplication rule.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image331.png"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image332.png"/>.</p>
//<p><span style="font-weight:bold;color:#000000;">Step 5:</span></p>
//<p><span style="color:#000000;">To find the normalized modal matrix</span></p>
//<p><span style="color:#000000;">Now the modal matrix is </span><img src="images/MA6151_MATHEMATICS-I_image333.png"/></p>
//<p><span style="color:#000000;">The normalized modal matrix is </span><img src="images/MA6151_MATHEMATICS-I_image334.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Step 6:</span></p>
//<p><span style="color:#000000;">To find X = NY</span><span style="color:#000000;">.</span></p>
//<p><span style="color:#000000;">The orthogonal transformation X = NY</span><span style="color:#000000;">.</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image335.png"/></p>
//<p><span style="color:#000000;">W</span><span style="color:#000000;">ill reduce the given Q.F. to the canonical form 0 – y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 3y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> = y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;">+ 3y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2 </span><span style="color:#000000;">. </span><span style="color:#000000;">As</span><span style="color:#000000;"> the canonical form contains only two terms, both of which are positive, the Q.F. is positive semi-definite.</span></p>
//<p><span style="color:#000000;">The canonical form of the Q.F is zero, when y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 0, y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0 and y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> is arbitrary.</span></p>
//<p><span style="color:#000000;">Taking</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image336.jpeg"/><span style="color:#000000;"> and y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0, we get</span><span style="color:#000000;">,</span></p>
//<p><span style="color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = 1, x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 1 and x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = –1</span></p>
//<p><span style="color:#000000;">These values of x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;">, x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;">, x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> make the Q.F. Zero.</span></p>
//
//<div class="oer" id="video_UNIT_01_06"></div>
//<p class="Topics"><a id="UNIT_01_07">1.7 Nature of quadratic forms</a></p>
//<p></p>
//
//<p><span style="font-weight:bold;color:#000000;">1. </span><span style="font-weight:bold;color:#000000;">Let us discuss the nature of quadratic form </span><img src="images/MA6151_MATHEMATICS-I_image338.png"/></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><span style="color:#000000;">Matrix of the Q.F</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image339.png"/></p>
//<p><span style="color:#000000;">The matrix of the quadratic form is </span><img src="images/MA6151_MATHEMATICS-I_image340.jpeg"/></p>
//<p><span style="color:#000000;">The eigen values of A are 1,2,0. Hence, it is positive semi definite.</span></p>
//<p><span style="font-weight:bold;color:#000000;">2. </span><span style="font-weight:bold;color:#000000;">Let us discuss the nature of quadratic form 2x</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 5y</span><span style="font-weight:bold;color:#000000;vertical-align: super">2</span><span style="font-weight:bold;color:#000000;"> + 3z2 + 4xy</span></p>
//<p class="solution"><span class="solutionspan">Solution:</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image341.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Characteristic equation of A is</span><span style="font-weight:bold;color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image342.png"/></p>
//<p><span style="color:#000000;">(2 - λ) [(5 - λ</span><span style="font-style:italic;color:#000000;">)</span><span style="color:#000000;"> (3 - λ)] -2 [2 (3 - λ</span><span style="font-style:italic;color:#000000;">)]</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">(3 - λ</span><span style="font-style:italic;color:#000000;">)</span><span style="color:#000000;"> [(2 - λ</span><span style="font-style:italic;color:#000000;">)</span><span style="color:#000000;"> (5 - λ) - 4]</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">= 0</span></p>
//<p><span style="color:#000000;">(3 - λ) </span><span style="font-style:italic;color:#000000;">(</span><span style="color:#000000;">λ</span><span style="font-style:italic;color:#000000;vertical-align: super">2</span><span style="color:#000000;"> - 7λ + 6) = 0</span></p>
//<p><span style="color:#000000;">(λ - 3)(λ - l)(λ - 6) = 0</span></p>
//<p><span style="color:#000000;">∴ Eigen values of A are 1, 3, 6</span></p>
//<p><span style="font-weight:bold;color:#000000;">Case (i)</span><span style="color:#000000;">: </span><span style="color:#000000;"> </span><span style="color:#000000;">When λ= 1</span></p>
//<p><span style="color:#000000;">The eigen vector is given by</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image343.jpeg"/></p>
//<p><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + 2</span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="font-weight:bold;color:#000000;">- </span><span style="font-style:italic;color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="font-weight:bold;color:#000000;"> + </span><span style="font-style:italic;color:#000000;">4x</span><span style="color:#000000;vertical-align: sub">2</span><span style="font-weight:bold;color:#000000;"> </span><span style="color:#000000;">= 0</span></p>
//<p><span style="font-style:italic;color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image344.jpeg"/></p>
//<p><span style="color:#000000;">∴ Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image345.png"/>.</p>
//<p><span style="font-weight:bold;color:#000000;">Case (ii)</span><span style="color:#000000;">: </span><span style="color:#000000;"> </span><span style="color:#000000;">When λ</span><span style="font-style:italic;color:#000000;">=</span><span style="color:#000000;"> 3</span></p>
//<p><span style="color:#000000;">The eigen vector is given by</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image346.jpeg"/></p>
//<p><span style="color:#000000;">-</span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + </span><span style="font-style:italic;color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="font-style:italic;color:#000000;"> =</span><span style="color:#000000;"> 0</span></p>
//<p><span style="font-style:italic;color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> + </span><span style="font-style:italic;color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="font-style:italic;color:#000000;"> =</span><span style="color:#000000;"> 0; </span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> is arbitrary</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image347.jpeg"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image348.png"/></p>
//<p><span style="font-weight:bold;color:#000000;">Case (iii)</span><span style="color:#000000;">: When λ= 6</span></p>
//<p><span style="color:#000000;">The eigen vector is given by</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image349.png"/></p>
//<p><span style="font-style:italic;color:#000000;">-4x</span><span style="color:#000000;vertical-align: sub">1</span><span style="font-style:italic;color:#000000;"> +2x</span><span style="color:#000000;vertical-align: sub">2</span><span style="font-style:italic;color:#000000;"> </span><span style="color:#000000;">= 0</span></p>
//<p><span style="font-style:italic;color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="font-style:italic;color:#000000;"> -x</span><span style="color:#000000;vertical-align: sub">2</span><span style="font-style:italic;color:#000000;"> </span><span style="color:#000000;">= 0</span></p>
//<p><span style="color:#000000;">–3</span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;"> = 0</span></p>
//<p><span style="color:#000000;">–4</span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = </span><span style="font-style:italic;color:#000000;">-2x</span><span style="color:#000000;vertical-align: sub">2</span></p>
//<p><span style="font-style:italic;color:#000000;">2x</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;"> = </span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;vertical-align: sub">2</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image350.jpeg"/></p>
//<p><span style="color:#000000;">Hence, the corresponding eigen vector is </span><img src="images/MA6151_MATHEMATICS-I_image351.jpeg"/></p>
//<p><span style="color:#000000;">∴ Modal matri</span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image352.png"/></p>
//<p><span style="color:#000000;">The </span><span style="color:#000000;">Normalized</span><span style="color:#000000;"> modal matri</span><span style="font-style:italic;color:#000000;">x</span><span style="color:#000000;"> </span><img src="images/MA6151_MATHEMATICS-I_image353.png"/></p>
//<p><span style="color:#000000;">The orthogonal transformation required for reduction is X = NY</span></p>
//<p><img src="images/MA6151_MATHEMATICS-I_image354.png"/></p>
//<p><span style="color:#000000;">∴ The canonical form of θ is y</span><span style="color:#000000;vertical-align: sub">1</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + 3</span><span style="font-style:italic;color:#000000;">y</span><span style="color:#000000;vertical-align: sub">2</span><span style="color:#000000;vertical-align: super">2</span><span style="color:#000000;"> + </span><span style="color:#000000;">6y</span><span style="color:#000000;vertical-align: sub">3</span><span style="color:#000000;vertical-align: super">2</span></p>
//<p><span style="color:#000000;">∴ θ is positive definite.</span></p>
//<p></p>
//<div class="oer" id="video_UNIT_01_07"></div>
//</div>
//</body>
//</html>''';
//
//var javaScriptSampleCode = """<!DOCTYPE html>
//<html lang="en">
//    <head>
//        <meta charset="UTF-8">
//        <meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0">
//    </head>
//    <body>
//        <h1>JavaScript Handlers (Channels) TEST</h1>
//        <script>
//            window.addEventListener("flutterInAppWebViewPlatformReady", function(event) {
//                window.flutter_inappwebview.callHandler('handlerFoo')
//                  .then(function(result) {
//                    // print to the console the data coming
//                    // from the Flutter side.
//                    console.log(JSON.stringify(result));
//
//                    window.flutter_inappwebview
//                      .callHandler('handlerFooWithArgs', 1, true, ['bar', 5], {foo: 'baz'}, result);
//                });
//            });
//        </script>
//    </body>
//</html>""";
