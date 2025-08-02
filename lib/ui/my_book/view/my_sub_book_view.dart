import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:aes_crypt/aes_crypt.dart';
//import 'package:cached_network_image/cached_network_image.dart';

import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:http/http.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:flutter_archive/flutter_archive.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/storage_const.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/storage/storage_utils.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_book/epub/view/epub_view.dart';
import 'package:ulektz/ui/my_book/epub/view/free_flow_epub_view.dart';
import 'package:ulektz/ui/my_book/model/common_collection_model.dart';
import 'package:ulektz/ui/my_book/pdf/view/load_encrypted_pdf_view.dart';
import 'package:ulektz/ui/my_book/pdf/view/load_pdf_view.dart';
// import 'package:ulektz/ui/my_book/pdf/view/load_encrypted_pdf_view.dart';
// import 'package:ulektz/ui/my_book/pdf/view/load_pdf_view.dart';
import 'package:ulektz/ui/my_book/utils/epub_book_analyser.dart';
import 'package:ulektz/ui/my_book/utils/pdf_book_analyser.dart';
import 'package:ulektz/ui/my_book/view_model/sub_book_view_model.dart';
// import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/widgets/fade_animation.dart';
import 'package:path/path.dart' as path;

import '../../base_widget.dart';

class MySubBookView extends StatefulWidget {
  final SubBookArguments arguments;

  MySubBookView({this.arguments});

  @override
  _MySubBookViewState createState() => _MySubBookViewState();
}

class _MySubBookViewState extends State<MySubBookView> {
  List<ValueNotifier<int>> bookDownloadStatusNotifier = [];
  static final sinePeriod = 2 * pi;

