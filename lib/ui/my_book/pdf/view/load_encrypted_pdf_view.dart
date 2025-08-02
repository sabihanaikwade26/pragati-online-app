import 'dart:async';
import 'dart:io';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/utils/decryption_process.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_book/epub/view/bookmark_list_dialog_view.dart';
import 'package:ulektz/ui/my_book/epub/view_model/epub_view_page_view_model.dart';
import 'package:ulektz/ui/my_book/pdf/view/ulektz_pdf.dart';
import 'package:ulektz/ui/my_book/utils/decrypt_file.dart';
import 'package:ulektz/ui/my_book/utils/pdf_book_analyser.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

//import 'package:flutter_pdfview/flutter_pdfview.dart';
//import 'package:matrix_gesture_detector/matrix_gesture_detector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:screen/screen.dart';

class LoadEncryptedPdfView extends StatefulWidget {
  final LoadEncryptedPdfViewArguments arguments;

  LoadEncryptedPdfView({this.arguments});

  @override
  _LoadEncryptedPdfViewState createState() => _LoadEncryptedPdfViewState();
}

class _LoadEncryptedPdfViewState extends State<LoadEncryptedPdfView>
    with WidgetsBindingObserver {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  final PdfViewerController _pdfViewerController = PdfViewerController();
  PageController pageController;
  bool isCompletelyDecrypted = true;
  DecryptionProcess decryptionProcess;
  Directory cacheDir;
  Completer<String> cachePath = Completer();

  //final methodChannel = MethodChannel(CommonConst.nativeChannelName);
  ValueNotifier<bool> isVisible = ValueNotifier(true);
  ValueNotifier<bool> isBrightnessVisible = ValueNotifier(false);
  ValueNotifier<bool> isBookmark = ValueNotifier(false);
  ValueNotifier<int> currentPage = ValueNotifier(0);
  ValueNotifier<double> _screenBrightnessNotifier = ValueNotifier(1);
  ValueNotifier<bool> _showCircularProgressIndicator = ValueNotifier(false);

  List<GlobalKey<_PdfViewState>> pdfPageViewStateList = [];
  EpubViewPageViewModel epubViewPageViewModel;

  Future disableCapture() async {
    try {
      //disable screenshots and record screen in current screen
      await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    try {
      super.initState();
      disableCapture();
      WidgetsBinding.instance.addObserver(this);
      showLog(
          "EpubView :: initState() :: initialPage :: ${widget.arguments.initialPage}");
      decryptionProcess = DecryptionProcess();
      pageController =
          PageController(initialPage: widget.arguments.initialPage - 1);
      currentPage.value = widget.arguments.initialPage - 1;
      PreferenceHelper.getDouble(PreferenceConst.epubScreenBrightness)
          .then((value) {
        if (value != 0.0) Screen.setBrightness(value);
      });
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        //decryptFiles();
        epubViewPageViewModel.enableScreenshot(false);
        PreferenceHelper.getDouble(PreferenceConst.epubScreenBrightness)
            .then((value) {
          if (value == 0.0) {
            Screen.brightness.then((value) {
              showLog(
                  "FreeFlowEpubMenuDrawer :: initState() :: brightness :: $value");
              _screenBrightnessNotifier.value = value;
              PreferenceHelper.setDouble(
                  PreferenceConst.epubScreenBrightness, value);
            });
          } else
            _screenBrightnessNotifier.value = value;
        });
        getTemporaryDirectory().then((value) {
          cachePath.complete(value.path);
        });
        pageController.addListener(() {
          try {
            if (epubViewPageViewModel != null) {
              if (epubViewPageViewModel.bookmarkPageNumberList
                  .contains(pageController.page.toInt()))
                isBookmark.value = true;
              else
                isBookmark.value = false;
            }
            currentPage.value = pageController.page.toInt();
            showLog(
                "EpubView :: initState() :: ${pageController.page} :: ${currentPage.value}");
          } catch (e) {
            print(e);
          }
        });
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  void dispose() {
    try {
      super.dispose();
      WidgetsBinding.instance.removeObserver(this);
      epubViewPageViewModel.enableScreenshot(true);
    } catch (e) {
      print(e);
    }
  }

  @override
  void didChangeMetrics() {
    try {
      super.didChangeMetrics();
      showLog("EpubView :: didChangeMetrics()");
      Timer(Duration(milliseconds: 500), () {
        showLog("EpubView :: didChangeMetrics() STEP 1");
        //pageController.jumpToPage(pageController.page.toInt() + 1);
        showLog("EpubView :: didChangeMetrics() STEP 2");
        //pageController.jumpToPage(pageController.page.toInt() - 1);
        showLog("EpubView :: didChangeMetrics() STEP 3");
        //setState(() {});
        _showCircularProgressIndicator.value = true;
        _moveRight().then((value) {
          Timer(Duration(seconds: 1), () {
            _moveLeft().then((value) {
              Timer(Duration(milliseconds: 200), () {
                _showCircularProgressIndicator.value = false;
              });
            });
          });
        });
      });
    } catch (e) {
      print(e);
    }
  }

  decryptFiles() async {
    try {
      cacheDir = await getTemporaryDirectory();

      isCompletelyDecrypted = true;
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      for (int i = 0; i < widget.arguments.bookAnalyser.totalPage; i++) {
        pdfPageViewStateList.add(GlobalKey<_PdfViewState>());
      }
    } catch (e) {
      print(e);
    }

    return BaseWidget<EpubViewPageViewModel>(
      //model: LoadPdfViewModel(context: context, ulektzApis: Provider.of(context)),
      model: EpubViewPageViewModel(
          ulektzApis: Provider.of<UlektzApis>(context),
          bookId: widget.arguments.bookAnalyser.bookId.toString()),
      onModelReady: (model) => model.getBookmarkPageNumbers(),
      builder: (context, model, child) {
        epubViewPageViewModel = model;
        if (epubViewPageViewModel.bookmarkPageNumberList
            .contains(widget.arguments.initialPage - 1))
          isBookmark.value = true;
        return WillPopScope(
          onWillPop: () async {
            try {
              await model.addLastReadBookDetails(
                  widget.arguments.bookAnalyser.title,
                  pageController.page.toInt() + 1,
                  widget.arguments.bookAnalyser.totalPage,
                  "");
            } catch (e) {
              print(e);
            }
            return true;
          },
          child: Scaffold(
            body: Container(
              color: Colors.white,
              child: Stack(
                children: [
                  _pdfPageView(),
                  ValueListenableBuilder<bool>(
                    valueListenable: _showCircularProgressIndicator,
                    builder: (context, value, child) {
                      return value
                          ? Container(
                        color: Colors.white,
                        width: CustomAppTheme.fullWidth(context),
                        height: CustomAppTheme.fullHeight(context),
                        child: Center(child: CircularProgressIndicator()),
                      )
                          : SizedBox();
                    },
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
            ),
          ),
        );
      },
    );
  }

  _pdfPageView() {
    return FutureBuilder<String>(
      future: cachePath.future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return PageView(
            controller: pageController,
            physics: NeverScrollableScrollPhysics(),
            children: List.generate(
              widget.arguments.bookAnalyser.totalPage,
                  (index) {
                return PdfView(
                  key: pdfPageViewStateList[index],
                  bookAnalyser: widget.arguments.bookAnalyser,
                  cachePath: snapshot.data,
                  index: index,
                  onViewCreated: () {
                    /*if (epubViewPageViewModel != null) {
                      if (epubViewPageViewModel.bookmarkPageNumberList
                          .contains(pageController.page.toInt()))
                        isBookmark.value = true;
                      else
                        isBookmark.value = false;
                    }*/
                  },
                  onSwipeLeft: () => _moveLeft(),
                  onSwipeRight: () => _moveRight(),
                  onTapPage: () => isVisible.value = !isVisible.value,
                );
              },
            ),
          );
        }
        return Container();
      },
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
                                try {
                                  showLog(
                                      "FreeFlowEpubMenuDrawer :: _fontSizeView() :: $newValue");
                                  await PreferenceHelper.setDouble(
                                      PreferenceConst.epubScreenBrightness,
                                      newValue);
                                } catch (e) {
                                  print(e);
                                }
                              },
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 20),
                      InkWell(
                        onTap: () {
                          try {
                            isBrightnessVisible.value = false;
                          } catch (e) {
                            print(e);
                          }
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
                widget.arguments.bookAnalyser.title,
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
    try {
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
                bookId: widget.arguments.bookAnalyser.bookId,
                isComeFromPdfView: true,
                bookName: widget.arguments.bookAnalyser.title,
                onDeleteBookmark: (int chapterId) async {
                  try {
                    await epubViewPageViewModel.getBookmarkPageNumbers();
                    showLog(
                        "EpubView :: _showPopupMenu() :: onDeleteBookmark ${pageController.page.toInt()} :: $chapterId ");
                    if (pageController.page.toInt() == chapterId) {
                      Timer(Duration(seconds: 1), () {
                        isBookmark.value = false;
                      });
                    }
                  } catch (e) {
                    print(e);
                  }
                },
              );
            },
            fullscreenDialog: true));
        if (pageNumber != null) {
          pageController.animateToPage(pageNumber,
              duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
        }
      } else if (selectedItem == 'Brightness') {
        isBrightnessVisible.value = true;
      }
    } catch (e) {
      print(e);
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
                    color: Color(0xffEE3F3F), size: 28),
                onPressed: () => _bookmarkPage(),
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
                              overlayShape:
                              RoundSliderOverlayShape(overlayRadius: 24.0),
                              thumbColor: buttonColor,
                              inactiveTrackColor: buttonColor.withOpacity(0.4),
                              activeTrackColor: buttonColor,
                              trackShape: BookReadSliderTrackShape()),
                          child: Container(
                            width: CustomAppTheme.fullWidth(context),
                            child: Slider(
                              value: value.toDouble() + 1.0,
                              min: 1,
                              max: widget.arguments.bookAnalyser.totalPage
                                  .toDouble(),
                              onChanged: (double newValue) {
                                currentPage.value = newValue.toInt() - 1;
                              },
                              onChangeEnd: (double newValue) {
                                try {
                                  showLog(
                                      "EpubView :: _bottomView() :: onChangeEnd() :: $newValue");
                                  currentPage.value = newValue.toInt() - 1;
                                  showLog(
                                      "EpubView :: _bottomView() :: onChangeEnd() :: ${currentPage.value}");
                                  pageController.animateToPage(
                                      newValue.toInt() - 1,
                                      duration: Duration(milliseconds: 500),
                                      curve: Curves.easeInOut);
                                } catch (e) {
                                  print(e);
                                }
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
                              '${value + 1}/${widget.arguments.bookAnalyser.totalPage}',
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
            ),
          ),
        ),
      ],
    );
  }

  _bookmarkPage() async {
    try {
      if (!isBookmark.value) {
        await epubViewPageViewModel.addBookmark(
            pageController.page.toInt(),
            DateTime.now().toString(),
            "Location ${pageController.page.toInt() + 1}");
      } else {
        await epubViewPageViewModel.deleteBookmark(pageController.page.toInt());
      }
      isBookmark.value = !isBookmark.value;
    } catch (e) {
      print(e);
    }
  }

  Future _moveLeft() async {
    try {
      await pageController.animateToPage(pageController.page.toInt() - 1,
          duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
    } catch (e) {
      print(e);
    }
  }

  Future _moveRight() async {
    try {
      await pageController.animateToPage(pageController.page.toInt() + 1,
          duration: Duration(milliseconds: 500), curve: Curves.easeInOut);
    } catch (e) {
      print(e);
    }
  }
}

