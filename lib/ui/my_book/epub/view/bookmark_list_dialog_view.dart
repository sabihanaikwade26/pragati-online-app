import 'dart:async';

import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_book/epub/view_model/epub_view_page_view_model.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BookmarkListDialogView extends StatefulWidget {
  //final EpubBookAnalyser bookAnalyser;
  final String bookId;
  final bool isComeFromPdfView;
  final String bookName;
  final Function(int chapterId) onDeleteBookmark;

  BookmarkListDialogView({
    this.bookId,
    this.isComeFromPdfView = false,
    this.bookName,
    this.onDeleteBookmark,
  });

  @override
  _BookmarkListDialogViewState createState() => _BookmarkListDialogViewState();
}

class _BookmarkListDialogViewState extends State<BookmarkListDialogView> {
  double listViewHeight = 0;

  GlobalKey<__BookmarkListState> bookmarkListState = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Bookmarks',
          style: TextStyle(color: Colors.black),
        ),
      ),
      backgroundColor: Colors.white,
      body: BaseWidget<EpubViewPageViewModel>(
        model: EpubViewPageViewModel(
            ulektzApis: Provider.of(context), bookId: widget.bookId),
        onModelReady: (model) => model.getBookmarkPageNumbers(),
        builder: (context, model, child) {
          return Container(
              color: Colors.white,
              height: CustomAppTheme.fullHeight(context),
              child: model.bookmarkList.isNotEmpty
                  ? SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 8),
                          //_bookmarkListView(model, context),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                                18.0, 12.0, 14.0, 18.0),
                            child: Text(
                              widget.bookName,
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w500),
                            ),
                          ),
                          Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 28.0),
                                child: Container(
                                  width: 2,
                                  color: Colors.grey.withOpacity(0.2),
                                  height: listViewHeight + 14,
                                ),
                              ),
                              _BookmarkList(
                                key: bookmarkListState,
                                model: model,
                                isComeFromPdfView: widget.isComeFromPdfView,
                                onDelete: (int id) {
                                  _showDialogForDeleteBookmark(model, id);
                                },
                                setHeight: (double height) {
                                  setState(() {
                                    listViewHeight = height;
                                  });
                                },
                              ),
                            ],
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.only(left: 55.0, top: 0.0),
                            child: Container(
                              height: 1,
                              color: Colors.grey.withOpacity(0.3),
                            ),
                          ),
                        ],
                      ),
                    )
                  : _emptyBookmarksView());
        },
      ),
    );
  }

  _showDialogForDeleteBookmark(EpubViewPageViewModel model, int id) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirmation"),
          content: Text(
            "Are you sure want to delete this Bookmark?",
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            FlatButton(
              child: Text(
                "DELETE",
                style: TextStyle(color: Color(0xff009788), fontSize: 16),
              ),
              onPressed: () async {
                await model.deleteBookmark(id);
                await model.getBookmarkPageNumbers();
                Navigator.pop(context);
                widget.onDeleteBookmark(id);
              },
            ),
            FlatButton(
              child: Text(
                "CANCEL",
                style: TextStyle(color: Color(0xff009788), fontSize: 16),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
    Timer(Duration(milliseconds: 100), () {
      setState(() {
        listViewHeight = bookmarkListState.currentState.context.size.height;
      });
    });
  }

  _emptyBookmarksView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 56.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              'assets/images/no_bookmarks.png',
              width: 163,
              height: 163,
            ),
            SizedBox(height: 10),
            Opacity(
              opacity: 0.5,
              child: Text(
                "You haven't added any bookmarks",
                style: TextStyle(
                  fontSize: 19.3,
                  fontWeight: FontWeight.w300,
                  //color: Colors.black.withOpacity(0.45),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _bookmarkListView1(EpubViewPageViewModel model) {
    return ListView.separated(
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      itemCount: model.bookmarkList.length,
      separatorBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.all(widget.isComeFromPdfView ? 0.0 : 6.0),
          child: Container(
            height: 1,
            color: Colors.grey.withOpacity(0.3),
          ),
        );
      },
      itemBuilder: (context, index) {
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: lightIconBackgroundColor,
            child: Icon(
              Icons.book,
              color: Colors.black.withOpacity(0.7),
              size: 21,
            ),
          ),
          title: Text(
            model.bookmarkList[index].chapterTitle,
            //style: TextStyle(fontSize: 15),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3.0),
            child: Text(
              //'Yesterday 10:00 pm',
              getDateFromTimeStampForPost(model.bookmarkList[index].dateTime),
              style: TextStyle(fontWeight: FontWeight.w300, fontSize: 11.0),
            ),
          ),
          onTap: () {
            Navigator.pop(context, model.bookmarkList[index].pageNumber);
          },
        );
      },
    );
  }
}

class _BookmarkList extends StatefulWidget {
  final EpubViewPageViewModel model;
  final Function(double height) setHeight;
  final Function(int id) onDelete;
  final bool isComeFromPdfView;

  _BookmarkList({
    Key key,
    this.model,
    this.setHeight,
    this.isComeFromPdfView,
    this.onDelete,
  }) : super(key: key);

  @override
  __BookmarkListState createState() => __BookmarkListState();
}

class __BookmarkListState extends State<_BookmarkList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      widget.setHeight(context.size.height);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: ListView.separated(
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        itemCount: widget.model.bookmarkList.length,
        separatorBuilder: (context, index) {
          return Padding(
            //padding: EdgeInsets.all(widget.isComeFromPdfView ? 0.0 : 10.0),
            padding: EdgeInsets.fromLTRB(
                45.0,
                widget.isComeFromPdfView ? 12.0 : 12.0,
                0.0,
                widget.isComeFromPdfView ? 12.0 : 12.0),
            child: Container(
              height: 1.5,
              color: Colors.grey.withOpacity(0.2),
            ),
          );
        },
        itemBuilder: (context, index) {
          return InkWell(
            splashColor: Colors.transparent,
            onTap: () {
              Navigator.pop(
                  context, widget.model.bookmarkList[index].pageNumber);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: CustomAppTheme.fullWidth(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              color: Colors.white,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    12.0, 5.0, 14.0, 5.0),
                                child: Icon(Icons.bookmark,
                                    color: Color(0xffee3f3f), size: 19),
                              ),
                            ),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Opacity(
                                    opacity: 0.85,
                                    child: Text(
                                      widget.model.bookmarkList[index]
                                          .chapterTitle,
                                      style: TextStyle(
                                          fontSize: widget.isComeFromPdfView
                                              ? 17.6
                                              : 16.2,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => widget.onDelete(
                            widget.model.bookmarkList[index].chapterId),
                        child: Padding(
                          padding:
                              const EdgeInsets.fromLTRB(12.0, 4.0, 14.0, 0.0),
                          child: Icon(Icons.delete,
                              color: Colors.black54, size: 23),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      top: widget.isComeFromPdfView ? 5.0 : 4.0, right: 8.0),
                  child: Opacity(
                    opacity: 0.7,
                    child: Text(
                      //'Yesterday 10:00 pm',
                      getDateFromTimeStampForEpub(
                          widget.model.bookmarkList[index].dateTime),
                      style: TextStyle(
                          fontWeight: FontWeight.w400, fontSize: 14.0),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