  bool isAppBarExpanded = false;
  ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
  }

  _scrollListener() {
    try {
      _scrollController = new ScrollController();
      _scrollController.addListener(() async {
        _scrollController.hasClients &&
                _scrollController.position.pixels > (220 - kToolbarHeight)
            ? setState(
                () {
                  isAppBarExpanded = true;
                  showLog("UUU$isAppBarExpanded");
                },
              )
            : setState(
                () {
                  isAppBarExpanded = false;
                  showLog("UUU$isAppBarExpanded");
                },
              );
      });
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    _scrollListener();
    return BaseWidgetWithNetworkConnectivity<MySubBookViewModel>(
      model: MySubBookViewModel(
          ulektzApis: Provider.of(context, listen: false),
          apiHandler: Provider.of(context, listen: false)),
      onModelReady: (model) async {
        await model.getLibraryCollectionModel(
            context, 'Publisher', widget.arguments);
        return true;
      },
      isOffline: true,
      builder: (context, model, child) {
        if (bookDownloadStatusNotifier.isEmpty) {
          for (int i = 0; i < model.collectionInfo.length; i++) {
            bookDownloadStatusNotifier.add(ValueNotifier(0));
          }
        }
        return Scaffold(
          // appBar: AppBar(
          //   title: Text(widget.arguments.bookName,
          //       style: TextStyle(
          //           fontSize: 16,
          //           color: Theme.of(context).brightness == Brightness.light
          //               ? Colors.black
          //               : Colors.white)),
          // ),
          backgroundColor: Theme.of(context).backgroundColor,
          body: model.state == ViewState.BUSY
              ? Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    sliverAppBar(model),
                    SliverList(
                      delegate: SliverChildListDelegate([
                        Container(
                          child: _bookListView(model, model.collectionInfo),
                        ),
                      ]),
                    ),
                  ],
                ),
          //backgroundColor: Color(0xffF1F2F6),
        );
      },
    );
  }

  sliverAppBar(MySubBookViewModel model) {
    return SliverAppBar(
      stretch: true,
      leading: InkWell(
        borderRadius: BorderRadius.circular(50),
        child: IconButton(
          icon: Padding(
            padding: EdgeInsets.all(9.0),
            child: Icon(
              Icons.arrow_back,
              size: 24,
              color: Colors.black,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      titleSpacing: 2,
      title: isAppBarExpanded
          ? Text(
              widget.arguments.bookName,
              style: TextStyle(color: Colors.black, fontSize: 18),
            )
          : Text(""),
      centerTitle: false,
      expandedHeight: 230.0,
      floating: false,
      pinned: true,
      snap: false,
      flexibleSpace: FlexibleSpaceBar(
        //collapseMode: CollapseMode.pin,
        centerTitle: false,
        stretchModes: [
          StretchMode.zoomBackground,
          //StretchMode.blurBackground
        ],
        background: Container(
          height: 230,
          width: CustomAppTheme.fullWidth(context),
          color: Colors.black87,
          child: Stack(
            children: [
              Container(
                width: CustomAppTheme.fullWidth(context),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xffF6FAFB), Color(0xffE4E6E7)],
                    //colors: [Colors.red, Colors.green]
                  ),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.only(top: 84.0, left: 20.0, right: 20.0),
                  child: Center(
                    child: Container(
                      //color: Colors.grey,
                      child: Row(
                        //mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        //mainAxisSize: MainAxisSize.max,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Container(
                              child: Container(
                                /*decoration: BoxDecoration(
                                  color: Colors.yellow,
                                  borderRadius: BorderRadius.circular(10)
                                ),*/
                                /*child: Center(
                                  child: Container(
                                    decoration: BoxDecoration(boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey,
                                        offset: Offset(2, 1),
                                        blurRadius: 10.0,
                                        spreadRadius: 1,
                                      ),
                                    ]),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.network(
                                        model.commonBookInfo.imagePath,
                                        //width: 180,
                                        height: 200,
                                        fit: BoxFit.fitHeight,
                                      ),
                                    ),
                                  ),
                                ),*/
                                child: Center(
                                  child: FadeAnimation(
                                    delay: 0.01,
                                    child: Container(
                                      decoration: BoxDecoration(boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey,
                                          offset: Offset(2, 1),
                                          blurRadius: 10.0,
                                          spreadRadius: 1,
                                        ),
                                      ]),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Image.network(model.commonBookInfo.imagePath)
                                        /*CachedNetworkImage(
                                          imageUrl:
                                              "${model.commonBookInfo.imagePath}",
                                          height: 200,
                                          placeholder: (context, url) =>
                                              Container(
                                            height: 200,
                                            width: 140,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: Colors.grey
                                                    .withOpacity(0.4),
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.image,
                                              color:
                                                  Colors.grey.withOpacity(0.3),
                                              size: 60,
                                            ),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              Container(
                                            height: 200,
                                            width: 140,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: Colors.green
                                                    .withOpacity(0.4),
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.image,
                                              color:
                                                  Colors.grey.withOpacity(0.3),
                                              size: 60,
                                            ),
                                          ),
                                          fit: BoxFit.fitHeight,
                                        ),*/
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14.0),
                              child: Container(
                                //color: Colors.brown,
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          model.commonBookInfo.name.trim(),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              fontSize: 21,
                                              fontWeight: FontWeight.w500,
                                              height: 1.28),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          model.commonBookInfo.authorName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 18,
                                            height: 1.28,
                                            color: Colors.black.withOpacity(0.60),
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Container(
                                          decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(5.0),
                                              border: Border.all(
                                                  width: 0.7,
                                                  color: Colors.grey.withOpacity(0.8))),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 7, horizontal: 35),
                                            child: Text(
                                                model.commonBookInfo.fileType,
                                                style: TextStyle(
                                                  fontSize: 15.5,
                                                  height: 1.28,
                                                  color: Colors.black.withOpacity(0.5),
                                                )),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.grey,
    );
  }

  _bookListView(MySubBookViewModel model, List<CommonCollection> bookInfo) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Container(
        color: Theme.of(context).backgroundColor,
        child: AnimationLimiter(
          child: ListView.builder(
              shrinkWrap: true,
              scrollDirection: Axis.vertical,
              physics: const ClampingScrollPhysics(),
              itemCount: bookInfo.length,
              itemBuilder: (context, index) {
                return ValueListenableBuilder(
                  valueListenable: bookDownloadStatusNotifier[index],
                  builder: (context, downloadStatusValue, child) {
                    //return _bookItemView(index, bookInfo, model);
                    double _endValue = 0;
                    if (downloadStatusValue == 1) {
                      showLog(
                          "MyPublisherBookView :: _bookListView() :: STEP 1");
                      _endValue = sinePeriod;
                    }
                    showLog(
                        "MyPublisherBookView :: _bookListView() :: STEP 2 $downloadStatusValue");
                    return TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: _endValue),
                      duration: Duration(milliseconds: 600),
                      child: _bookItemView(index, bookInfo, model),
                      builder: (_, double value, Widget child) {
                        double offset = sin(value);
                        showLog(
                            "MyPublisherBookView :: _bookListView() :: STEP 3");
                        return Transform.translate(
                          offset: Offset(0, offset * 4),
                          child: Material(
                            color: Theme.of(context).backgroundColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            elevation: value == 0 || value == _endValue ? 0 : 3,
                            child: child,
                          ),
                        );
                      },
                    );
                  },
                );
              }),
        ),
      ),
    );
  }

  _bookItemView(
      int index, List<CommonCollection> bookInfo, MySubBookViewModel model) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: Duration(milliseconds: 400),
      child: FlipAnimation(
        child: FadeInAnimation(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Material(
                color: Colors.transparent,
                child: InkWell(
                  splashColor: Colors.grey.withOpacity(0.4),
                  onTap: () {},
                  child: Padding(
                    padding: const EdgeInsets.only(
                        left: 16.0, bottom: 12.0, top: 12.0, right: 10.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: <Widget>[
                        bookInfo[index].imagePath != null
                            ? Image.network(model.commonBookInfo.imagePath,height: 70,)
                        /*CachedNetworkImage(
                                imageUrl:
                                    "${validString(bookInfo[index].imagePath)}",
                                height: 70,
                                placeholder: (context, url) => Container(
                                  height: 70,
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
                                  height: 70,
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
                              )*/
                            : bookInfo[index].fileType.toUpperCase() == 'PDF'
                                ? Image.asset(
                                    'assets/images/pdf_icon.webp',
                                    height: 70.0,
                                    fit: BoxFit.fitHeight,
                                  )
                                : Image.asset(
                                    'assets/images/epub_icon.webp',
                                    height: 70.0,
                                    fit: BoxFit.fitHeight,
                                  ),
                        _bookDetailView(index, bookInfo),
                        Container(
                          width: 100,
                          height: 70,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.max,
                            children: <Widget>[
                              ProgressDownload(
                                model: model,
                                index: index,
                                onDownloadComplete: () {
                                  bookDownloadStatusNotifier[index].value = 1;
                                },
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _bookDetailView(int index, List<CommonCollection> bookInfo) {
    return Flexible(
        fit: FlexFit.tight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          mainAxisSize: MainAxisSize.max,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8.0, left: 12.0),
              child: Container(
                height: 36,
                child: Opacity(
                  opacity: 0.85,
                  child: Text(bookInfo[index].bookName==""?"Chapter ${index+1}":bookInfo[index].bookName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 14.0)),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(top: 6.0, left: 12.0),
              child: Image.asset(
                bookInfo[index].fileType.toUpperCase().contains('PDF')
                    ? 'assets/images/pdf_icon.png'
                    : 'assets/images/epub_icon.png',
                height: 20.0,
                fit: BoxFit.fitHeight,
              ),
            ),
          ],
        ));
  }
}

class ProgressDownload extends StatefulWidget {
  final MySubBookViewModel model;
  final int index;
  final Function onDownloadComplete;

  ProgressDownload({
    this.model,
    this.index = 0,
    this.onDownloadComplete,
  });

  @override
  __ProgressDownloadState createState() => __ProgressDownloadState();
}

class __ProgressDownloadState extends State<ProgressDownload> {
  double downloadProgressData = 0.00001;
  StorageUtils _storageUtils;
  DataConnectionStatus dataConnectionStatus;
  MiddleWare middleWare = MiddleWare();
  bool showProgress = false;
  Widget notYetDownloadWidget;
  Widget downloadingWidget;
  Widget bookReadingWidget;
  Widget childWidget;

  @override
  void initState() {
    super.initState();
    notYetDownloadWidget = Padding(
      padding: const EdgeInsets.only(top: 36.0),
      child: Container(
        height: 28.0,
        child: OutlineButton(
          borderSide: BorderSide(color: Colors.blue, width: 1.0),
          onPressed: () {
            if (dataConnectionStatus == DataConnectionStatus.connected) {
              startDownloading(
                  widget.model.collectionInfo[widget.index].bookFilePath,
                  widget.model.collectionInfo[widget.index].bookName,
                  widget.model.collectionInfo[widget.index].bookID);
              //widget.model.setDownloadStatus(widget.index, 'DOWNLOADING');
              setState(() {
                childWidget = downloadingWidget;
              });
            } else {
              showOfflineSnackBar(context);
            }
          },
          child: Padding(
            padding: EdgeInsets.only(
                top: middleWare.minimumPadding,
                bottom: middleWare.minimumPadding),
            child: Text(
              'Download',
              style: TextStyle(
                  color: Colors.blue,
                  fontSize: 10,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
    downloadingWidget = Padding(
      padding: const EdgeInsets.only(top: 10.0),
      child: LiquidLinearProgressIndicator(
        value: downloadProgressData,
        backgroundColor: Colors.white,
        valueColor: AlwaysStoppedAnimation(Colors.blue),
        borderRadius: 12.0,
        center: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
              child: Text(
            '${(downloadProgressData * 100).toInt()}%',
            style: TextStyle(fontWeight: FontWeight.w400, fontSize: 11.0),
          )),
        ),
      ),
      /* CircularPercentIndicator(
        radius: 50,
        lineWidth: 5.0,
        animation: true,
        circularStrokeCap: CircularStrokeCap.round,
        progressColor: Colors.blue,
        addAutomaticKeepAlive: true,
        animateFromLastPercent: true,
        percent: downloadProgressData,
        center: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
              child: Text(
            '${(downloadProgressData * 100).toInt()}%',
            style: TextStyle(fontWeight: FontWeight.w400, fontSize: 11.0),
          )),
        ),
      )*/
    );
    bookReadingWidget = Padding(
      padding: const EdgeInsets.only(top: 36.0),
      child: Container(
        height: 28.0,
        child: RaisedButton(
          color: primaryColor,
          elevation: 1.0,
          //borderSide: BorderSide(color: Colors.blue, width: 1.0),
          onPressed: () async {
            if (!showProgress) {
              _openBook();
            }
          },
          child: Padding(
            padding: EdgeInsets.only(
                top: middleWare.minimumPadding,
                bottom: middleWare.minimumPadding),
            child: Text(
              'Read',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
    if (widget.model.collectionInfo[widget.index].bookDownloadStatus ==
        'NOT_YET_DOWNLOAD') childWidget = notYetDownloadWidget;
    if (widget.model.collectionInfo[widget.index].bookDownloadStatus ==
        'DOWNLOADING') childWidget = downloadingWidget;
    if (widget.model.collectionInfo[widget.index].bookDownloadStatus ==
        'DOWNLOADED') childWidget = bookReadingWidget;
  }

  //@override
  Widget build1(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);
    return widget.model.collectionInfo[widget.index].bookDownloadStatus ==
            'NOT_YET_DOWNLOAD'
        ? Padding(
            padding: const EdgeInsets.only(top: 36.0),
            child: Container(
              height: 28.0,
              child: OutlineButton(
                borderSide: BorderSide(color: Colors.blue, width: 1.0),
                onPressed: () {
                  if (dataConnectionStatus == DataConnectionStatus.connected) {
                    startDownloading(
                        widget.model.collectionInfo[widget.index].bookFilePath,
                        widget.model.collectionInfo[widget.index].bookName,
                        widget.model.collectionInfo[widget.index].bookID);
                    widget.model.setDownloadStatus(widget.index, 'DOWNLOADING');
                  } else {
                    showOfflineSnackBar(context);
                  }
                },
                child: Padding(
                  padding: EdgeInsets.only(
                      top: middleWare.minimumPadding,
                      bottom: middleWare.minimumPadding),
                  child: Text(
                    'Download',
                    style: TextStyle(
                        color: Colors.blue,
                        fontSize: 10,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          )
        : widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'DOWNLOADING'
            ? Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: CircularPercentIndicator(
                  radius: 50,
                  lineWidth: 5.0,
                  animation: true,
                  circularStrokeCap: CircularStrokeCap.round,
                  progressColor: Colors.blue,
                  addAutomaticKeepAlive: true,
                  animateFromLastPercent: true,
                  percent: downloadProgressData,
                  center: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Center(
                        child: Text(
                      '${(downloadProgressData * 100).toInt()}%',
                      style: TextStyle(
                          fontWeight: FontWeight.w400, fontSize: 11.0),
                    )),
                  ),
                ),
              )
            : widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                    'DOWNLOADED'
                ? Padding(
                    padding: const EdgeInsets.only(top: 36.0),
                    child: Container(
                      height: 28.0,
                      child: RaisedButton(
                        color: primaryColor,
                        elevation: 1.0,
                        //borderSide: BorderSide(color: Colors.blue, width: 1.0),
                        onPressed: () async {
                          if (!showProgress) {
                            _openBook();
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.only(
                              top: middleWare.minimumPadding,
                              bottom: middleWare.minimumPadding),
                          child: Text(
                            'Read',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                  )
                : Container();
  }

  _getWidth() {
    return widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'NOT_YET_DOWNLOAD' ||
            widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'DOWNLOADED'
        ? 100.0
        : widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'DOWNLOADING'
            ? 100.0
            : 0;
  }

  _getHeight() {
    return widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'NOT_YET_DOWNLOAD' ||
            widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'DOWNLOADED'
        ? 28.0
        : widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'DOWNLOADING'
            ? 28.0
            : 0;
  }

  _getDecoration() {
    var shadow = BoxShadow(
        offset: Offset(0, 2),
        blurRadius: 2,
        spreadRadius: 1,
        color: Colors.grey.withOpacity(0.4));
    return widget.model.collectionInfo[widget.index].bookDownloadStatus ==
            'NOT_YET_DOWNLOAD'
        ? BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.blue, width: 1.0),
          )
        : widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                'DOWNLOADING'
            ? BoxDecoration(
                color: Colors.white,
              )
            : widget.model.collectionInfo[widget.index].bookDownloadStatus ==
                    'DOWNLOADED'
                ? BoxDecoration(
                    color: primaryColor,
                    boxShadow: [shadow],
                    //borderRadius: BorderRadius.circular(2.2),
                  )
                : BoxDecoration();
  }

  @override
  Widget build(BuildContext context) {
    dataConnectionStatus = Provider.of<DataConnectionStatus>(context);

    return Padding(
      padding: const EdgeInsets.only(top: 14.0),
      child: Center(
        child: AnimatedContainer(
          duration: Duration(milliseconds: 500),
          width: _getWidth(),
          height: _getHeight(),
          decoration: _getDecoration(),
          child: Padding(
            padding: const EdgeInsets.all(4.4),
            child: InkWell(
              onTap: () {
                if (widget.model.collectionInfo[widget.index]
                        .bookDownloadStatus ==
                    'NOT_YET_DOWNLOAD') {
                  if (dataConnectionStatus == DataConnectionStatus.connected) {
                    startDownloading(
                        widget.model.collectionInfo[widget.index].bookFilePath,
                        widget.model.collectionInfo[widget.index].bookName,
                        widget.model.collectionInfo[widget.index].bookID);
                    //widget.model.setDownloadStatus(widget.index, 'DOWNLOADING');
                  } else {
                    showOfflineSnackBar(context);
                  }
                } else if (widget.model.collectionInfo[widget.index]
                        .bookDownloadStatus ==
                    'DOWNLOADED') {
                  if (!showProgress) {
                    _openBook();
                  }
                }
              },
              child: widget.model.collectionInfo[widget.index]
                          .bookDownloadStatus ==
                      'NOT_YET_DOWNLOAD'
                  ? Center(
                      child: Text('Download',
                          style: TextStyle(
                              color: Colors.blue,
                              fontSize: 10,
                              fontWeight: FontWeight.w500)))
                  : widget.model.collectionInfo[widget.index]
                              .bookDownloadStatus ==
                          'DOWNLOADING'
                      ? LiquidLinearProgressIndicator(
                          value: downloadProgressData,
                          backgroundColor: Colors.white,
                          valueColor: AlwaysStoppedAnimation(Colors.grey),
                          borderColor: Colors.blue,
                          borderWidth: 1.0,
                          center: Center(
                              child: Text(
                            '${(downloadProgressData * 100).toInt()}%',
                            style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 11.0,
                                color:
                                    (downloadProgressData * 100).toInt() <= 40.0
                                        ? Colors.blue
                                        : Colors.white),
                          )),
                        )
                      : widget.model.collectionInfo[widget.index]
                                  .bookDownloadStatus ==
                              'DOWNLOADED'
                          ? Center(
                              child: showProgress
                                  ? Container(
                                      width: 13,
                                      height: 13,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.7,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'Read',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500),
                                    ),
                            )
                          : Container(),
            ),
          ),
        ),
      ),
    );
  }

  _openBook() async
  {
    showLog("ID${widget.model.collectionInfo[widget.index].encryptionType}");

    if (widget.model.collectionInfo[widget.index].bookFilePath.toLowerCase().endsWith("pdf"))
    {
      var path = await DataBaseHelper().getExtractedBookPath(widget.model.collectionInfo[widget.index].bookID);
      var bookDetail = widget.model.collectionInfo[widget.index];
      await Navigator.pushNamed(context, RoutePaths.LoadPdf,
          arguments: LoadPdfViewArguments(
              bookId: bookDetail.bookID,
              bookName: bookDetail.bookName,
              extractedPath: path));
    } else
      {
      if (widget.model.collectionInfo[widget.index].fileType.toLowerCase() == 'pdf')
      {
        var path = await DataBaseHelper().getExtractedBookPath(
            widget.model.collectionInfo[widget.index].bookID);

        var bookAnalyser = PdfBookAnalyser();
        bookAnalyser.readBookDetails(
            path,
            widget.model.collectionInfo[widget.index].bookName,
            widget.model.collectionInfo[widget.index].bookID,widget.model.collectionInfo[widget.index].encryptionType);
        var lastReadPage = await widget.model
            .getLastReadPage(widget.model.collectionInfo[widget.index].bookID);
        Navigator.pushNamed(context, RoutePaths.LoadEncryptedPdf,
            arguments: LoadEncryptedPdfViewArguments(
                bookAnalyser: bookAnalyser, initialPage: lastReadPage));
      } else {
        var path = await DataBaseHelper().getExtractedBookPath(
            widget.model.collectionInfo[widget.index].bookID);
        var bookAnalyser = EpubBookAnalyser();
        await bookAnalyser.readBookDetails(
            path,
            widget.model.collectionInfo[widget.index].bookName,
            widget.model.collectionInfo[widget.index].bookID,widget.model.collectionInfo[widget.index].encryptionType);
        var lastReadPage = await widget.model
            .getLastReadPage(widget.model.collectionInfo[widget.index].bookID);
        var totalPageCountForFreeFlow = await widget.model
            .getTotalPageCountForFreeFlow(
                widget.model.collectionInfo[widget.index].bookID);
        if (bookAnalyser.epubBookType != null)
        {
          if (bookAnalyser.epubBookType == EpubBookType.SANDWICH)
          {
            var videoTagList = [];
            setState(()
            {
              showProgress = true;
            });
            showLog("ID${widget.model.collectionInfo[widget.index].bookFilePath}");
            videoTagList = await widget.model.getVideoTagDetails(context, widget.model.collectionInfo[widget.index].contentID);
            setState(()
            {
              showProgress = false;
            });
            Navigator.pushNamed(context, RoutePaths.Epub,
                arguments: EpubViewArguments(
                  bookAnalyser: bookAnalyser,
                  initialPage: lastReadPage,
                  contentId:
                      widget.model.collectionInfo[widget.index].contentID,
                  videoTagList: videoTagList,
                ));
          }
          else if (bookAnalyser.epubBookType == EpubBookType.FREE_FLOW) {
            Navigator.pushNamed(context, RoutePaths.FreeFlowEpub,
                arguments: FreeFlowEpubViewArguments(
                    bookAnalyser: bookAnalyser,
                    initialPage: lastReadPage,
                    totalPageCountForFreeFlow: totalPageCountForFreeFlow));
          }
        }
      }
    }
  }

  startDownloading(String bookPath, String bookName, String bookID) async {
    widget.model.setDownloadStatus(widget.index, 'DOWNLOADING');
    showLog("Download Book :: startDownloading() :: $bookPath");
    final url = bookPath;
    String currentDownloadBook = '';
    final request = Request('GET', Uri.parse(url));
    final StreamedResponse streamedResponse = await Client().send(request);
    final contentLength = streamedResponse.contentLength;
    showLog("contentLength $contentLength");
   // List<int> bytes = [];
    List<List<int>> chunks = new List();
    var downloadingLength=0;
    final String fileName =
        bookPath.substring(bookPath.lastIndexOf('/') + 1, bookPath.length);
    _storageUtils = StorageUtils();
    final file =
        await _storageUtils.getFile(StorageConst.bookFolder + fileName);
    showLog("file $file");
    final extractFile = await _storageUtils.getAppStorage();
    showLog("file $extractFile");
    currentDownloadBook = file.path.toString();
    showLog("currentDownloadBook $currentDownloadBook");
    streamedResponse.stream.listen(
      (List<int> newBytes) {
        chunks.add(newBytes);
         downloadingLength += newBytes.length;
        setState(() {
          downloadProgressData = downloadingLength / contentLength;
        });
      },
      onDone: () async {
        try {
          final Uint8List bytes = Uint8List(streamedResponse.contentLength);
          int offset = 0;
          for (List<int> newBytes in chunks) {
            bytes.setRange(offset, offset + newBytes.length, newBytes);
            offset += newBytes.length;
          }

          var writeDate = file.openSync(mode: FileMode.write);
          writeDate.writeFromSync(bytes);
          await writeDate.close();
        } catch (e) {
          showLog(e);
        }
        //widget.model.setDownloadStatus(widget.index, 'DOWNLOADED');
        if (path.extension(bookPath)==".pdf") {
          showLog("=========?????????????????$currentDownloadBook}");
          await widget.model
              .updateDownloadBookInfo(bookName, bookID, currentDownloadBook);
        } else {
          Random rn;
          if (!currentDownloadBook.contains(".pdf") &&
              !currentDownloadBook.contains(".epub")) {
            rn = null;
          } else {
            File extractedFile = new File(randomFileNameGenerator(
                '${extractFile.path}/${StorageConst.extractFolder}'));
            showLog('extractedFile$extractedFile');
            if (extractedFile.exists() != null) {
              final zipFile = File(currentDownloadBook);
              final destinationFolder = Directory(extractedFile.path);
              try {
                await ZipFile.extractToDirectory(
                    zipFile: zipFile,
                    destinationDir: destinationFolder,
                    onExtracting: (zipEntry, pragma) {
                      return ExtractOperation.extract;
                    });
                //encryptFile(extractedFile.path);
              } catch (e) {
                showLog("errrrrr${e.toString()}");
              }
              await widget.model.updateDownloadBookInfo(
                  bookName, bookID, extractedFile.path.toString());
            }
          }
        }
        widget.model.setDownloadStatus(widget.index, 'DOWNLOADED');
        widget.onDownloadComplete();
        // setState(() {
        //   childWidget = bookReadingWidget;
        // });
      },
      onError: (e) {
        showLog("onError${e.toString()}");
      },
      cancelOnError: true,
    );
  }

  encryptFile(String path) {
    showLog("MySubBooks :: encryptFile() :: 1");
    var crypt = AesCrypt('vicky');
    crypt.setOverwriteMode(AesCryptOwMode.on);
    crypt.encryptFileSync(path + '/37242_12495_48765_book.pdf',
        path + '/37242_12495_48765_book1.pdf.aes');
    showLog("MySubBooks :: encryptFile() :: 2");
  }

  decryptFile(String path) {
    showLog("MySubBooks :: decryptFile() :: 1");
    var crypt = AesCrypt('vicky');
    crypt.setOverwriteMode(AesCryptOwMode.on);
    crypt.decryptFileSync(path + '/37242_12495_48765_book1.pdf.aes',
        path + '/37242_12495_48765_book2.pdf');
    showLog("MySubBooks :: decryptFile() :: 2");
  }
}

class SubBookArguments {
  String bookSubjectCode;
  String bookName;
  String rootBookID;

  SubBookArguments({this.bookSubjectCode, this.bookName, this.rootBookID});
}