class PdfView extends StatefulWidget {
  //final String path;
  //final String password;
  final Key key;
  final PdfBookAnalyser bookAnalyser;
  final String cachePath;
  final String fileKey;
  final int index;
  final Function onViewCreated;
  final Function onSwipeLeft;
  final Function onSwipeRight;
  final Function onTapPage;

  PdfView({
    this.key,
    this.bookAnalyser,
    this.cachePath,
    this.fileKey,
    this.index,
    this.onViewCreated,
    this.onSwipeLeft,
    this.onSwipeRight,
    this.onTapPage,
  }) : super(key: key);

  @override
  _PdfViewState createState() => _PdfViewState();
}

class _PdfViewState extends State<PdfView> {
  //with WidgetsBindingObserver
  int pages = 0;
  int currentPage = 0;
  bool isReady = false;
  String errorMessage = '';

  var decryptFile = DecryptFile();

  //PDFViewController pdfController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<String>(
        future: decryptFile.pdf(
            widget.bookAnalyser.drmBook,
            widget.bookAnalyser.aelId,
            '${widget.bookAnalyser.rootPath}/${widget.index + 1}.pdf',
            '${widget.cachePath}/file.pdf',
            widget.bookAnalyser.encryptionType),
        builder: (context, snapshot) {
          try {
            showLog("_PdfViewState :: FutureBuilder() :: builder()");
            if (snapshot.hasData) {
              if (snapshot.data.isNotEmpty) {
                return Stack(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 88.0, bottom: 50.0),
                      child: SfPdfViewer.file(
                        File(snapshot.data), // Make sure snapshot.data is a valid file path
                        // key: _pdfViewerKey, // Optional: use if you need to control the viewer
                        // controller: _pdfViewerController, // Optional: use for navigation, zoom, etc.
                        canShowScrollHead: true,
                        canShowScrollStatus: true,
                        enableDoubleTapZooming: true,
                        //password: '${widget.bookAnalyser.aelPass}ChoCLate', // If password protected
                        onDocumentLoaded: (PdfDocumentLoadedDetails details) {
                          try {
                            setState(() {
                              isReady = true;
                            });
                            widget.onViewCreated();
                          } catch (e) {
                            print(e);
                          }
                        },
                        onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
                          try {
                            setState(() {
                              errorMessage = details.error;
                            });
                          } catch (e) {
                            print(e);
                          }
                        },
                        onPageChanged: (PdfPageChangedDetails details) {
                          try {
                            // Example: log page changes
                            showLog('Page changed: ${details.newPageNumber}');
                          } catch (e) {
                            print(e);
                          }
                        },
                      ),
                    ),
                    errorMessage.isEmpty
                        ? !isReady
                        ? Container(
                      color: Colors.white,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    )
                        : Container()
                        : Center(
                      //child: Text(errorMessage),
                      child: Text(""),
                    ),
                  ],
                );
              }
              return Container(color: Colors.white);
            }
            return Container(color: Colors.white);
          } catch (e) {
            print(e);
          }
          return null;
        },
      ),
    );
  }
}

class LoadEncryptedPdfViewArguments {
  //String path;
  //ContentFileValues contentFileValues;
  PdfBookAnalyser bookAnalyser;
  int initialPage;

  LoadEncryptedPdfViewArguments({this.bookAnalyser, this.initialPage});
}

class BookReadSliderTrackShape extends RoundedRectSliderTrackShape {
  Rect getPreferredRect({
    @required RenderBox parentBox,
    Offset offset = Offset.zero,
    @required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    //final double trackHeight = sliderTheme.trackHeight;
    final double trackHeight = sliderTheme.trackHeight;
    final double trackLeft = offset.dx;
    final double trackTop = offset.dy + (parentBox.size.height) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, 2);
    //return Rect.fromLTRB(trackLeft, trackTop, trackTop, trackHeight);
  }
}
