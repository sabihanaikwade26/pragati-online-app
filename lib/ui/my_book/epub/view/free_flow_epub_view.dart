import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:clipboard/clipboard.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_book/epub/epub_theme.dart';

import 'package:ulektz/ui/my_book/epub/model/database_model/highlight_table.dart';
import 'package:ulektz/ui/my_book/epub/view/epub_view.dart';
import 'package:ulektz/ui/my_book/epub/view/free_flow_epub_menu_drawer.dart';
import 'package:ulektz/ui/my_book/epub/view_model/epub_view_page_view_model.dart';
// import 'package:ulektz/ui/my_book/pdf/view/load_encrypted_pdf_view.dart';
import 'package:ulektz/ui/my_book/utils/decrypt_file.dart';
import 'package:ulektz/ui/my_book/utils/epub_book_analyser.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';
import 'package:screen/screen.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';

class FreeFlowEpubView extends StatefulWidget {
  final FreeFlowEpubViewArguments arguments;

  FreeFlowEpubView({this.arguments});

  @override
  _FreeFlowEpubViewState createState() => _FreeFlowEpubViewState();
}

class _FreeFlowEpubViewState extends State<FreeFlowEpubView>
    with WidgetsBindingObserver {
  PageController pageController;
  PageController backgroundPageController;
  ValueNotifier<bool> isVisible = ValueNotifier(true);
  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  PanelController panelController = PanelController();
  ValueNotifier<double> currentPage = ValueNotifier(0);
  ValueNotifier<int> totalPage = ValueNotifier(0);
  ValueNotifier<bool> showRenderingLoadingProgress = ValueNotifier(true);
  ValueNotifier<double> renderingProgressValue = ValueNotifier(0);
  ValueNotifier<bool> isBookmark = ValueNotifier(false);
  ValueNotifier<bool> runBackgroundTask = ValueNotifier(false);
  StreamController<String> epubThemeColorStreamController = StreamController();
  Completer initCompleter = Completer<bool>();
  var isSlideToMoveAnotherPage = false;
  var showHighlightOrNotesPage = false;
  var scrollWidthPerPage;

  //var pageCountMap = {};
  LinkedHashMap pageCountMap = LinkedHashMap();
  var currentPageOfCurrentPageView = 1;
  var totalPageOfCurrentPageView = 1;
  var isBackwardButtonClickWhileBackgroundProcessing = false;
  var isRenderingProcessStarted = false;

  List<GlobalKey<_FreeFlowEpubPageViewState>> epubPageViewStateList = [];

  //List<GlobalKey<_FreeFlowEpubPageViewState>> epubPageViewStateList1 = [];
  EpubViewPageViewModel epubViewPageViewModel;
  Orientation orientation;

  @override
  void initState() {
    try {
      super.initState();
      disableCapture();
      WidgetsBinding.instance.addObserver(this);
      // pageController =
      //     PageController(initialPage: widget.arguments.initialPage - 1);
      backgroundPageController = PageController(initialPage: 0);
      //if ()
      _setLastReadingPage();
      //currentPage.value = (widget.arguments.initialPage - 1).toDouble();
      //currentPage.value = (widget.arguments.initialPage).toDouble();
      /*Iterable<int>.generate(
            widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length)
        .toList()
        .map((index) => pageCountMap['${index + 1}'] = 1);*/
      showLog(
          "EpubView :: initState() :: bookReadingOrdersMap :: ${jsonEncode(widget.arguments.bookAnalyser.bookReadingOrdersMap)}");
      //WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      /*epubViewPageViewModel
          .getLastReadPage(widget.arguments.bookAnalyser.bookId)
          .then((value) {
        pageController.jumpToPage(value - 1);
      });*/
      PreferenceHelper.getString(PreferenceConst.epubTheme).then((value) {
        if (value.isEmpty) {
          PreferenceHelper.setString(
              PreferenceConst.epubTheme, EpubColorTheme.PUBLISHER_DEFAULT.name);
          epubThemeColorStreamController
              .add(EpubColorTheme.PUBLISHER_DEFAULT.name);
        } else
          epubThemeColorStreamController.add(value);
      });
      PreferenceHelper.getDouble(PreferenceConst.epubScreenBrightness)
          .then((value) {
        if (value != 0.0) Screen.setBrightness(value);
      });
      //_setLastReadingPage();
      //});
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        orientation = MediaQuery.of(context).orientation;
        panelController.hide();
        epubViewPageViewModel.enableScreenshot(false);
        pageController.addListener(() {
          //currentPage.value = pageController.page.toInt();
          showLog(
              "EpubView :: initState() :: ${pageController.page} :: ${currentPage.value}");
          if (epubViewPageViewModel != null) {
            if (epubViewPageViewModel.bookmarkPageNumberList
                .contains(pageController.page.toInt()))
              isBookmark.value = true;
            else
              isBookmark.value = false;
          }
        });
        showLog(
            "EpubView :: initState() :: STEP 1 orientation => ${widget.arguments.orientation}");
        if (widget.arguments.totalPageCountForFreeFlow.isEmpty ||
            (!MediaQuery.of(context)
                    .orientation
                    .toString()
                    .endsWith(widget.arguments.orientation) &&
                widget.arguments.orientation.isNotEmpty)) {
          showLog("EpubView :: initState() :: STEP 1");
          if (!runBackgroundTask.value) {
            showLog("EpubView :: initState() :: STEP 2");
            Timer(Duration(seconds: 1), () {
              totalPage.value = 0;
              runBackgroundTask.value = true;
              renderingProgressValue.value = 0;
              showRenderingLoadingProgress.value = true;
            });
          } else {
            showLog("EpubView :: initState() :: STEP 3");
          }
        } else {
          showLog("EpubView :: initState() :: STEP 4");
        }
      });
      initCompleter.complete(true);
    } catch (e) {
      print(e);
    }
  }

  Future disableCapture() async {
    try {
      //disable screenshots and record screen in current screen
      await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    } catch (e) {
      print(e);
    }
  }

  void didChangeMetrics() {
    super.didChangeMetrics();
    showLog("EpubView :: didChangeMetrics()");
    Timer(Duration(seconds: 1), () {
      // epubPageViewStateList[pageController.page.toInt()]
      //     .currentState
      //     ._webController
      //     .reload()
      //     .then((value) {
      //   var widthPixel =
      //       (scrollWidthPerPage + 20) * MediaQuery.of(context).devicePixelRatio;
      //   //1270
      //   //var extraPosition = (currentPageOfCurrentPageView - 1) * 1;
      //   epubPageViewStateList[pageController.page.toInt()]
      //       .currentState
      //       ._webController
      //       .scrollTo(
      //           x: (currentPageOfCurrentPageView * widthPixel.toInt()), y: 0);
      // });
      if (orientation != MediaQuery.of(context).orientation) {
        orientation = MediaQuery.of(context).orientation;
        scrollWidthPerPage = null;
        var orderList = Iterable<int>.generate(widget
                .arguments.bookAnalyser.bookReadingOrdersMap.entries.length)
            .toList();
        for (int i = 0; i < orderList.length; i++) {
          pageCountMap['${i + 1}'] = 0;
        }
        epubPageViewStateList[pageController.page.toInt()]
            .currentState
            .isShowProgress
            .value = true;
        /*epubPageViewStateList[pageController.page.toInt()]
          .currentState
          ._webController
          .reload();*/
        epubPageViewStateList[pageController.page.toInt()]
            .currentState
            .refresh();
        totalPage.value = 0;
        runBackgroundTask.value = true;
        renderingProgressValue.value = 0;
        showRenderingLoadingProgress.value = true;
        backgroundPageController.jumpToPage(0);
      }
    });
  }

  _setLastReadingPage() {
    if (widget.arguments.totalPageCountForFreeFlow.isNotEmpty) {
      pageCountMap = jsonDecode(widget.arguments.totalPageCountForFreeFlow);
      showLog(
          "FreeFlowEpubView :: _setLastReadingPage() :: if :: ${jsonEncode(pageCountMap)}");
      _navigateToAnotherPage(widget.arguments.initialPage, false);
    } else {
      showLog(
          "FreeFlowEpubView :: _setLastReadingPage() :: onChangeEnd() STEP 4 :: ${widget.arguments.initialPage}");
      //pageController.jumpToPage(widget.arguments.initialPage - 1);
      var orderList = Iterable<int>.generate(
              widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length)
          .toList();
      for (int i = 0; i < orderList.length; i++) {
        pageCountMap['${i + 1}'] = 0;
      }
      pageController =
          PageController(initialPage: widget.arguments.initialPage - 1);
    }
  }

  _navigateToAnotherPage(int newPage, bool showAnimation) async {
    showLog(
        "FreeFlowEpubView :: _navigateToAnotherPage() :: STEP 1 :: $newPage :: ");
    showLog(
        "FreeFlowEpubView :: _navigateToAnotherPage() :: STEP 2 :: ${jsonEncode(pageCountMap)}");
    var pageCountMapList = pageCountMap.values.toList();
    var from = 0;
    var end = 0;
    if (!showAnimation) {
      for (int i = 0; i < pageCountMapList.length; i++) {
        totalPage.value = totalPage.value + pageCountMapList[i];
      }
    }
    if (newPage <= pageCountMapList[0]) {
      currentPage.value = newPage.toDouble();
      currentPageOfCurrentPageView = newPage;
      showLog(
          "FreeFlowEpubView :: _navigateToAnotherPage() :: STEP 3 :: $from , $end , $currentPageOfCurrentPageView, ${currentPage.value}");
      if (showAnimation) {
        pageController.jumpToPage(0);
      } else {
        runBackgroundTask.value = false;
        renderingProgressValue.value = 1;
        showRenderingLoadingProgress.value = false;
        pageController = PageController(initialPage: 0);
      }
      isSlideToMoveAnotherPage = true;
    } else {
      for (int i = 0; i < pageCountMapList.length; i++) {
        from = from + pageCountMapList[i];
        if (i + 1 < pageCountMapList.length) {
          end = from + pageCountMapList[i + 1];
        }
        //{"1":1,"2":1,"3":1,"4":14,"5":19,"6":10,"7":10,"8":12,"9":11,"10":12,"11":9,"12":11,"13":11,"14":14,"15":7,"16":7,"17":10,"18":11,"19":17,"20":11,"21":15,"22":14,"23":11,"24":9,"25":10,"26":11,"27":9,"28":14,"29":14,"30":11,"31":10,"32":11,"33":9,"34":3,"35":1,"36":3,"37":3}
        showLog(
            "FreeFlowEpubView :: _navigateToAnotherPage() :: STEP 4 :: i = $i :: $from , $end");
        if (from <= newPage && end >= newPage) {
          showLog(
              "FreeFlowEpubView :: _navigateToAnotherPage() :: STEP 5 :: $from , $end");
          currentPage.value = newPage.toDouble();
          currentPageOfCurrentPageView = (newPage - from);
          showLog(
              "FreeFlowEpubView :: _navigateToAnotherPage() :: STEP 6 :: $i :: $from , $end , $currentPageOfCurrentPageView, ${currentPage.value}");
          if (showAnimation) {
            pageController.animateToPage(i + 1,
                duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
          } else {
            runBackgroundTask.value = false;
            renderingProgressValue.value = 1;
            showRenderingLoadingProgress.value = false;
            pageController = PageController(initialPage: i + 1);
            //pageController.jumpToPage(i + 1);
            // pageController.animateToPage(i + 1,
            //     duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
          }
          isSlideToMoveAnotherPage = true;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
    epubThemeColorStreamController.close();
    epubViewPageViewModel.enableScreenshot(true);
  }

  Future<bool> _backPress(EpubViewPageViewModel model) async {
    if (panelController.isPanelShown) {
      panelController.hide();
      return false;
    } else {
      /*await model.addLastReadBookDetails(
          widget.arguments.bookAnalyser.title,
          pageController.page.toInt() + 1,
          widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length);*/
      String orientation = 'portrait';
      if (MediaQuery.of(context).orientation == Orientation.landscape) {
        orientation = 'landscape';
      }
      if (showRenderingLoadingProgress.value == false) {
        await model.addLastReadBookDetails(widget.arguments.bookAnalyser.title,
            currentPage.value.toInt(), totalPage.value, orientation,
            totalPageCountForFreeFlow: jsonEncode(pageCountMap));
      } else {
        /* var currentPage =
            pageCountMap.containsKey('${pageController.page.toInt() + 1}')
                ? pageCountMap['${pageController.page.toInt() + 1}'] +
                    (currentPageOfCurrentPageView - 1)
                : pageController.page.toInt() + 1;*/
        await model.addLastReadBookDetails(
            widget.arguments.bookAnalyser.title,
            pageController.page.toInt() + 1,
            widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length,
            orientation);
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    widget.arguments.bookAnalyser.bookReadingOrdersMap.entries
        .forEach((element) {
      epubPageViewStateList.add(GlobalKey<_FreeFlowEpubPageViewState>());
      //epubPageViewStateList1.add(GlobalKey<_FreeFlowEpubPageViewState>());
    });
    return BaseWidget<EpubViewPageViewModel>(
      model: EpubViewPageViewModel(
          ulektzApis: Provider.of(context),
          bookId: widget.arguments.bookAnalyser.bookId),
      onModelReady: (model) async {
        await model.getBookmarkPageNumbers();
      },
      builder: (context, model, child) {
        epubViewPageViewModel = model;
        if (epubViewPageViewModel.bookmarkPageNumberList.contains(0))
          isBookmark.value = true;
        return WillPopScope(
          onWillPop: () async {
            /* if (panelController.isPanelShown) {
                    panelController.hide();
                    return false;
                  } else {
                    await model.addLastReadBookDetails(
                        widget.arguments.bookAnalyser.title,
                        pageController.page.toInt() + 1,
                        widget.arguments.bookAnalyser.bookReadingOrdersMap.entries
                            .length);
                  }
                  return true;*/
            return await _backPress(model);
          },
          child: StreamBuilder<String>(
            stream: epubThemeColorStreamController.stream,
            initialData: EpubColorTheme.PUBLISHER_DEFAULT.name,
            builder: (context, snapshot) {
              return Scaffold(
                key: _scaffoldKey,
                appBar: AppBar(
                  backgroundColor: _getBackgroundColor(snapshot.data),
                  titleSpacing: 2,
                  title: Text(
                    widget.arguments.bookAnalyser.title,
                    style: TextStyle(
                        color: _getTextColor(snapshot.data), fontSize: 19),
                  ),
                  actions: _appBarActions(snapshot.data),
                  leading: IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: _iconColor(snapshot.data),
                    ),
                    onPressed: () async {
                      if (await _backPress(model)) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
                endDrawer: _sideDrawer(),
                body: Container(
                  color: Colors.white,
                  child: _epubForegroundAndBackgroundView(model, snapshot.data),
                ),
                //body: SlideHomePage(),
              );
            },
          ),
        );
      },
    );
  }

  _sideDrawer() {
    return FreeFlowEpubMenuDrawer(
      bookAnalyser: widget.arguments.bookAnalyser,
      onOpenTopics: () => panelController.show(),
      onFontSizeChange: (newSize) {
        //refreshEpubStreamController.add(true);
        //pageController.jumpToPage(pageController.page.toInt());
        showLog(
            "FreeFlowEpubPageView :: endDrawer() onFontSizeChange() :: ${pageController.page.toInt()}");
        var orderList = Iterable<int>.generate(widget
                .arguments.bookAnalyser.bookReadingOrdersMap.entries.length)
            .toList();
        for (int i = 0; i < orderList.length; i++) {
          pageCountMap['${i + 1}'] = 0;
        }
        showLog(
            "FreeFlowEpubPageView :: endDrawer() onFontSizeChange() :: ${jsonEncode(pageCountMap)}");
        epubPageViewStateList[pageController.page.toInt()]
            .currentState
            .isShowProgress
            .value = true;
        epubPageViewStateList[pageController.page.toInt()]
            .currentState
            .refresh();
        //totalPage.value = 0;
        isRenderingProcessStarted = true;
        runBackgroundTask.value = true;
        showRenderingLoadingProgress.value = true;
        renderingProgressValue.value = 0;
        backgroundPageController.jumpToPage(0);

        showLog(
            "FreeFlowEpubPageView :: endDrawer() onFontSizeChange() :: $newSize");
        //setState(() {});
      },
      onThemeChange: (String themeColor) {
        epubThemeColorStreamController.add(themeColor);
        epubPageViewStateList[pageController.page.toInt()]
            .currentState
            .isShowProgress
            .value = true;
        epubPageViewStateList[pageController.page.toInt()]
            .currentState
            .refresh();
      },
      navigateWhenClosed: (int pageNumber) {
        /*String js = "function f(){var r = document.getElementById('"
                          + strAnchor
                          + "').getBoundingClientRect();"
                          + "window.interface.logRect(r.left,r.top,r.right,r.bottom);"
                          + "return r.left; } "
                          + "window.interface.setxy(f());";*/
        /* String js = "function f(){var r = document.getElementById('"
                          + strAnchor
                          + "').getBoundingClientRect();"
                          + "window.interface.logRect(r.left,r.top,r.right,r.bottom);"
                          + "return r.left; } "
                          + "window.interface.setxy(f());";
                      wvERRenderView.loadUrl("javascript:(function(){" + (js)
                          + "})()");
                      strAnchor = null;*/
        showHighlightOrNotesPage = true;
        pageController.animateToPage(pageNumber,
            duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
      },
      onColorChanged: (HighlightTable highlightTable) async {
        showLog(
            "EpubView :: _showPopupMenu() :: onColorChanged ${highlightTable.chapterId} :: ${pageController.page.toInt()}");
        if (highlightTable.chapterId == pageController.page.toInt()) {
          showLog("EpubView :: _showPopupMenu() :: onColorChanged STEP 1 ");
          await epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .changeNotesColor(highlightTable, highlightTable.colorCode);
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .highlightTextList
              .forEach((element) {
            if (element.highlightId == highlightTable.highlightId) {
              element.colorCode = highlightTable.colorCode;
            }
          });
        }
      },
      onNotesDeleted: (HighlightTable highlightTable) async {
        if (highlightTable.chapterId == pageController.page.toInt()) {
          await epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .removeHighlight(
                  [highlightTable.startPos, highlightTable.endPos]);
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .highlightTextList
              .removeWhere((element) =>
                  element.highlightId == highlightTable.highlightId);
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              ._webController
              .clearFocus();
        }
      },
      onDeleteHighlight: (HighlightTable highlight) async {
        await epubViewPageViewModel.removeHighlight(highlight.highlightId);
        if (highlight.chapterId == pageController.page.toInt()) {
          await epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .removeHighlight([highlight.startPos, highlight.endPos]);
          await epubPageViewStateList[pageController.page.toInt()]
              .currentState
              ._webController
              .clearFocus();
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .highlightTextList
              .removeWhere(
                  (element) => element.highlightId == highlight.highlightId);
        }
      },
      onDeleteBookmark: (int chapterId) {
        epubViewPageViewModel.getBookmarkPageNumbers();
        showLog(
            "EpubView :: _showPopupMenu() :: onDeleteBookmark ${pageController.page.toInt()} :: $chapterId ");
        if (pageController.page.toInt() == chapterId) {
          Timer(Duration(seconds: 1), () {
            isBookmark.value = false;
          });
        }
      },
      onNotesTitleChanged: (HighlightTable highlightTable, String title) {
        showLog(
            "EpubView :: _showPopupMenu() :: onTitleChanged STEP 1 :: ${highlightTable.chapterId} :: ${pageController.page.toInt()}");
        if (highlightTable.chapterId == pageController.page.toInt()) {
          showLog(
              "EpubView :: _showPopupMenu() :: onTitleChanged STEP 2 :: ${highlightTable.chapterId} :: ${pageController.page.toInt()}");
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .highlightTextList
              .forEach((element) {
            if (element.highlightId == highlightTable.highlightId) {
              showLog(
                  "EpubView :: _showPopupMenu() :: onTitleChanged STEP 3 :: ${highlightTable.chapterId} :: ${pageController.page.toInt()}");
              element.noteText = title;
            }
          });
        } else {
          showLog(
              "EpubView :: _showPopupMenu() :: onTitleChanged STEP 4 :: ${highlightTable.chapterId} :: ${pageController.page.toInt()}");
        }
      },
    );
  }

  _epubForegroundAndBackgroundView(
      EpubViewPageViewModel model, String colorTheme) {
    return Container(
      color: _getBackgroundColor(colorTheme),
      child: Stack(
        children: [
          FutureBuilder<bool>(
              future: initCompleter.future,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Stack(
                    children: [
                      Container(
                        color: _getBackgroundColor(colorTheme),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: ValueListenableBuilder<bool>(
                            valueListenable: runBackgroundTask,
                            builder: (context, value, child) {
                              return value
                                  ? PageView(
                                      controller: backgroundPageController,
                                      physics: NeverScrollableScrollPhysics(),
                                      //children: List.generate(1000, (index) => PdfView(path: widget.path)),
                                      /*children: Iterable<int>.generate(widget.arguments.bookAnalyser
                                .bookReadingOrdersMap.entries.length)
                            .toList()
                            .map((index) {
                          return _foregroundPageView(index);
                        }).toList(),*/
                                      children: List.generate(
                                          widget
                                              .arguments
                                              .bookAnalyser
                                              .bookReadingOrdersMap
                                              .entries
                                              .length,
                                          (index) =>
                                              _backgroundPageView(index)),
                                    )
                                  : SizedBox();
                            },
                          ),
                        ),
                      ),
                      Container(
                        color: _getBackgroundColor(colorTheme),
                        width: double.infinity,
                        height: double.infinity,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: PageView(
                          controller: pageController,
                          physics: NeverScrollableScrollPhysics(),
                          //children: List.generate(1000, (index) => PdfView(path: widget.path)),
                          /*children: Iterable<int>.generate(widget.arguments.bookAnalyser
                          .bookReadingOrdersMap.entries.length)
                      .toList()
                      .map((index) {
                    return _foregroundPageView(index, colorTheme);
                  }).toList(),*/
                          children: List.generate(
                              widget.arguments.bookAnalyser.bookReadingOrdersMap
                                  .entries.length,
                              (index) =>
                                  _foregroundPageView(index, colorTheme)),
                        ),
                      ),
                      //_topView(),
                      Positioned(
                          bottom: 0, child: _bottomView(model, colorTheme)),
                    ],
                  );
                }
                return Center(child: CircularProgressIndicator());
              }),
          //_bottomView(model),
          SlidingUpPanel(
            controller: panelController,
            maxHeight: CustomAppTheme.fullHeight(context) * 0.7,
            minHeight: 200.0,
            parallaxEnabled: true,
            parallaxOffset: .5,
            body: Container(),
            panelBuilder: (sc) => _contentsBottomSheet(sc),
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0)),
            onPanelSlide: (double pos) {
              //if(pos == 0) panelController.hide();
            },
            onPanelClosed: () {
              //panelController.hide();
            },
          ),
        ],
      ),
    );
  }

  _foregroundPageView(int index, String colorTheme) {
    return FreeFlowEpubPageView(
      key: epubPageViewStateList[index],
      currentPage: index,
      currentPageOfWebView: currentPageOfCurrentPageView,
      drmBook: widget.arguments.bookAnalyser.drmBook,
      encryptionType: widget.arguments.bookAnalyser.encryptionType,
      bookId: widget.arguments.bookAnalyser.bookId,
      rootPath: widget.arguments.bookAnalyser.rootPath,
      path: widget.arguments.bookAnalyser.bookReadingOrdersMap.entries
          .toList()[index]
          .value,
      fileKey: widget.arguments.bookAnalyser.aelId,
      colorTheme: colorTheme,
      forBackgroundProcess: false,
      onSwipeChanged: (bool value) {
        isVisible.value = value;
      },
      onPageCountChanged: (int currentPage, int pageCount) async {
        // if (!pageCountMap.keys.contains(
        //     "${pageController.page.toInt() + 1}")) {
        //   pageCountMap[currentPage.toString()] =
        //       pageCount;
        // }
        totalPageOfCurrentPageView = pageCount;
        if (pageCountMap[currentPage.toString()] == 0)
          pageCountMap[currentPage.toString()] = pageCount;
        showLog(
            "FreeFlowEpubPageView :: _foregroundPageView onPageCountChanged() currentPage = $currentPage :: pageCount = $pageCount");
        if (isBackwardButtonClickWhileBackgroundProcessing) {
          var widthPixel = (scrollWidthPerPage + 20) *
              MediaQuery.of(context).devicePixelRatio;
          currentPageOfCurrentPageView = pageCount;
          await epubPageViewStateList[pageController.page.toInt()]
              .currentState
              ._webController
              .scrollTo(
                  x: ((currentPageOfCurrentPageView - 1) * widthPixel.toInt()),
                  y: 0);
          isBackwardButtonClickWhileBackgroundProcessing = false;
        }
        if (isSlideToMoveAnotherPage) {
          var widthPixel = (scrollWidthPerPage + 20) *
              MediaQuery.of(context).devicePixelRatio;
          showLog(
              "FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 5 ${pageController.page.toInt()} :: $currentPageOfCurrentPageView");
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .isShowProgress
              .value = true;
          showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 6");
          await epubPageViewStateList[pageController.page.toInt()]
              .currentState
              ._webController
              .scrollTo(
                  x: ((currentPageOfCurrentPageView - 1) * widthPixel.toInt()),
                  y: 0,
                  animated: true);
          showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 7");
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              .isShowProgress
              .value = false;
          showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 8");
          isSlideToMoveAnotherPage = false;
        }

        if (showHighlightOrNotesPage) {
          //2755, end_pos: 2765
          //Log.e("EpubReaderActivity","setPageCount() :: strAnchor :: " + strAnchor);
/*          String js = "function f(){var r = document.getElementById('"
              + 'h2755'
              + "').getBoundingClientRect();"
              + "window.interface.logRect(r.left,r.top,r.right,r.bottom);"
              + "return r.left; } "
              + "window.interface.setxy(f());";
          wvERRenderView.loadUrl("javascript:(function(){" + (js)
              + "})()");
          strAnchor = null;*/
          var startPos = 2755;
          //start_pos: 1671, end_pos: 1675
          var xvalue = await epubPageViewStateList[pageController.page.toInt()]
              .currentState
              ._webController
              .evaluateJavascript(
                  source:
                      '''document.getElementById('2755').getBoundingClientRect().left''');
          showLog(
              "FreeFlowEpubPageView :: _foregroundPageView() onPageCountChanged showHighlightOrNotesPage :: $xvalue ");
          showHighlightOrNotesPage = false;
        }
      },
      widthOfPage: (int widthOfPage) {
        if (scrollWidthPerPage == null) scrollWidthPerPage = widthOfPage;
      },
      onWindowTouch: () {
        if (panelController.isPanelShown) panelController.hide();
      },
      //onMoveLeft: () => _moveLeft(),
      //onMoveRight: () => _moveRight(),
    );
  }

  _backgroundPageView(int index) {
    showLog("FreeFlowEpubPageView :: _backgroundPageView 1 start");
    return FreeFlowEpubPageView(
      //key: epubPageViewStateList1[index],
      key: UniqueKey(),
      currentPage: index,
      drmBook: widget.arguments.bookAnalyser.drmBook,
      encryptionType: widget.arguments.bookAnalyser.encryptionType,
      bookId: widget.arguments.bookAnalyser.bookId,
      rootPath: widget.arguments.bookAnalyser.rootPath,
      path: widget.arguments.bookAnalyser.bookReadingOrdersMap.entries
          .toList()[index]
          .value,
      fileKey: widget.arguments.bookAnalyser.aelId,
      forBackgroundProcess: true,
      onSwipeChanged: (bool value) {
        isVisible.value = value;
      },
      onPageCountChanged: (int currentPage, int pageCount) async {
        /*var scrollWidthForAllPages =
            (await epubPageViewStateList1[currentPage - 1]
                .currentState
                ._webController
                .evaluateJavascript(
                    source: "document.documentElement.scrollWidth;"));
        var totalPages =
            (scrollWidthForAllPages / (scrollWidthPerPage + 20)).ceil();*/
        //pageCountMap[currentPage.toString()] = totalPages;
        if (isRenderingProcessStarted) {
          totalPage.value = 0;
          isRenderingProcessStarted = false;
        }
        pageCountMap[currentPage.toString()] = pageCount;
        showLog(
            "FreeFlowEpubPageView :: _backgroundPageView onPageCountChanged() currentPage = $currentPage :: pageCount = $pageCount");
        //pageCountMap.
        totalPage.value = totalPage.value + pageCount;
        showLog(
            "FreeFlowEpubPageView :: onPageCountChanged() totalPage ${totalPage.value}");
        showLog(
            "FreeFlowEpubPageView :: onPageCountChanged() $currentPage :: ${widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length}");
        if (currentPage <
            widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length) {
          renderingProgressValue.value = currentPage /
              widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length;
          backgroundPageController
              .jumpToPage(backgroundPageController.page.toInt() + 1);
          showLog(
              "FreeFlowEpubPageView :: onPageCountChanged() :: ${json.encode(pageCountMap)}");
        } else if (currentPage ==
            widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length) {
          var pageCountMapList = pageCountMap.values.toList();
          var from = 0;
          for (int i = 0; i < pageCountMapList.length; i++) {
            if (pageController.page == i) {
              showLog(
                  "FreeFlowEpubPageView :: onPageCountChanged() complete if step 1:: $i :: $from");
              from = from + currentPageOfCurrentPageView;
              showLog(
                  "FreeFlowEpubPageView :: onPageCountChanged() complete if step 2:: $i :: $from");
              this.currentPage.value = from.toDouble();
              break;
            } else {
              from = from + pageCountMapList[i];
              showLog(
                  "FreeFlowEpubPageView :: onPageCountChanged() complete else :: $i :: $from");
            }
          }
          showRenderingLoadingProgress.value = false;
        }
      },
      widthOfPage: (int width) {
        if (scrollWidthPerPage == null) scrollWidthPerPage = width;
      },
      onWindowTouch: () {},
    );
  }

  _bottomView(EpubViewPageViewModel model, String colorTheme) {
    //showLog("EpubView :: _bottomView() :: ${pageController.page}");
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Opacity(
          opacity: 0.88,
          child: ValueListenableBuilder<bool>(
            valueListenable: isBookmark,
            builder: (context, value, child) {
              return IconButton(
                // icon: Icon(value ? Icons.bookmark : Icons.bookmark_border,
                //     color: Colors.green, size: 26),
                icon: Icon(value ? Icons.bookmark : Icons.bookmark_border,
                    color: Color(0xffEE3F3F), size: 28),
                onPressed: () async {
                  if (!isBookmark.value) {
                    /*await model.addBookmark(
                        pageController.page.toInt(),
                        DateTime.now().toString(),
                        widget
                            .arguments
                            .bookAnalyser
                            .tableOfContentItemList[pageController.page.toInt()]
                            .value);*/
                    await model.addBookmark(
                        pageController.page.toInt(),
                        DateTime.now().toString(),
                        widget
                            .arguments
                            .bookAnalyser
                            .tableOfContentItemList[pageController.page.toInt()]
                            .value);
                  } else {
                    await model.deleteBookmark(pageController.page.toInt());
                  }
                  isBookmark.value = !isBookmark.value;
                },
              );
            },
          ),
        ),
        Opacity(
          opacity: 0.88,
          child: Container(
            width: CustomAppTheme.fullWidth(context),
            height: 70,
            decoration: BoxDecoration(
              color: _getBackgroundColor(colorTheme),
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 2.7),
                  blurRadius: 3,
                )
              ],
            ),
            child: Row(
              children: [
                Material(
                  color: Colors.transparent,
                  shape: CircleBorder(),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(50),
                    onTap: () => _moveLeft(),
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(18.0, 12.0, 12.0, 12.0),
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: _iconColor(colorTheme),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 11,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([
                        showRenderingLoadingProgress,
                        renderingProgressValue,
                        currentPage
                      ]),
                      builder: (context, value) {
                        return showRenderingLoadingProgress.value
                            //true
                            //renderingProgressValue.value != 1
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: LinearProgressIndicator(
                                  value:
                                      renderingProgressValue.value.toDouble(),
                                  //value: 0.7,
                                  //value: 0.5,
                                  minHeight: 4.6,
                                  backgroundColor:
                                      Colors.grey.withOpacity(0.25),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      buttonColor),
                                ),
                              )
                            : _sliderForMovePage();
                      },
                    ),
                  ),
                ),
                Container(
                  //color: Colors.redAccent,
                  child: Row(
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge([
                          showRenderingLoadingProgress,
                          currentPage,
                          totalPage
                        ]),
                        builder: (context, snapshot) {
                          return showRenderingLoadingProgress.value
                              //true
                              ? SizedBox()
                              : Padding(
                                  padding: const EdgeInsets.only(left: 15.0),
                                  child: Text(
                                    '${(currentPage.value).toInt()}/${totalPage.value}',
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: _getTextColor(colorTheme)),
                                  ),
                                );
                        },
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(50),
                          onTap: () => _moveRight(),
                          child: Padding(
                            padding: const EdgeInsets.all(13.0),
                            child: Icon(
                              Icons.arrow_forward_ios,
                              color: _iconColor(colorTheme),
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

  _moveLeft() async {
    showLog(
        "FreeFlowEpubView :: _moveLeft() :: STEP 0 :: ${jsonEncode(pageCountMap)}");
    showLog(
        "FreeFlowEpubView :: _bottomView() :: left STEP 1 :: $currentPageOfCurrentPageView :: ${totalPage.value.toInt()} > ${currentPage.value}");
    if (currentPage.value > 1) {
      //if (pageCountMap.entries.length > pageController.page.toInt()) {
      // if (pageController.page.toInt() != 0 ||
      //     currentPageOfCurrentPageView > 1) {
      currentPage.value = currentPage.value - 1;
      if (currentPageOfCurrentPageView == 1) {
        // if (!pageCountMap.keys
        //     .contains("${pageController.page.toInt()}")) {
        if (pageCountMap["${pageController.page.toInt()}"] == 0) {
          isBackwardButtonClickWhileBackgroundProcessing = true;
          await pageController.animateToPage(pageController.page.toInt() - 1,
              duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
        } else {
          await pageController.animateToPage(pageController.page.toInt() - 1,
              duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
          var widthPixel = (scrollWidthPerPage + 20) *
              MediaQuery.of(context).devicePixelRatio;
          currentPageOfCurrentPageView =
              pageCountMap["${pageController.page.toInt() + 1}"];
          epubPageViewStateList[pageController.page.toInt()]
              .currentState
              ._webController
              .scrollTo(
                  x: ((currentPageOfCurrentPageView - 1) * widthPixel.toInt()),
                  y: 0,
                  animated: true);
        }
      } else {
        currentPageOfCurrentPageView = currentPageOfCurrentPageView - 1;
        //var extraPosition = (currentPageOfCurrentPageView - 1) * 1;
        var widthPixel =
            (scrollWidthPerPage + 20) * MediaQuery.of(context).devicePixelRatio;
        epubPageViewStateList[pageController.page.toInt()]
            .currentState
            ._webController
            .scrollTo(
                x: ((currentPageOfCurrentPageView - 1) * widthPixel.toInt()),
                y: 0,
                animated: true);
      }
    }
  }

  _moveRight() async {
    showLog(
        "FreeFlowEpubView :: _moveRight() :: STEP 0 :: ${jsonEncode(pageCountMap)}");
    showLog(
        "FreeFlowEpubView :: _bottomView() :: right STEP 1 :: ${totalPage.value.toInt()} > ${currentPage.value}");
    //if (totalPage.value > currentPage.value) {
    /*if (pageCountMap.entries.length >
                                    pageController.page.toInt() + 1 ||
                                totalPageOfCurrentPageView >
                                    currentPageOfCurrentPageView) {*/
    showLog(
        "FreeFlowEpubView :: _bottomView() :: right :: step 0 :: ${pageController.page.toInt() + 1} => ${pageCountMap["${pageController.page.toInt() + 1}"]} :: $currentPageOfCurrentPageView");
    /*if (pageCountMap["${pageController.page + 1}"] ==
                                currentPageOfCurrentPageView) {*/
    /*pageController.animateToPage(
                                pageController.page.toInt() + 1,
                                duration: Duration(milliseconds: 500),
                                curve: Curves.easeInOut);*/
    currentPage.value = currentPage.value + 1;
    if (pageCountMap["${pageController.page.toInt() + 1}"] <=
        currentPageOfCurrentPageView) {
      showLog("FreeFlowEpubView :: _bottomView() :: right :: step 1");
      currentPageOfCurrentPageView = 1;
      pageController.animateToPage(pageController.page.toInt() + 1,
          duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
    } else {
      /*var length = currentPageOfCurrentPageView *
          (CustomAppTheme.fullWidth(context).toInt() +
              (epubPageViewStateList[pageController.page.toInt()]
                  .currentState
                  .webViewPadding
                  .toInt()));*/
      /*var length = currentPageOfCurrentPageView *
          (CustomAppTheme.fullWidth(context).toInt());
      //length = 1000;
      showLog(
          "FreeFlowEpubView :: _bottomView() :: right :: step 2 :: $length");*/

      // epubPageViewStateList[pageController.page.toInt()]
      //     .currentState
      //     ._webController1
      //     .scrollTo(
      //         x: length,
      //         y: 0);

      /* var currentX1 = await epubPageViewStateList[pageController.page.toInt()]
          .currentState
          ._webController
          .getScrollX();
      var currentX = await epubPageViewStateList[pageController.page.toInt()]
          .currentState
          ._webController
          .evaluateJavascript(source: "document.documentElement.scrollLeft;");
      var scrollWidth = epubPageViewStateList[pageController.page.toInt()]
          .currentState
          .scrollWidthPerPage;
      showLog(
          "FreeFlowEpubView :: _bottomView() :: right :: scrollLeft :: $currentX1 :: $currentX :: page :: $currentPageOfCurrentPageView");
      showLog(
          "FreeFlowEpubView :: _bottomView() :: right :: scrollLeft :: $currentX1 :: ${(currentPageOfCurrentPageView - 1) * scrollWidth} :: page :: $currentPageOfCurrentPageView");*/

      //scroll("window.focus();window.scrollTo(${(currentPageOfCurrentPageView * scrollWidth)}, 0);");

      //,behavior: 'smooth'

      //scroll("window.scrollBy($scrollWidth, 0);");

      /*scroll(
          '''window.scrollBy({top: 0, left: ${scrollWidth + 20},behavior: 'smooth'});''');

      scroll(
          '''window.scroll({top: 0, left: ${currentX + scrollWidth + 20}, behavior: 'smooth'});''');*/

      /*var clientWidth = await epubPageViewStateList[pageController.page.toInt()]
          .currentState
          ._webController
          .evaluateJavascript(source: "document.documentElement.clientWidth");
      showLog(
          "FreeFlowEpubView :: _bottomView() :: right :: clientWidth :: $clientWidth");*/

      /*epubPageViewStateList[pageController.page.toInt()]
          .currentState
          ._webController1
          .scrollTo(x: currentX1 + clientWidth, y: 0);*/

      /* final RenderBox renderBoxRed =
          epubPageViewStateList[pageController.page.toInt()]
              .currentContext
              .findRenderObject();
      final sizeRed = renderBoxRed.size;*/

      //var widthPixel = (CustomAppTheme.fullWidth(context).toInt() + 20) * MediaQuery.of(context).devicePixelRatio;
      var widthPixel =
          (scrollWidthPerPage + 20) * MediaQuery.of(context).devicePixelRatio;

      //1270
      //var extraPosition = (currentPageOfCurrentPageView - 1) * 1;
      epubPageViewStateList[pageController.page.toInt()]
          .currentState
          ._webController
          .scrollTo(
              x: (currentPageOfCurrentPageView * widthPixel.toInt()),
              y: 0,
              animated: true);

      //scroll("window.focus();window.scrollTo(5200, 0);");
      //scroll("setTimeout(window.scrollTo(4500,0),100);");

      showLog(
          "FreeFlowEpubView :: _bottomView() :: right :: scrollLeft :: COMPLETE :: $widthPixel");
      //scroll("window.scrollTo(${length-(currentPageOfCurrentPageView * 20)}, 0);");
      //_webController1.scrollTo(x: 500, y: null)
      currentPageOfCurrentPageView = currentPageOfCurrentPageView + 1;
    }
    //}
  }

  _sliderForMovePage() {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: SliderTheme(
        data: SliderThemeData(
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 9.6),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 24.0),
            thumbColor: buttonColor,
            inactiveTrackColor: buttonColor.withOpacity(0.3),
            activeTrackColor: buttonColor,
            // trackShape: BookReadSliderTrackShape()
            ),
        child: Slider(
          //value: currentPage.value.toDouble() + 1.0,
          value: currentPage.value.toDouble(),
          min: 1,
          //max: widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length.toDouble(),
          max: totalPage.value == 0 ? 1.0 : totalPage.value.toDouble(),
          /*divisions:
              widget.arguments.bookAnalyser.bookReadingOrdersMap.entries.length -
                  1,*/
          //activeColor: Colors.blue,
          //inactiveColor: Colors.grey.withOpacity(0.45),
          //label: '${valueHolder.round()}',
          onChanged: (double newValue) {
            if (totalPage.value > newValue) {
              currentPage.value = newValue;
            }
          },
          onChangeEnd: (double newValue) async {
            _navigateToAnotherPage(newValue.toInt(), true);
            /*showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 4");
            var widthPixel = (scrollWidthPerPage + 20) *
                MediaQuery.of(context).devicePixelRatio;
            showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 5");
            epubPageViewStateList[pageController.page.toInt()]
                .currentState
                .isShowProgress
                .value = true;
            showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 6");
            await epubPageViewStateList[pageController.page.toInt()]
                .currentState
                ._webController
                .scrollTo(
                    x: (currentPageOfCurrentPageView * widthPixel.toInt()),
                    y: 0,
                    animated: true);
            showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 7");
            epubPageViewStateList[pageController.page.toInt()]
                .currentState
                .isShowProgress
                .value = false;
            showLog("FreeFlowEpubView :: _bottomView() :: onChangeEnd() STEP 8");*/
          },
        ),
      ),
    );
  }

  scroll(String source) async {
    await epubPageViewStateList[pageController.page.toInt()]
        .currentState
        ._webController
        .evaluateJavascript(source: source);
  }

  Widget _contentsBottomSheet(ScrollController sc) {
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: Stack(
        children: [
          ListView(
            controller: sc,
            children: <Widget>[
              SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 33,
                    height: 5,
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.all(Radius.circular(12.0))),
                  ),
                ],
              ),
              SizedBox(height: 18.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    "Contents",
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 24.0,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15.0),
              ListView.builder(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                itemCount:
                    widget.arguments.bookAnalyser.tableOfContentItemList.length,
                itemBuilder: (context, index) {
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        showLog(
                            "FreeFlowEpubView :: _contentsBottomSheet() :: ${widget.arguments.bookAnalyser.tableOfContentItemList[index].key}");
                        var fileName;
                        if (widget.arguments.bookAnalyser
                            .tableOfContentItemList[index].key
                            .contains('#')) {
                          fileName = widget.arguments.bookAnalyser
                              .tableOfContentItemList[index].key
                              .substring(
                                  0,
                                  widget.arguments.bookAnalyser
                                      .tableOfContentItemList[index].key
                                      .lastIndexOf('#'));
                        } else {
                          fileName = widget.arguments.bookAnalyser
                              .tableOfContentItemList[index].key;
                        }
                        showLog(
                            "FreeFlowEpubView :: _contentsBottomSheet() :: $fileName");
                        Iterable<int>.generate(widget.arguments.bookAnalyser
                                .bookReadingOrdersMap.entries.length)
                            .toList()
                            .forEach((index) {
                              String valuekey =widget.arguments.bookAnalyser.bookReadingOrdersMap
                                  .entries
                                  .toList()[index]
                                  .value;
                              String g = valuekey.substring(valuekey.lastIndexOf("/")+1,valuekey.length);
                              print("value $g");
                          if (fileName ==
                              widget.arguments.bookAnalyser.bookReadingOrdersMap
                                  .entries
                                  .toList()[index]
                                  .value || fileName==g) {
                            panelController.hide();
                            pageController.animateToPage(index,
                                duration: Duration(milliseconds: 500),
                                curve: Curves.easeInOut);
                            currentPage.value = index.toDouble();
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 14),
                            Padding(
                              padding: const EdgeInsets.only(top: 5.0),
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                    color: orangeColor, shape: BoxShape.circle),
                                //child: Center(child: Text('${index + 1}', style: TextStyle(color: Colors.white),)),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: pageController.page.toInt() == index
                                  ? Text(
                                      widget.arguments.bookAnalyser
                                          .tableOfContentItemList[index].value,
                                      style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.green,
                                          fontWeight: FontWeight.w500),
                                    )
                                  : Text(
                                      widget.arguments.bookAnalyser
                                          .tableOfContentItemList[index].value,
                                      style: TextStyle(fontSize: 16),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 24),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.all(4.0),
                child: IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => panelController.hide(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _appBarActions(String color) {
    return [
      Padding(
        padding: const EdgeInsets.only(
            top: 8.0, bottom: 8.0, left: 0.0, right: 12.0),
        child: Material(
          shape: CircleBorder(),
          //color: Color(0xffF1F2F6),
          //color: Theme.of(context).hoverColor,
          color: _iconBackgroundColor(color),
          child: InkWell(
            borderRadius: BorderRadius.circular(50),
            onTap: () {
              _scaffoldKey.currentState.openEndDrawer();
            },
            splashColor: Colors.grey.withOpacity(0.5),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                Icons.menu,
                size: 23,
                color: _iconColor(color),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  _getBackgroundColor(String colorTheme) {
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name)
      return Color(0xffffffff);
    else if (colorTheme == EpubColorTheme.SEPIA.name)
      return Color(0xffeae6db);
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xff000000);
  }

  _getTextColor(String colorTheme) {
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name ||
        colorTheme == EpubColorTheme.SEPIA.name)
      return Color(0xff000000);
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xffffffff);
  }

  _iconBackgroundColor(String colorTheme) {
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name ||
        colorTheme == EpubColorTheme.SEPIA.name)
      return lightIconBackgroundColor;
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return darkIconBackgroundColor;
  }

  _iconColor(String colorTheme) {
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name ||
        colorTheme == EpubColorTheme.SEPIA.name)
      return Color(0xff000000);
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xffffffff);
  }
}

class FreeFlowEpubPageView extends StatefulWidget {
  final Key key;
  final int currentPage;
  final int currentPageOfWebView;
  final String bookId;
  final String rootPath;
  final String path;
  final String fileKey;
  String encryptionType;
  final String colorTheme;
  final bool forBackgroundProcess;
  final int drmBook;
  final Function(bool value) onSwipeChanged;
  final Function(int currentPage, int pageCount) onPageCountChanged;
  final Function(int widthPerPage) widthOfPage;
  final Function() onWindowTouch;
  final Function onMoveLeft;
  final Function onMoveRight;

  FreeFlowEpubPageView({
    this.key,
    this.currentPage,
    this.currentPageOfWebView,
    this.bookId,
    this.rootPath,
    this.path,
    this.fileKey,
    this.colorTheme,
    this.forBackgroundProcess,
    this.drmBook,
    this.encryptionType,
    this.onSwipeChanged,
    this.onPageCountChanged,
    this.widthOfPage,
    this.onWindowTouch,
    this.onMoveLeft,
    this.onMoveRight,
  }) : super(key: key);

  @override
  _FreeFlowEpubPageViewState createState() => _FreeFlowEpubPageViewState();
}

class _FreeFlowEpubPageViewState extends State<FreeFlowEpubPageView> {
  InAppWebViewController _webController;
  double webViewHeight = 100;
  bool isAbleToLoad = false;
  int oldScrollValue = 0;
  TextEditingController _textEditingController = TextEditingController();
  double webViewPadding = 20.0;
  int scrollWidthPerPage;
  int scrollHeightPerPage;
  int scrollWidthForAllPages;
  bool isCompletelyLoad = false;

  var result = Map<String, dynamic>.from(
      {'bottom': 693, 'left': 212 / 2, 'right': 244.140625, 'top': 669 / 2});

  //ValueNotifier<bool> isShowMenu = ValueNotifier(false);
  var selectedColor = HighlightColor.YELLOW.name;
  StreamController isShowMenuStream = StreamController<bool>();
  ValueNotifier<bool> isShowProgress = ValueNotifier(true);

  TextEditingController _notesTitleTextEditingController =
      TextEditingController();
  List<HighlightTable> highlightTextList = [];
  var selectedTextRange;
  bool listenTextSelectionChange = false;
  int webViewWidth = 100;

  @override
  void dispose() {
    super.dispose();
    isShowMenuStream.close();
  }

  refresh() {
    //setState(() {});
    splitWebPageView();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isShowProgress,
      builder: (context, value, child) {
        return IndexedStack(
          index: value ? 0 : 1,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 68.0),
              child: Container(
                color: widget.colorTheme == EpubColorTheme.SEPIA.name
                    ? Color(0xffeae6db)
                    : widget.colorTheme == EpubColorTheme.NIGHT_MODE.name
                        ? Colors.black
                        : Colors.white,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            BaseWidget<EpubViewPageViewModel>(
              model: EpubViewPageViewModel(
                  ulektzApis: Provider.of(context), bookId: widget.bookId),
              builder: (context, model, child) {
                showLog("EpubView :: build() STEP 1");
                return webView2(model);
              },
            ),
          ],
        );
        /*return BaseWidget<EpubViewPageViewModel>(
          model: EpubViewPageViewModel(
              ulektzApis: Provider.of(context), bookId: widget.bookId),
          builder: (context, model, child) {
            showLog("EpubView :: build() STEP 1");
            return webView2(model);
          },
        );*/
      },
    );
    //return webView2();
  }

  webView2(EpubViewPageViewModel model) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(
              top: 10.0,
              left: webViewPadding,
              right: webViewPadding,
              bottom: webViewPadding + 55),
          child: FutureBuilder<String>(
              future: DecryptFile().freeFlowHtml(
                  drmBook: widget.drmBook,
                  encryptionType: widget.encryptionType,
                  key: '${widget.fileKey}PragaTii',
                  filePath: File('${widget.rootPath}/${widget.path}').path,
                  rootPath: File('${widget.rootPath}').path,
                  forBackgroundProcess: widget.forBackgroundProcess),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  showLog(
                      "EpubView :: webView2() :: URL :: file://${widget.rootPath}/sample.xhtml");
                  return InAppWebView(
                    //key: UniqueKey(),
                    onScrollChanged:
                        (InAppWebViewController controller, int x, int y) {
                      if (oldScrollValue > y)
                        widget.onSwipeChanged(true); // up
                      else
                        widget.onSwipeChanged(false); // down
                      oldScrollValue = y;
                    },
                    androidOnScaleChanged: (InAppWebViewController controller,
                        double oldScale, double newScale) {
                      widget.onSwipeChanged(true);
                    },
                    contextMenu: ContextMenu(
                      options: ContextMenuOptions(
                          hideDefaultSystemContextMenuItems: true),
                      /*menuItems: [
                        ContextMenuItem(
                          androidId: 1,
                          iosId: '2',
                          title: 'Highlight',
                          action: () => _addHighlight(model),
                        ),
                        ContextMenuItem(
                          androidId: 3,
                          iosId: '4',
                          title: 'Note',
                          action: () => _showAddOrEditNotesDialog(model),
                        )
                      ],*/
                    ),
                    //initialUrl: 'data:text/html;base64,${base64Encode(const Utf8Encoder().convert(snapshot.data))}',
//              initialData: InAppWebViewInitialData(
//                  //data: Uri.dataFromString(snapshot.data).toString()
//                  data: snapshot.data),
                    //initialUrl: 'https://flutter.io/',
                    //initialUrl: "file:///android_asset/flutter_assets/assets/test.html",
                    //initialUrl: "file:///android_asset/flutter_assets/assets/java_script/css/ch01.xhtml",
                    //webView.loadUrl("file:///android_asset/flutter_assets/" + url);
                    //initialUrl: 'file://${widget.rootPath}/sample.xhtml',
                    //initialUrl: snapshot.data,
                    initialUrlRequest: URLRequest(url: Uri.file(snapshot.data)),
                    initialOptions: InAppWebViewGroupOptions(
                      ios: IOSInAppWebViewOptions(),
                      android: AndroidInAppWebViewOptions(
                        allowFileAccess: true,
                        allowContentAccess: true,
                        //allowFileAccessFromFileURLs: true,
                        //allowUniversalAccessFromFileURLs: true,
                        //defaultFixedFontSize: 10,
                        //loadWithOverviewMode: false,
                        //useWideViewPort: false,
                        //defaultFontSize: 10,
                        //forceDark: AndroidForceDark.FORCE_DARK_ON,
                        //blockNetworkImage: true
                      ),
                      crossPlatform: InAppWebViewOptions(
                        useOnLoadResource: true,
                        supportZoom: false,
                        horizontalScrollBarEnabled: false,
                        verticalScrollBarEnabled: false,
                        disableVerticalScroll: true,
                        disableHorizontalScroll: true,
                        //debuggingEnabled: true,
                        //minimumFontSize: 10,document.getElementsByTagName("body")[0].style.fontSize = "114%";
                        preferredContentMode: UserPreferredContentMode.DESKTOP,
                        useShouldOverrideUrlLoading: true,
                      ),
                    ),
                    onWebViewCreated:
                        (InAppWebViewController controller) async {
                      _webController = controller;
                      _webController.requestFocusNodeHref();
                      showLog("EpubView :: onWebViewCreated() 1");
                      //await _webController1.injectJavascriptFileFromAsset(assetFilePath: 'assets/java_script/HighlightedString.js');
                      //_webController1.loadUrl(url: "javascript:(function(){setselectionrange(document.body,100,100,highlight,yellow);})()");
                      showLog("EpubView :: onWebViewCreated() 2");
                      handleInterface();
//                _webController1.addJavaScriptHandler(
//                    handlerName: 'handlerFoo',
//                    callback: (args) {
//                      // return data to JavaScript side!
//                      return {'bar': 'bar_value', 'baz': 'baz_value'};
//                    });
                    },
                    onConsoleMessage: (controller, consoleMessage) async {
                      showLog("onConsoleMessage :: $consoleMessage");
                      if (consoleMessage.message == "TOUCH EVENT") {
                        listenTextSelectionChange = false;
                        //dragController.hideWidget();
                        isShowMenuStream.add(false);
                        widget.onWindowTouch();
                      } else if (consoleMessage.message ==
                          "SELECTION CHANGE EVENT") {
                        if (listenTextSelectionChange) {
                          selectedTextRange =
                              await _webController.evaluateJavascript(
                                  source:
                                      "javascript:android.selection.getSelectedTextRange();");
                          isShowMenuStream.add(true);
                        }
                      } else if (consoleMessage.message == "SWIPE LEFT EVENT") {
                        showLog(
                            "onConsoleMessage :: SWIPE LEFT EVENT :: $consoleMessage");
                        widget.onMoveRight();
                      } else if (consoleMessage.message ==
                          "SWIPE RIGHT EVENT") {
                        showLog(
                            "onConsoleMessage :: SWIPE RIGHT EVENT :: $consoleMessage");
                        widget.onMoveLeft();
                      }
                      // it will print: {message: {"bar":"bar_value","baz":"baz_value"}, messageLevel: 1}
                    },
                    onLongPressHitTestResult:
                        (InAppWebViewController controller,
                            InAppWebViewHitTestResult hitTestResult) async {
                      /*showLog(
                          "EpubView :: webView2() :: gestureRecognizers() onLongPressHitTestResult");*/
                      var result = await _webController.evaluateJavascript(
                          source:
                              "javascript:android.selection.selectionChanged1();");
                      //var result1 = await _webController.evaluateJavascript(source: "javascript:android.selection.getSelectedTextRange();");
                      /*var result = await _webController1.loadUrl(
                          url: "javascript:android.selection.longTouch();");*/

                      scrollHeightPerPage =
                          (await _webController.evaluateJavascript(
                              source:
                                  "document.documentElement.clientHeight;"));
                      //{bottom: 573, left: 89.078125, right: 155.21875, top: 554}
                      //{bottom: 573, left: 89.078125, right: 155.21875, top: 554}
                      //{bottom: 597, left: 256.859375, right: 281.1875, top: 578}
                      // height = 465.0 :: (1240,580) :: {bottom: 549, left: 665.703125, right: 696.109375, top: 530}
                      //height = 465.0 :: (1240,580) :: {bottom: 501, left: 1210.96875, right: 1239.265625, top: 482}
                      var height =
                          MediaQuery.of(context).size.height - (152 + 135);
                      showLog(
                          "EpubView :: webView2() :: gestureRecognizers() onLongPressHitTestResult :: height = $height :: ($scrollWidthPerPage,$scrollHeightPerPage) :: $result");
                      if (result != null) {
                        this.result = result;
                        selectedTextRange = await _webController.evaluateJavascript(
                            source:
                                "javascript:android.selection.getSelectedTextRange();");
                        showLog(
                            "EpubView :: webView2() :: gestureRecognizers() onLongPressHitTestResult :: selectedTextRange :: $selectedTextRange");
                        var isAlreadySelectedNotes = false;
                        HighlightTable highlightDetails;
                        for (int i = 0; i < highlightTextList.length; i++) {
                          if (selectedTextRange[0] >=
                                  highlightTextList[i].startPos &&
                              selectedTextRange[1] <=
                                  highlightTextList[i].endPos) {
                            if (highlightTextList[i].type ==
                                HighlightType.Notes.name) {
                              isAlreadySelectedNotes = true;
                              highlightDetails = highlightTextList[i];
                            }
                            break;
                          }
                        }
                        if (isAlreadySelectedNotes) {
                          _showAddOrEditNotesDialog(model,
                              forEdit: true,
                              highlightDetails: highlightDetails);
                          /*_showAddOrEditNotesDialog1(model,
                                    forEdit: true, highlightDetails: highlightDetails);*/
                          //forEdit = true;
                          //selectedText = await _webController.getSelectedText();
                          //this.highlightDetails = highlightDetails;
                          //isVisibleAddNotesDialog.value = true;
                          listenTextSelectionChange = false;
                        } else {
                          isShowMenuStream.add(true);
                          listenTextSelectionChange = true;
                        }
                        //dragController.showWidget();
                      }
                      //this.result = result;
                      //isShowMenuStream.add(true);
                    },
                    onLoadStart:
                        (InAppWebViewController controller, Uri url) {},
                    onLoadStop:
                        (InAppWebViewController controller, Uri url) async {
                      //await _webController1.loadUrl(url: Uri.dataFromString(snapshot.data).toString());
                      await _loadResources(model);
                      await _highlightText(model);
                      //handleInterface();
                      //_webController1.scrollTo(x: 500, y: null);
                      splitWebPageView();
                      showLog("EpubView :: onLoadStop() ");
                    },
                    shouldOverrideUrlLoading:
                        (InAppWebViewController controller,
                            NavigationAction navigationAction) async {
                      //showLog("EpubView :: shouldOverrideUrlLoading() ${shouldOverrideUrlLoadingRequest.url}");
                      openWebBrowser(
                          context, navigationAction.request.url.toString());
                      return NavigationActionPolicy.CANCEL;
                    },
                  );
                }
                return Container(
                    color: Colors.white,
                    child: Center(child: CircularProgressIndicator()));
              }),
        ),
        //_showMenuOptions(),
        _showMenu1(model)
      ],
    );
  }

  splitWebPageView() async {
    // showLog(
    //     "FreeFlowEpubView :: splitWebPageView() :: ${(MediaQuery.of(context).size.width * MediaQuery.of(context).devicePixelRatio)}");
    showLog(
        "FreeFlowEpubView :: splitWebPageView() :: devicePixel :: ${(MediaQuery.of(context).devicePixelRatio)}");
    showLog(
        "FreeFlowEpubView :: splitWebPageView() :: width :: ${(MediaQuery.of(context).size.width)}");
    showLog(
        "FreeFlowEpubView :: splitWebPageView() :: height :: ${(MediaQuery.of(context).size.height)}");

    var epubTheme = EpubTheme(webController: _webController);

    var fontSize = await PreferenceHelper.getInt(PreferenceConst.epubFontSize);
    if (fontSize != 0) {
      await epubTheme.changeFontSize(fontSize);
    } else {
      var defaultFontSizeInPx = await _webController.evaluateJavascript(
          source:
              '''window.getComputedStyle(document.body,null).getPropertyValue("font-size");''');
      var defaultFontSize = await _webController
          .evaluateJavascript(source: '''parseInt('$defaultFontSizeInPx')''');
      showLog(
          "FreeFlowEpubView :: splitWebPageView() :: if else defaultFontSizeInPx :: $defaultFontSize");
      /*await PreferenceHelper.setInt(PreferenceConst.epubFontSize, defaultFontSize + 14);*/
      await PreferenceHelper.setInt(PreferenceConst.epubFontSize, 40);
    }

    String htmlPrefScript =
        await rootBundle.loadString('assets/java_script/HtmlPrefs.js');

    var fontStyle =
        await PreferenceHelper.getString(PreferenceConst.epubFontStyle);
    if (fontStyle.isNotEmpty) {
      //fontStyle != EpubTextFontStyle.PUBLISHER_DEFAULT.name &&
      showLog(
          "FreeFlowEpubView :: splitWebPageView() :: if fontStyle :: $fontStyle");
      await epubTheme.changeFontStyle(fontStyle, htmlPrefScript);
    }

    var textAlignment =
        await PreferenceHelper.getString(PreferenceConst.epubTextAlignment);
    if (textAlignment.isNotEmpty &&
        textAlignment != EpubTextAlignment.PUBLISHER_DEFAULT.name) {
      isCompletelyLoad = false;
      showLog(
          "FreeFlowEpubView :: splitWebPageView() :: if textAlignment :: $textAlignment");
      await epubTheme.changeTextAlignment(textAlignment.toLowerCase());
    } else if (textAlignment == EpubTextAlignment.PUBLISHER_DEFAULT.name) {
      if (!isCompletelyLoad) {
        _webController.reload();
        isCompletelyLoad = true;
      }
    }

    var colorTheme =
        await PreferenceHelper.getString(PreferenceConst.epubTheme);
    if (colorTheme.isNotEmpty) {
      showLog(
          "FreeFlowEpubView :: splitWebPageView() :: if colorTheme :: $textAlignment");
      await epubTheme.changeColorTheme(colorTheme);
    }

    //scrollWidthPerPage = (await _webController.evaluateJavascript(source: "document.documentElement.scrollWidth;"));
    scrollWidthPerPage = (await _webController.evaluateJavascript(
        source: "document.documentElement.clientWidth;"));
    widget.widthOfPage(scrollWidthPerPage);

    var screenWidth =
        (await _webController.evaluateJavascript(source: "screen.width;"));

    var pixelDepth =
        (await _webController.evaluateJavascript(source: "screen.pixelDepth;"));

    // String js = "";
    // js = "var d = document.getElementsByTagName('body')[0];" +
    //     "d.style['-webkit-column-gap'] = '" +
    //     "0" +
    //     "px';" +
    //     "d.style['-webkit-column-width'] = '"
    //     //+ "px';" + "d.style.width = '"
    //     +
    //     //"${(MediaQuery.of(context).size.width)}" +
    //     //"${screenWidth * pixelDepth}" +
    //     "$scrollWidthPerPage" +
    //     "px';"
    //     //+ "${(MediaQuery.of(context).size.width) * MediaQuery.of(context).devicePixelRatio}" + "px';"
    //     //+ "1270px';"
    //     //+ "auto;"
    //     +
    //     "d.style.height= '" +
    //     "${(MediaQuery.of(context).size.height) - 130}" +
    //     "px';"
    //     //+ "${(MediaQuery.of(context).size.height * MediaQuery.of(context).devicePixelRatio)- 30}" + "px';"
    //     //+ "1087px';"
    //     //+ "d.style['column-fill']='auto';"
    //     +
    //     "d.style['padding']='0px';" +
    //     "d.style['margin']='0px';" +
    //     "var h1Tag = document.getElementsByTagName('h1');" +
    //     "for(i=0; i<h1Tag.length; i++) {" +
    //     "h1Tag.style['padding']='0px';" +
    //     "h1Tag.style['margin']='0px';" +
    //     "}" +
    //     "var h2Tag = document.getElementsByTagName('h2');" +
    //     "for(i=0; i<h1Tag.length; i++) {" +
    //     "h2Tag.style['padding']='0px';" +
    //     "h2Tag.style['margin']='0px';" +
    //     "}";

    String js = "";
    js = "var d = document.getElementsByTagName('body')[0];" +
        "d.style['-webkit-column-gap'] = '" +
        "20" +
        "px';" +
        "d.style['-webkit-column-width'] = '"
        //+ "px';" + "d.style.width = '"
        +
        //"${(MediaQuery.of(context).size.width)}" +
        //"${screenWidth * pixelDepth}" +
        "$scrollWidthPerPage" +
        "px';"
        //+ "${(MediaQuery.of(context).size.width) * MediaQuery.of(context).devicePixelRatio}" + "px';"
        //+ "1270px';"
        //+ "auto;"
        +
        "d.style.height= '" +
        //"100%"
        "${(MediaQuery.of(context).size.height) - 185}" +
        "px';"
        //+ "${(MediaQuery.of(context).size.height * MediaQuery.of(context).devicePixelRatio)- 30}" + "px';"
        //+ "1087px';"
        //+ "d.style['column-fill']='auto';"
        +
        "d.style['margin']='100px';" +
        "d.style['padding']='100px';" +
        "var h1Tag = document.getElementsByTagName('h1');" +
        "for(i=0; i<h1Tag.length; i++) {" +
        "h1Tag.style['padding']='0px';" +
        "h1Tag.style['margin']='0px';" +
        "}" +
        "var h2Tag = document.getElementsByTagName('h2');" +
        "for(i=0; i<h1Tag.length; i++) {" +
        "h2Tag.style['padding']='0px';" +
        "h2Tag.style['margin']='0px';" +
        "}";

    await _webController.evaluateJavascript(
        source: "javascript:(function(){" + (js) + "})()");

    //_webController1.scrollTo(x: null, y: null)

    // scrollWidthPerPage = 372, deviceWidth = 411
    showLog(
        "FreeFlowEpubView :: splitWebPageView() :: scrollWidth => $scrollWidthPerPage :: screenWidth => $screenWidth :: pixelDepth => $pixelDepth :: widthPixel => ${screenWidth * pixelDepth}");

    /*showLog(
        "FreeFlowEpubView :: splitWebPageView() :: scrollWidth1 => ${((MediaQuery.of(context).size.width - (2 * webViewPadding)) + 20)}");
    var totalPages = ((await _webController1.evaluateJavascript(
                source: "document.documentElement.scrollWidth;")) /
            ((MediaQuery.of(context).size.width - (2 * webViewPadding)) + 20))
        .ceil();*/

    showLog(
        "FreeFlowEpubView :: splitWebPageView() :: scrollWidth1 => ${(MediaQuery.of(context).size.width)}");

    await Future.delayed(Duration(milliseconds: 500));

    scrollWidthForAllPages = (await _webController.evaluateJavascript(
        source: "document.documentElement.scrollWidth;"));
    var totalPages =
        (scrollWidthForAllPages / (scrollWidthPerPage + 20)).ceil();

    showLog("FreeFlowEpubView :: splitWebPageView() totalPages :: $totalPages");
    showLog(
        "FreeFlowEpubView :: splitWebPageView() scrollWidthForAllPages ${widget.forBackgroundProcess}:: ${widget.currentPage + 1} :: $scrollWidthForAllPages");

    //showLog("FreeFlowEpubView :: splitWebPageView() scrollWidthForAllPages :: currentPage = ${widget.currentPage + 1} :: totalPages = $totalPages");

    widget.onPageCountChanged(widget.currentPage + 1,
        (scrollWidthForAllPages / (scrollWidthPerPage + 20)).ceil());
    Timer(Duration(milliseconds: 500), () {
      isShowProgress.value = false;
    });

    /*String js1 =
        "function go(){var pageCount1= Math.ceil(document.documentElement.scrollWidth/" +
            "${MediaQuery.of(context).size.width + 20}" +
            ");" +
            "window.interface.setPageCount(pageCount1,document.documentElement.scrollWidth,window.screenWidth,window.innerWidth);}setTimeout(go," +
            "1000" +
            ");";

    await _webController1.loadUrl(
        url: "javascript:(function(){" + (js1) + "})()");*/
  }

  handleInterface() {
    _webController.addJavaScriptHandler(
        handlerName: 'touch',
        callback: (args) {
          // return data to JavaScript side!
          showLog(
              "EpubView :: webView2() :: onWebViewCreated() addJavaScriptHandler");
          //return {'bar': 'bar_value', 'baz': 'baz_value'};
        });
  }

  _showMenu1(EpubViewPageViewModel model) {
    double top;
    double left;
    double right;
    var selectionList = [true, false, false];
    var colorList = {
      'yellow': '0xffFFFF00',
      'Aquamarine': '0xff7FFFD4',
      'orange': '0xffFFA500',
      'pink': '0xffFFC0CB'
    };
    return StreamBuilder<bool>(
        stream: isShowMenuStream.stream,
        initialData: false,
        builder: (context, value) {
          if (value.data) {
            var alreadySelectedPosition = false;
            var highlightId;
            var existingSelectedTextPosition;
            /*top = double.parse(result['top'].toString()) / 2 - 50;
            left = double.parse(result['left'].toString()) / 2 - 50;
            right = double.parse(result['right'].toString()) / 2 - 50;*/

            var pixelRadio = MediaQuery.of(context).devicePixelRatio;
            /*top = double.parse(result['top'].toString()) / pixelRadio;
            left = double.parse(result['left'].toString()) / pixelRadio;
            right = double.parse(result['right'].toString()) / pixelRadio;*/

            for (int i = 0; i < highlightTextList.length; i++) {
              if (selectedTextRange[0] >= highlightTextList[i].startPos &&
                  selectedTextRange[1] <= highlightTextList[i].endPos) {
                alreadySelectedPosition = true;
                highlightId = highlightTextList[i].highlightId;
                existingSelectedTextPosition = [
                  highlightTextList[i].startPos,
                  highlightTextList[i].endPos
                ];
                break;
              }
            }

            top = double.parse(result['top'].toString());
            left = double.parse(result['left'].toString());
            right = double.parse(result['right'].toString());

            showLog(
                "_showMenu1 :: STEP 1 currentPageOfWebView => ${widget.currentPageOfWebView}");
            /*if(widget.currentPageOfWebView != 1) {
              showLog(
                  "_showMenu1 :: STEP 2 currentPageOfWebView => ${widget.currentPageOfWebView} :: $left");
              var widthPixel = (scrollWidthPerPage + 20) *
                  MediaQuery
                      .of(context)
                      .devicePixelRatio;
              var selectLeft = (widget.currentPageOfWebView - 1) *
                  widthPixel.toInt();
              left = left - selectLeft;
              showLog(
                  "_showMenu1 :: STEP 3 currentPageOfWebView => ${widget.currentPageOfWebView} :: $left");
            }*/
            showLog(
                "_showMenu1 :: STEP 4 currentPageOfWebView => ${widget.currentPageOfWebView} :: $left");

            //:: left => 280.703125 :: right => 309.7734375 :: top => 279.21875 :: Device Width => 411.42857142857144
            showLog(
                "_showMenu1 :: devicePixelRatio => $pixelRadio :: left => $left :: right => $right :: top => $top :: Device Width => ${CustomAppTheme.fullWidth(context)}");

            if (left == 0) {
              left = 20;
            } else if (left >= 70) {
              left = left - 50;
            }

            if (alreadySelectedPosition) {
              if (top <= 130) {
                top = top + 50;
              } else {
                top = top - 45;
              }
            } else {
              if (top <= 130) {
                top = top + 100;
              } else {
                top = top - 110;
              }
            }

            if ((scrollWidthPerPage - right) <= 40) {
              left = left - 95;
            }

            /*if (left >= 300) {
              left = left - 200;
            }*/
            /*var x;
            if (left > right) {
              // Menu button is closer to the right edge, so grow to the left, aligned to the right edge.
              x = 205 - right - 205;
            } else if (left < right) {
              // Menu button is closer to the left edge, so grow to the right, aligned to the left edge.
              x = left;
            }*/
            /*if(right >= 270){
              left = left - 80;
            }
            if(left <= 0){
              left = left + 40;
            }*/

            /*if (left >= 250) {
              left = left - 80;
            } else if (left <= 0) {
              left = left + 40;
            } else {
              left = left - 10;
            }*/
            return StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
              return Positioned(
                //left: left * 2,
                //top: top * 2,
                left: left,
                top: top,
//            right: double.parse(result['right'].toString()),
//            bottom: double.parse(result['bottom'].toString()),
                child: alreadySelectedPosition
                    ? Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              spreadRadius: 0.2,
                              blurRadius: 10,
                              offset: Offset(0, 5),
                              color: Colors.grey.withOpacity(0.5),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async {
                              listenTextSelectionChange = false;
                              await model.removeHighlight(highlightId);
                              await removeHighlight(
                                  existingSelectedTextPosition);
                              _webController.clearFocus();
                              isShowMenuStream.add(false);
                              highlightTextList.removeWhere((element) =>
                                  element.highlightId == highlightId);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text("Remove Highlight",
                                  style: TextStyle(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w500)),
                            ),
                          ),
                        ),
                      )
                    : Container(
                        height: 90,
                        width: 205,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          //color: ,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              spreadRadius: 0.2,
                              blurRadius: 10,
                              offset: Offset(0, 5),
                              color: Colors.grey.withOpacity(0.5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            SizedBox(height: 8),
                            Container(
                              //color: Colors.red,
                              height: 34,
                              child: ListView.builder(
                                shrinkWrap: true,
                                scrollDirection: Axis.horizontal,
                                physics: ClampingScrollPhysics(),
                                itemCount: HighlightColor.values.length,
                                itemBuilder: (context, index) {
                                  return selectedColor ==
                                          HighlightColor.values[index].name
                                      ? Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey
                                                  .withOpacity(0.08)),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Container(
                                              width: 18,
                                              height: 18,
                                              decoration: BoxDecoration(
                                                color: HighlightColor
                                                    .values[index].code,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        )
                                      : InkWell(
                                          onTap: () {
                                            setState(() {
                                              selectedColor = HighlightColor
                                                  .values[index].name;
                                            });
                                          },
                                          child: Container(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Container(
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  color: HighlightColor
                                                      .values[index].code,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 18.0, right: 18.0, top: 6),
                              child: Container(
                                //width: 100,
                                color: Colors.grey.withOpacity(0.2),
                                height: 0.7,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(0.0, 1.0, 0.0, 1.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: () async {
                                        listenTextSelectionChange = false;
                                        await FlutterClipboard.copy(
                                            await _webController
                                                .getSelectedText());
                                        _webController.clearFocus();
                                        isShowMenuStream.add(false);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text("Copy",
                                            style: TextStyle(
                                                fontSize: 16.0,
                                                fontWeight: FontWeight.w500)),
                                      ),
                                    ),
                                  ),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: () {
                                        listenTextSelectionChange = false;
                                        _addHighlight(model);
                                        isShowMenuStream.add(false);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text("Highlight",
                                            style: TextStyle(
                                                fontSize: 16.0,
                                                fontWeight: FontWeight.w500)),
                                      ),
                                    ),
                                  ),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: () {
                                        listenTextSelectionChange = false;
                                        _showAddOrEditNotesDialog(model);
                                        isShowMenuStream.add(false);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text("Note",
                                            style: TextStyle(
                                                fontSize: 16.0,
                                                fontWeight: FontWeight.w500)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
              );
            });
          } else {
            return SizedBox();
          }
        });
  }

  _loadResources(EpubViewPageViewModel model) async {
    //showLog("EpubView :: onLoadStop() ");
//    for (String filePath in widget.imageFileList) {
//      _webController1.injectJavascriptFileFromUrl(
//          urlFile: File('${widget.rootPath}/$filePath').path);
//    }

//                _webController1.loadUrl(
//                    url:
//                        "javascript:(function(){setselectionrange(document.body,1131,1500,'highlight','yellow');})()");

    await _webController.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/HighlightedString.js');
    await _webController.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/android.selection.js');
    await _webController.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/jquery-3.4.1.min.js');
    await _webController.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/swiped_events.js');

    /*_webController1.evaluateJavascript(source: """
    window.addEventListener("click", () => {
        window.flutter_inappwebview.callHandler('touch', 'Text from Javascript').then(function(result) {
          console.log(result);
        });
    });
  """);*/

    /* _webController1
        .evaluateJavascript(source: """<script type='text/javascript'>
    window.addEventListener("click", () => {
        window.flutter_inappwebview.callHandler('touch');
    });
  </script>""");
*/
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/ael.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/FixedlayoutSearch.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/fixlayael.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/HtmlPrefs.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/scorm_12.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/scorm_13.js');
//    await _webController1.injectJavascriptFileFromAsset(
//        assetFilePath: 'assets/java_script/searchselectedtext.js');

    /*await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/Bridge.js');
    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/jsface.min.js');
    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/rangefix.js');
    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/rangy-classapplier.js');
    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/rangy-core.js');
    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/rangy-highlighter.js');
    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/rangy-serializer.js');
    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/js/readium-cfi.umd.js');

    await _webController1.injectJavascriptFileFromAsset(
        assetFilePath: 'assets/java_script/css/Style.css');*/

    showLog("EpubView :: onLoadStop() ${widget.rootPath}/css/common.css");
//    _webController1.injectCSSFileFromUrl(
//                    urlFile: '${widget.rootPath}/css/common.css');
    //_webController1.loadFile(assetFilePath: '${widget.rootPath}/css/common.css');

    // 1131 :: 1276
  }

  _highlightText(EpubViewPageViewModel model) async {
    highlightTextList =
        await model.getHighlightAndNotesDetails(widget.currentPage);
    for (var highlightText in highlightTextList) {
      _webController.evaluateJavascript(
          source:
              "javascript:(function(){setselectionrange(document.body,${highlightText.startPos},${highlightText.endPos},'highlight','${highlightText.colorCode}');})()");
    }
  }

  _addHighlight(EpubViewPageViewModel model) async {
    listenTextSelectionChange = false;
    var result = await _webController.evaluateJavascript(
        source: "javascript:android.selection.getSelectedTextRange();");
    await model.addHighlight(
        currentPageNumber: widget.currentPage,
        statingPosition: result[0],
        endingPosition: result[1],
        selectedText: await _webController.getSelectedText(),
        bookId: widget.bookId,
        timeStamp: DateTime.now().toString(),
        highlightType: HighlightType.Highlight.name,
        noteTitle: '',
        colorCode: selectedColor,
        //colorCode: "yellow",
        pageNumber: widget.currentPage);
    /*_webController.loadUrl(
        url:
        "javascript:(function(){setselectionrange(document.body,${result[0]},${result[1]},'highlight','yellow');})()");*/
    var primaryKey = await model.getLastlyInsertedPrimaryKeyFromHighlight(
        result[0], result[1], widget.currentPage);
    highlightTextList.add(HighlightTable(
        highlightId: primaryKey,
        chapterId: widget.currentPage,
        startPos: result[0],
        endPos: result[1],
        selectedText: await _webController.getSelectedText(),
        bookId: widget.bookId,
        timestamp: DateTime.now().toString(),
        type: HighlightType.Highlight.name,
        noteText: '',
        colorCode: selectedColor,
        pageNo: widget.currentPage.toString()));
    _webController.evaluateJavascript(
        source:
            "javascript:(function(){setselectionrange(document.body,${result[0]},${result[1]},'highlight','$selectedColor');})()");
  }

  _addNotes(EpubViewPageViewModel model, String selectedText, String title,
      List<dynamic> result) async {
    /*var result = await _webController1.evaluateJavascript(
        source: "javascript:android.selection.getSelectedTextRange();");*/
    listenTextSelectionChange = false;
    await model.addHighlight(
        currentPageNumber: widget.currentPage,
        statingPosition: result[0],
        endingPosition: result[1],
        selectedText: selectedText,
        bookId: widget.bookId,
        timeStamp: DateTime.now().toString(),
        highlightType: HighlightType.Notes.name,
        noteTitle: title,
        colorCode: selectedColor,
        //colorCode: "Aquamarine",
        pageNumber: widget.currentPage);
    /*_webController.loadUrl(
        url:
        "javascript:(function(){setselectionrange(document.body,${result[0]},${result[1]},'highlight','Aquamarine');})()");*/
    var primaryKey = await model.getLastlyInsertedPrimaryKeyFromHighlight(
        result[0], result[1], widget.currentPage);
    highlightTextList.add(HighlightTable(
        highlightId: primaryKey,
        chapterId: widget.currentPage,
        startPos: result[0],
        endPos: result[1],
        selectedText: selectedText,
        bookId: widget.bookId,
        timestamp: DateTime.now().toString(),
        type: HighlightType.Notes.name,
        noteText: title,
        colorCode: selectedColor,
        pageNo: widget.currentPage.toString()));
    _webController.evaluateJavascript(
        source:
            "javascript:(function(){setselectionrange(document.body,${result[0]},${result[1]},'highlight','$selectedColor');})()");
  }

  _showAddOrEditNotesDialog(EpubViewPageViewModel model,
      {bool forEdit = false, HighlightTable highlightDetails}) async {
    ValueNotifier<bool> isError = ValueNotifier(false);
    var selectedRange = await _webController.evaluateJavascript(
        source: "javascript:android.selection.getSelectedTextRange();");
    if (forEdit)
      _notesTitleTextEditingController.text = highlightDetails.noteText;
    var selectedText = forEdit
        ? highlightDetails.selectedText
        : await _webController.getSelectedText();
    var selectedColor = forEdit ? highlightDetails.colorCode : '';
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      //backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
          return Padding(
            padding: EdgeInsets.only(
                top: 10.0,
                left: 16.0,
                right: 10.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 4.0),
            child: Container(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 2.0),
                          child: Text(
                            forEdit ? 'Edit Notes' : 'Add Notes',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w500),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(Icons.close),
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: forEdit ? 0 : 6),
                    forEdit
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 3.0),
                            child: Container(
                              //color: Colors.red,
                              height: 34,
                              child: ListView.builder(
                                shrinkWrap: true,
                                scrollDirection: Axis.horizontal,
                                physics: ClampingScrollPhysics(),
                                itemCount: HighlightColor.values.length,
                                itemBuilder: (context, index) {
                                  return selectedColor ==
                                          HighlightColor.values[index].name
                                      ? Container(
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color:
                                                  Colors.grey.withOpacity(0.1)),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Container(
                                              width: 18,
                                              height: 18,
                                              decoration: BoxDecoration(
                                                color: HighlightColor
                                                    .values[index].code,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                        )
                                      : InkWell(
                                          onTap: () {
                                            setState(() {
                                              selectedColor = HighlightColor
                                                  .values[index].name;
                                            });
                                          },
                                          child: Container(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Container(
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  color: HighlightColor
                                                      .values[index].code,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                },
                              ),
                            ),
                          )
                        : SizedBox(),
                    Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: Container(
                        height: 100,
                        width: CustomAppTheme.fullWidth(context),
                        decoration: BoxDecoration(
                            color: lightIconBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(width: 0.2, color: Colors.black)),
                        child: Padding(
                          padding:
                              const EdgeInsets.only(top: 8.0, bottom: 10.0),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  14.0, 4.0, 12.0, 4.0),
                              child: Text(
                                selectedText,
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.only(left: 3.0),
                      child: TextFormField(
                        controller: _notesTitleTextEditingController,
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w300),
                        maxLines: null,
                        decoration: InputDecoration.collapsed(
                          hintText: 'Enter Title',
                          hintStyle: TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w300),
                        ),
                        onChanged: (String value) {
                          //_validateDescriptionText(value, model);
                        },
                      ),
                    ),
                    SizedBox(height: 25),
                    ValueListenableBuilder<bool>(
                      valueListenable: isError,
                      builder: (context, value, child) {
                        return value
                            ? Padding(
                                padding: const EdgeInsets.only(left: 3.0),
                                child: Text(
                                  "Please enter notes title",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            : SizedBox();
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: CustomAppTheme.fullWidth(context),
                      height: 43,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 3.0),
                        child: CustomRaisedButton(
                          text: 'SAVE',
                          borderRadius: 7.6,
                          onPressed: () async {
                            if (_notesTitleTextEditingController
                                .text.isNotEmpty) {
                              if (forEdit) {
                                await model.updateNoteTitle(
                                    highlightDetails.highlightId,
                                    _notesTitleTextEditingController.text,
                                    selectedColor);
                                if (highlightDetails.colorCode !=
                                    selectedColor) {
                                  changeNotesColor(
                                      highlightDetails, selectedColor);
                                }
                                highlightTextList.forEach((element) {
                                  if (element.highlightId ==
                                      highlightDetails.highlightId) {
                                    element.noteText =
                                        _notesTitleTextEditingController.text;
                                  }
                                });
                                _webController.clearFocus();
                              } else {
                                await _addNotes(
                                    model,
                                    selectedText,
                                    _notesTitleTextEditingController.text,
                                    selectedRange);
                              }
                              Navigator.pop(context);
                            } else {
                              isError.value = true;
                            }
                          },
                        ),
                      ),
                    ),
                    forEdit
                        ? Column(
                            children: [
                              SizedBox(height: 10),
                              Container(
                                width: CustomAppTheme.fullWidth(context),
                                height: 42,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 3.0),
                                  child: FlatButton(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(7.6),
                                    ),
                                    color: Theme.of(context).hoverColor,
                                    child: Text(
                                      "DELETE",
                                      style: TextStyle(
                                          fontSize: 16.2, color: primaryColor),
                                    ),
                                    onPressed: () async {
                                      await model.removeNote(
                                          highlightDetails.highlightId);
                                      await removeHighlight([
                                        highlightDetails.startPos.toString(),
                                        highlightDetails.endPos.toString()
                                      ]);
                                      highlightTextList.removeWhere((element) =>
                                          element.highlightId ==
                                          highlightDetails.highlightId);
                                      _webController.clearMatches();
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
    //setState(() {});
    _notesTitleTextEditingController.text = '';
  }

  changeNotesColor(
      HighlightTable highlightDetails, String selectedColor) async {
    await _webController.evaluateJavascript(
        source:
            "javascript:(function(){setselectionrange(document.body, ${highlightDetails.startPos.toString()}, ${highlightDetails.endPos.toString()}, 'remove');})()");
    await _webController.evaluateJavascript(
        source:
            "javascript:(function(){setselectionrange(document.body,${highlightDetails.startPos},${highlightDetails.endPos},'highlight','$selectedColor');})()");
  }

  removeHighlight(var selectedTextRange) async {
    await _webController.evaluateJavascript(
        source:
            "javascript:(function(){setselectionrange(document.body, ${selectedTextRange[0].toString()}, ${selectedTextRange[1].toString()}, 'remove');})()");
    // await _webController.loadUrl(
    //     url:
    //     "javascript:(function(){setselectionrange(document.body,${result[0]},${result[1]},'highlight','$selectedColor');})()");
  }

  _showAddOrEditNotesDialog1(EpubViewPageViewModel model,
      {bool forEdit = false}) async {
    ValueNotifier<bool> isError = ValueNotifier(false);
    var result = await _webController.evaluateJavascript(
        source: "javascript:android.selection.getSelectedTextRange();");
    var selectedText = await _webController.getSelectedText();
    try {
      await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 10.0, left: 16.0, right: 10.0, bottom: 4.0),
              child: Container(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 2.0),
                          child: Text(
                            forEdit ? 'Edit Notes' : 'Add Notes',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 21, fontWeight: FontWeight.w500),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(Icons.close),
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: lightIconBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(width: 0.2, color: Colors.black)),
                        child: Padding(
                          padding:
                              const EdgeInsets.only(top: 8.0, bottom: 10.0),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  14.0, 4.0, 12.0, 4.0),
                              child: Text(
                                selectedText,
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.only(left: 3.0),
                      child: TextFormField(
                        controller: _textEditingController,
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w300),
                        maxLines: null,
                        decoration: InputDecoration.collapsed(
                          hintText: 'Enter Title',
                          hintStyle: TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w300),
                        ),
                        onChanged: (String value) {
                          //_validateDescriptionText(value, model);
                        },
                      ),
                    ),
                    SizedBox(height: 25),
                    ValueListenableBuilder<bool>(
                      valueListenable: isError,
                      builder: (context, value, child) {
                        return value
                            ? Padding(
                                padding: const EdgeInsets.only(left: 3.0),
                                child: Text(
                                  "Please enter notes title",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            : SizedBox();
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 43,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 3.0),
                        child: CustomRaisedButton(
                          text: 'SAVE',
                          borderRadius: 7.6,
                          onPressed: () async {
                            FocusScope.of(context).unfocus();
                            if (_textEditingController.text.isNotEmpty) {
                              await _addNotes(model, selectedText,
                                  _textEditingController.text, result);
                              Navigator.pop(context);
                            } else {
                              isError.value = true;
                            }
                          },
                        ),
                      ),
                    ),
                    forEdit
                        ? Column(
                            children: [
                              SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                height: 42,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 3.0),
                                  child: FlatButton(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(7.6),
                                    ),
                                    color: Theme.of(context).hoverColor,
                                    child: Text(
                                      "DELETE",
                                      style: TextStyle(
                                          fontSize: 16.2, color: primaryColor),
                                    ),
                                    onPressed: () async {
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        },
      );
      _textEditingController.text = '';
    } on Exception catch (e) {}
  }
}

class FreeFlowEpubViewArguments {
  EpubBookAnalyser bookAnalyser;
  int initialPage;
  String orientation;
  String totalPageCountForFreeFlow;

  FreeFlowEpubViewArguments({
    this.bookAnalyser,
    this.initialPage,
    this.orientation,
    this.totalPageCountForFreeFlow,
  });
}
