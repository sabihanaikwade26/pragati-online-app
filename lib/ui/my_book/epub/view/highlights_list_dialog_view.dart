import 'dart:async';

import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_book/epub/model/database_model/highlight_table.dart';
import 'package:ulektz/ui/my_book/epub/view/epub_view.dart';
import 'package:ulektz/ui/my_book/epub/view_model/epub_view_page_view_model.dart';
import 'package:ulektz/ui/my_book/utils/epub_book_analyser.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HighlightsListDialogView extends StatefulWidget {
  final EpubBookAnalyser bookAnalyser;
  final Future Function(HighlightTable highlight) onDeleteHighlight;

  HighlightsListDialogView({this.bookAnalyser, this.onDeleteHighlight});

  @override
  _HighlightsListDialogViewState createState() =>
      _HighlightsListDialogViewState();
}

class _HighlightsListDialogViewState extends State<HighlightsListDialogView> {
  double listViewHeight = 0;

  GlobalKey<_HighlightListState> highlightListState = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Highlights',
          style: TextStyle(color: Colors.black),
        ),
      ),
      backgroundColor: Colors.white,
      body: BaseWidget<EpubViewPageViewModel>(
        model: EpubViewPageViewModel(
            ulektzApis: Provider.of(context),
            bookId: widget.bookAnalyser.bookId),
        onModelReady: (model) => model.getHighlightList(),
        builder: (context, model, child) {
          return Container(
            color: Colors.white,
            height: CustomAppTheme.fullHeight(context),
            child: model.highlightList.isNotEmpty
                ? SingleChildScrollView(
                    child: Column(
                    children: [
                      SizedBox(height: 8),
                      //_highlightList(model),
                      Padding(
                        padding:
                            const EdgeInsets.fromLTRB(18.0, 12.0, 14.0, 18.0),
                        child: Text(
                          widget.bookAnalyser.title,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 30.0),
                            child: Container(
                              width: 2,
                              color: Colors.grey.withOpacity(0.2),
                              height: listViewHeight + 14,
                            ),
                          ),
                          _HighlightList(
                            key: highlightListState,
                            model: model,
                            onDelete: (HighlightTable highlight) {
                              //_showDeleteBookmarkDialog(model, id);
                              _showDialogForDeleteHighlight(model, highlight);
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
                        padding: const EdgeInsets.only(left: 55.0, top: 0.0),
                        child: Container(
                          height: 1,
                          color: Colors.grey.withOpacity(0.3),
                        ),
                      ),
                    ],
                  ))
                : _emptyHighlightsView(),
          );
        },
      ),
    );
  }

  _showDialogForDeleteHighlight(
      EpubViewPageViewModel model, HighlightTable highlight) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirmation"),
          content: Text(
            "Are you sure want to delete this Highlight?",
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            FlatButton(
              child: Text(
                "DELETE",
                style: TextStyle(color: Color(0xff009788), fontSize: 16),
              ),
              onPressed: () async {
                await widget.onDeleteHighlight(highlight);
                //model.removeHighlight(id);
                model.getHighlightList();
                Navigator.pop(context);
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
        listViewHeight = highlightListState.currentState.context.size.height;
      });
    });
  }

  _emptyHighlightsView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 56.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              'assets/images/no_highlights.png',
              width: 163,
              height: 163,
            ),
            SizedBox(height: 10),
            Opacity(
              opacity: 0.5,
              child: Text(
                "You haven't added any highlights",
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

  _highlightList(EpubViewPageViewModel model) {
    return ListView.separated(
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      itemCount: model.highlightList.length,
      separatorBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: 1,
            color: Colors.grey.withOpacity(0.3),
          ),
        );
      },
      itemBuilder: (context, index) {
        return _highlightItemView(model.highlightList[index]);
      },
    );
  }

  _circleColor(String colorName) {
    var colorCode;
    HighlightColor.values.forEach((element) {
      if (element.name == colorName) {
        colorCode = element.code;
      }
    });
    return colorCode;
  }

  _highlightItemView(HighlightTable highlight) {
    return ListTile(
      leading: Container(
        /*decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _circleColor(highlight.colorCode)
        ),*/
        child: Padding(
          padding: const EdgeInsets.all(0.0),
          child: CircleAvatar(
            backgroundColor: lightIconBackgroundColor,
            child: Icon(
              Icons.highlight,
              color: Colors.black.withOpacity(0.7),
              size: 22,
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Text(
            highlight.chapterId == 0
                ? 'Introduction'
                : 'Chapter ${highlight.chapterId}',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          //Icon(Icons.close)
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 1),
          Text(
            //widget.bookAnalyser.tableOfContentItemList[1].value,
            //dummyText1 + dummyText1,
            highlight.selectedText,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            //style: TextStyle(fontSize: 15),
          ),
          SizedBox(height: 3),
          Text(
            //'Yesterday 10:00 pm',
            getDateFromTimeStampForPost(highlight.timestamp),
            style: TextStyle(fontWeight: FontWeight.w300, fontSize: 11.0),
          )
        ],
      ),
      /*trailing: IconButton(
        icon: Icon(Icons.edit),
        onPressed: () {},
      ),*/
      onTap: () {
        Navigator.pop(context, highlight.pageNo);
      },
    );
  }
}

class _HighlightList extends StatefulWidget {
  final EpubViewPageViewModel model;
  final Function(double height) setHeight;
  final Function(HighlightTable highlight) onDelete;

  _HighlightList({
    Key key,
    this.model,
    this.setHeight,
    this.onDelete,
  }) : super(key: key);

  @override
  _HighlightListState createState() => _HighlightListState();
}

class _HighlightListState extends State<_HighlightList> {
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
        itemCount: widget.model.highlightList.length,
        separatorBuilder: (context, index) {
          return Padding(
            //padding: EdgeInsets.all(widget.isComeFromPdfView ? 0.0 : 10.0),
            padding: EdgeInsets.fromLTRB(45.0, 12.0, 0.0, 12.0),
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
              Navigator.pop(context, widget.model.highlightList[index].pageNo);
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
                                child: Icon(Icons.highlight,
                                    color: Color(0xff787EFF), size: 23),
                              ),
                            ),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    /*widget.model.highlightList[index].chapterId == 0
                                        ? 'Introduction'
                                        : 'Chapter ${widget.model.highlightList[index].chapterId}',*/
                                    'Location ${int.parse(widget.model.highlightList[index].pageNo) + 1}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 16.7),
                                  ),
                                  SizedBox(height: 2),
                                  Opacity(
                                    opacity: 0.61,
                                    child: Text(
                                      widget.model.highlightList[index]
                                          .selectedText,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () =>
                            widget.onDelete(widget.model.highlightList[index]),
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
                  padding: const EdgeInsets.only(top: 4.0, right: 8.0),
                  child: Opacity(
                    opacity: 0.6,
                    child: Text(
                      //'Yesterday 10:00 pm',
                      getDateFromTimeStampForEpub(
                          widget.model.highlightList[index].timestamp),
                      style: TextStyle(
                          fontWeight: FontWeight.w400, fontSize: 13.2),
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
