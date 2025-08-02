import 'dart:math';

//import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/my_book/model/common_collection_model.dart';
import 'package:ulektz/ui/my_book/view_model/sub_book_view_model.dart';
import 'package:ulektz/ui/my_cart/view/my_cart_view.dart';
import 'package:ulektz/widgets/fade_animation.dart';

import '../../base_widget.dart';
import 'my_sub_book_view.dart';

class MyPublisherBookView extends StatefulWidget {
  final PublisherBookArguments arguments;

  MyPublisherBookView({this.arguments});

  @override
  _MySubBookViewState createState() => _MySubBookViewState();
}

class _MySubBookViewState extends State<MyPublisherBookView> {
  List<ValueNotifier<int>> bookDownloadStatusNotifier = [];
  static final sinePeriod = 2 * pi;

  bool isAppBarExpanded = false;
  ScrollController _scrollController;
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
        await model.getPersonalCollectionModel(
            context, 'Personal', widget.arguments);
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
              Icons.arrow_back_ios_outlined,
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
                  color: Color(0xffFFF7F1),
                  // gradient: LinearGradient(
                  //   begin: Alignment.topLeft,
                  //   end: Alignment.bottomRight,
                  //   colors: [Color(0xffF6FAFB), Color(0xffE4E6E7)],
                  //   //colors: [Colors.red, Colors.green]
                  // ),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.only(top: 90.0, left: 20.0, right: 20.0),
                  child: Center(
                    child: Container(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Container(
                              child: Container(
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
                                        child:Image.network(model.commonBookInfo.imagePath)
                                        /*CachedNetworkImage(
                                          imageUrl:
                                              "${model.commonBookInfo.imagePath}",
                                          height: 200,
                                          placeholder: (context, url) {
                                            return Container(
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
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                size: 60,
                                              ),
                                            );
                                          },
                                          errorWidget: (context, url, error) {
                                            return Container(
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
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                size: 60,
                                              ),
                                            );
                                          },
                                          fit: BoxFit.fitHeight,
                                        )*/,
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
                                      //color: Colors.red,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(5.0),
                                          border: Border.all(
                                              width: 0.7,
                                              color:buttoncolor,)
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 7, horizontal: 35),
                                        child: Text(
                                            model.commonBookInfo.fileType
                                                .trim(),
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              height: 1.28,
                                              color:buttoncolor
                                            )),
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
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 14.0),
              child: ListView.builder(
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  physics: const ClampingScrollPhysics(),
                  itemCount: bookInfo.length,
                  itemBuilder: (context, index) {
                    return ValueListenableBuilder(
                      valueListenable: bookDownloadStatusNotifier[index],
                      builder: (context, downloadStatusValue, child) {
                        double _endValue = 0;
                        if (downloadStatusValue == 1) {
                          _endValue = sinePeriod;
                        }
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
                                elevation:
                                    value == 0 || value == _endValue ? 0 : 3,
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
                            ?Container(child: Image.network(bookInfo[index].imagePath,height: 100,))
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
                            : bookInfo[index].fileType == 'PDF'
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
                                  showLog(
                                      "MyPublisherBookView :: _bookListView() :: STEP 4");
                                  bookDownloadStatusNotifier[index].value = 1;
                                },
                              ),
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
                  child: Text(bookInfo[index].bookName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14.0)),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6.0, left: 12.0),
                  child: Image.asset(
                    bookInfo[index].fileType.contains('PDF')
                        ? 'assets/images/pdf_icon.png'
                        : 'assets/images/epub_icon.png',
                    height: 20.0,
                    fit: BoxFit.fitHeight,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 3.0, left: 12.0),
                  child: Opacity(
                    opacity: 0.6,
                    child: Text(bookInfo[index].fileType,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 13.0)),
                  ),
                ),
              ],
            )

          ],
        ));
  }
}

class PublisherBookArguments {
  String bookSubjectCode;
  String bookName;
  String rootBookID;

  PublisherBookArguments({
    this.bookSubjectCode,
    this.bookName,
    this.rootBookID,
  });
}
