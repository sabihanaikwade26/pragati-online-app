import 'dart:async';
import 'dart:io';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_book/epub/view/bookmark_list_dialog_view.dart';
import 'package:ulektz/ui/my_book/epub/view_model/epub_view_page_view_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:provider/provider.dart';
import 'package:screen/screen.dart';

import 'load_encrypted_pdf_view.dart';

class LoadPdfView extends StatefulWidget {
  //final String path;

  final LoadPdfViewArguments arguments;

  LoadPdfView({Key key, this.arguments}) : super(key: key);

  _LoadPdfViewState createState() => _LoadPdfViewState();
}

class _LoadPdfViewState extends State<LoadPdfView> with WidgetsBindingObserver {
  // final Completer<PDFViewController> _controller =
  // Completer<PDFViewController>();
  //
  // PDFViewController pdfViewController;

  final PdfViewerController _pdfViewerController = PdfViewerController();


  //LoadPdfViewModel model;
  EpubViewPageViewModel model;

  int pages = 0;

  //int currentPage = 0;
  bool isReady = false;
  String errorMessage = '';
  bool isSetInitialPage = false;

  ValueNotifier<bool> isVisible = ValueNotifier(true);
  ValueNotifier<bool> isBookmark = ValueNotifier(false);
  ValueNotifier<int> currentPage = ValueNotifier(0);
  Completer<int> pageCountCompleter = Completer();
  ValueNotifier<bool> isBrightnessVisible = ValueNotifier(false);
  ValueNotifier<double> _screenBrightnessNotifier = ValueNotifier(1);

  @override
  void initState() {
    try {
      super.initState();
      disableCapture();
      PreferenceHelper.getDouble(PreferenceConst.epubScreenBrightness)
          .then((value) {
        if (value != 0.0) Screen.setBrightness(value);
      });
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        model.enableScreenshot(false);
      });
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

  @override
  void dispose() {
    super.dispose();
    model.enableScreenshot(true);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        showLog(
            "LoadPdfView :: WillPopScope() :: ${_pdfViewerController.pageNumber}");
        if (_pdfViewerController != null) {
          await model.addLastReadBookDetails(
            widget.arguments.bookName,
            _pdfViewerController.pageNumber,
            _pdfViewerController.pageCount,
            "",
          );
        }
        return true;
      },
      child: BaseWidget<EpubViewPageViewModel>(
        //model: LoadPdfViewModel(context: context),
        //onModelReady: (model) => model.getLastReadPage(widget.arguments.bookId),
          model: EpubViewPageViewModel(
              ulektzApis: Provider.of<UlektzApis>(context),
              bookId: widget.arguments.bookId),
          onModelReady: (model) async {
            await model.getLastReadPage();
            model.getBookmarkPageNumbers();
          },
          builder: (context, model, child) {
            this.model = model;
            if (model.state == ViewState.IDLE && !isSetInitialPage) {
              currentPage.value = model.startingPageNumber - 1;
              isSetInitialPage = true;
            }
            return Scaffold(
              /*appBar: AppBar(
              title: Text("Document"),
              actions: <Widget>[
                IconButton(
                  icon: Icon(Icons.share),
                  onPressed: () {},
                ),
              ],
            ),*/
              body: model.state == ViewState.BUSY
                  ? Center(child: CircularProgressIndicator())
                  : Stack(
                children: <Widget>[
                  SfPdfViewer.file(
                    File(widget.arguments.extractedPath),
                    controller: _pdfViewerController,
                    enableDoubleTapZooming: true,
                    canShowScrollHead: true,
                    canShowScrollStatus: true,
                    onDocumentLoaded: (PdfDocumentLoadedDetails details) {
                      setState(() {
                        pages = details.document.pages.count;
                        pageCountCompleter.complete(pages);
                        isReady = true;
                      });
                      model.insertTotalPageCountDetailsIntoDb(
                        widget.arguments.bookId,
                        pages.toString(),
                      );

                      // Jump to initial page
                      _pdfViewerController.jumpToPage(model.startingPageNumber);
                    },
                    onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
                      setState(() {
                        // errorMessage = details.error; // if needed
                      });
                    },
                    onPageChanged: (PdfPageChangedDetails details) async {
                      print('page changed: from ${details.oldPageNumber} to ${details.newPageNumber}');
                      currentPage.value = details.newPageNumber;

                      if (model != null) {
                        if (model.bookmarkPageNumberList.contains(details.newPageNumber)) {
                          isBookmark.value = true;
                        } else {
                          isBookmark.value = false;
                        }
                      }
                    },
                  ),

                  /// Tap gesture recognizer (Syncfusion doesn't have built-in support like PDFView, so you must wrap)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        showLog("LoadPdfView :: SfPdfViewer() :: onTap gesture");
                      },
                      child: const SizedBox(),
                    ),
                  ),

                  errorMessage.isEmpty
                      ? !isReady
                      ? Center(
                    child: CircularProgressIndicator(),
                  )
                      : Container()
                      : Center(
                    //child: Text(errorMessage),
                    child: Text(""),
                  ),
                  ValueListenableBuilder<Object>(
                    valueListenable: isVisible,
                    builder: (context, value, child) {
                      return AnimatedPositioned(
                        duration: Duration(milliseconds: 500),
                        top: value ? 0 : -200,
                        child: _topView(),
                      );
                    },
                  ),
                  ValueListenableBuilder<Object>(
                    valueListenable: isVisible,
                    builder: (context, value, child) {
                      return AnimatedPositioned(
                        duration: Duration(milliseconds: 500),
                        bottom: value ? 0 : -78,
                        child: _bottomView(),
                      );
                    },
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: isBrightnessVisible,
                    builder: (context, value, child) {
                      return AnimatedPositioned(
                        duration: Duration(milliseconds: 200),
                        top: value ? 90 : -200,
                        child: _brightnessView(),
                        //child: Container(width: 100, height: 50, color: Colors.red,),
                      );
                    },
                  ),
                ],
              ),
              /*floatingActionButton: FutureBuilder<PDFViewController>(
              future: _controller.future,
              builder: (context, AsyncSnapshot<PDFViewController> snapshot) {
                if (snapshot.hasData) {
                  return FloatingActionButton.extended(
                    label: Text("Go to ${pages ~/ 2}"),
                    onPressed: () async {
                      await snapshot.data.setPage(pages ~/ 2);
                    },
                  );
                }
                return Container();
              },
            ),*/
            );
          }),
    );
  }

  _brightnessView() {
    return Padding(
      padding: const EdgeInsets.only(top: 13.0),
      child: Container(
        width: MediaQuery.of(context).size.width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              /* decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18), color: primaryColor),*/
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 8.0),
                child: Container(
                  color: Colors.white,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(13.0),
                        child: Icon(
                          Icons.wb_sunny,
                          color: Colors.black.withOpacity(0.8),
                        ),
                      ),
                      SizedBox(width: 10),
                      Container(
                        height: 15,
                        //width: CustomAppTheme.fullWidth(context) * 0.8,
                        child: ValueListenableBuilder<double>(
                          valueListenable: _screenBrightnessNotifier,
                          builder: (context, value, child) {
                            return Slider(
                              value: value,
                              min: 0,
                              max: 1,
                              activeColor: Colors.blue,
                              inactiveColor: Colors.grey.withOpacity(0.45),
                              onChanged: (double newValue) {
                                _screenBrightnessNotifier.value = newValue;
                                Screen.setBrightness(newValue);
                              },
                              onChangeEnd: (double newValue) async {
                                showLog(
                                    "FreeFlowEpubMenuDrawer :: _fontSizeView() :: $newValue");
                                await PreferenceHelper.setDouble(
                                    PreferenceConst.epubScreenBrightness,
                                    newValue);
                              },
                            );
                          },
                        ),
                      ),
                      /*Padding(
                        padding: const EdgeInsets.all(13.0),
                        child: Icon(
                          Icons.add,
                          //color: _iconColor(colorTheme),
                        ),
                      ),*/
                      SizedBox(width: 20),
                      InkWell(
                        onTap: () {
                          isBrightnessVisible.value = false;
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              color: lightIconBackgroundColor,
                              borderRadius: BorderRadius.circular(10)),
                          child: Padding(
                            padding: const EdgeInsets.all(13.0),
                            child: Icon(
                              Icons.close,
                              //color: _iconColor(colorTheme),
                            ),
                          ),
                        ),
                      ),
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

  _topView() {
    return Container(
      color: Colors.white.withOpacity(0.8),
      width: MediaQuery.of(context).size.width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(height: 4),
          Opacity(
            //opacity: 0.7,
            opacity: 1,
            child: AppBar(
              backgroundColor: Colors.white,
              titleSpacing: 2,
              title: Text(
                widget.arguments.bookName,
                style: TextStyle(color: Colors.black, fontSize: 16),
              ),
              actions: _appBarActions(),
            ),
          ),
        ],
      ),
    );
  }

  _appBarActions() {
    return [
      Padding(
        padding: const EdgeInsets.only(
            top: 8.0, bottom: 8.0, left: 0.0, right: 10.0),
        child: Material(
          shape: CircleBorder(),
          //color: Color(0xffF1F2F6),
          color: Theme.of(context).hoverColor,
          child: InkWell(
            borderRadius: BorderRadius.circular(50),
            onTap: () => _showPopupMenu(),
            splashColor: Colors.grey.withOpacity(0.5),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(
                Icons.format_list_bulleted,
                size: 23,
              ),
            ),
          ),
        ),
      ),
    ];
  }

  void _showPopupMenu() async {
    var selectedItem = await showMenu(
      context: context,
      position:
      RelativeRect.fromLTRB(MediaQuery.of(context).size.width, 85, 0, 0),
      items: [
        PopupMenuItem<String>(
          height: 37,
          child: const Text('Bookmarks'),
          value: 'Bookmarks',
        ),
        PopupMenuItem<String>(
          height: 37,
          child: const Text('Brightness'),
          value: 'Brightness',
        ),
      ],
      elevation: 8.0,
    );
    if (selectedItem == 'Bookmarks') {
      var pageNumber = await Navigator.of(context).push(new MaterialPageRoute(
          builder: (BuildContext context) {
            return BookmarkListDialogView(
              bookId: widget.arguments.bookId,
              isComeFromPdfView: true,
            );
          },
          fullscreenDialog: true));
      if (pageNumber != null) {
        _pdfViewerController.jumpToPage(pageNumber);
      }
    } else if (selectedItem == 'Brightness') {
      isBrightnessVisible.value = true;
    }
  }

  _bottomView() {
    //showLog("EpubView :: _bottomView() :: ${pageController.page}");
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Opacity(
          opacity: 1,
          child: ValueListenableBuilder<bool>(
            valueListenable: isBookmark,
            builder: (context, value, child) {
              return IconButton(
                icon: Icon(value ? Icons.bookmark : Icons.bookmark_border,
                    color: Colors.green, size: 26),
                onPressed: () {
                  _bookmarkPage();
                },
              );
            },
          ),
        ),
        SizedBox(height: 3),
        Opacity(
          opacity: 0.88,
          child: Container(
            width: CustomAppTheme.fullWidth(context),
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 3),
                  blurRadius: 3,
                )
              ],
            ),
            child: FutureBuilder<int>(
                future: pageCountCompleter.future,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return SizedBox();
                  return Row(
                    children: [
                      Material(
                        color: Colors.transparent,
                        shape: CircleBorder(),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(50),
                          onTap: () => _moveLeft(),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                                18.0, 12.0, 12.0, 12.0),
                            child: Icon(Icons.arrow_back_ios),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 15,
                          child: ValueListenableBuilder<int>(
                            valueListenable: currentPage,
                            builder: (context, value, child) {
                              return SliderTheme(
                                data: SliderThemeData(
                                    thumbShape: RoundSliderThumbShape(
                                        enabledThumbRadius: 9.6),
                                    overlayShape: RoundSliderOverlayShape(
                                        overlayRadius: 24.0),
                                    thumbColor: buttonColor,
                                    inactiveTrackColor:
                                    buttonColor.withOpacity(0.4),
                                    activeTrackColor: buttonColor,
                                    trackShape: RoundedRectSliderTrackShape()),
                                child: Container(
                                  width: CustomAppTheme.fullWidth(context),
                                  child: Slider(
                                    value: value.toDouble() + 1.0,
                                    min: 1,
                                    max: snapshot.data.toDouble(),
                                    /*divisions: widget.arguments.bookAnalyser
                                            .bookReadingOrdersMap.entries.length - 1,*/
                                    //activeColor: Colors.blue,
                                    //inactiveColor: Colors.grey.withOpacity(0.4),
                                    //label: '${valueHolder.round()}',
                                    onChanged: (double newValue) {
                                      currentPage.value = newValue.toInt() - 1;
                                    },
                                    onChangeEnd: (double newValue) {
                                      showLog(
                                          "EpubView :: _bottomView() :: onChangeEnd() :: $newValue");
                                      currentPage.value = newValue.toInt() - 1;
                                      showLog(
                                          "EpubView :: _bottomView() :: onChangeEnd() :: ${currentPage.value}");
                                      /*pageController.animateToPage(
                                        newValue.toInt() - 1,
                                        duration: Duration(milliseconds: 500),
                                        curve: Curves.easeInOut);*/
                                      _pdfViewerController.jumpToPage(newValue.toInt());
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            //color: Colors.red,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 15.0),
                              child: ValueListenableBuilder<int>(
                                valueListenable: currentPage,
                                builder: (context, value, child) {
                                  return Text(
                                    '${value + 1}/${snapshot.data}',
                                    style: TextStyle(fontSize: 16),
                                  );
                                },
                              ),
                            ),
                          ),
                          SizedBox(width: 2),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(50),
                              onTap: () => _moveRight(),
                              child: Padding(
                                padding: const EdgeInsets.all(13.0),
                                child: Icon(Icons.arrow_forward_ios),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }),
          ),
        ),
      ],
    );
  }

  _moveLeft() async {
    /*pageController.animateToPage(pageController.page.toInt() - 1,
        duration: Duration(milliseconds: 500), curve: Curves.easeInOut);*/
    _pdfViewerController.jumpToPage(_pdfViewerController.pageNumber - 1);
  }

  _moveRight() async {
    /*pageController.animateToPage(pageController.page.toInt() + 1,
        duration: Duration(milliseconds: 500), curve: Curves.easeInOut);*/
    _pdfViewerController.jumpToPage(_pdfViewerController.pageNumber + 1);
  }

  _bookmarkPage() async {
    if (!isBookmark.value) {
      await model.addBookmark(
        _pdfViewerController.pageNumber,
        DateTime.now().toString(),
        "Page ${_pdfViewerController.pageNumber}",
      );
    } else {
      await model.deleteBookmark(_pdfViewerController.pageNumber);
    }
    isBookmark.value = !isBookmark.value;
  }
}

class LoadPdfViewArguments {
  String bookId;
  String bookName;
  String extractedPath;

  LoadPdfViewArguments({this.bookId, this.bookName, this.extractedPath});
}
