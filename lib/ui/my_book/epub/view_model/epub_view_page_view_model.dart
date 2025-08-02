import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/database/db_statics.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_book/epub/model/database_model/bookmark_table.dart';
import 'package:ulektz/ui/my_book/epub/model/database_model/highlight_table.dart';
import 'package:ulektz/ui/my_book/epub/model/api_model/epub_video_tag_response.dart';
import 'package:ulektz/ui/my_book/pdf/model/database_model/last_read_book_details.dart';
import 'package:ulektz/ui/my_book/pdf/model/database_model/total_page_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EpubViewPageViewModel extends BaseModel {
  UlektzApis ulektzApis;
  String bookId;

  EpubViewPageViewModel({this.ulektzApis, this.bookId});

  final methodChannel = MethodChannel(CommonConst.nativeChannelName);
  DataBaseHelper _dataBaseHelper = DataBaseHelper();
  List<HighlightTable> notesList = [];
  List<HighlightTable> highlightList = [];
  List<int> bookmarkPageNumberList = [];
  List<BookmarkTable> bookmarkList = [];
  int startingPageNumber = 0;

  Future addHighlight(
      {int highlightId = 0,
      int currentPageNumber,
      int statingPosition,
      int endingPosition,
      String selectedText,
      String bookId,
      String timeStamp,
      String highlightType,
      String noteTitle = '',
      String syncId = '',
      String colorCode = 'yellow',
      String mediaType = '',
      String mediaId = '',
      String mediaUrl = '',
      int pageNumber}) async {
    var highlightTable = HighlightTable(
        chapterId: currentPageNumber,
        startPos: statingPosition,
        endPos: endingPosition,
        selectedText: selectedText,
        bookId: bookId.toString(),
        timestamp: timeStamp,
        type: highlightType,
        noteText: noteTitle,
        syncId: syncId,
        colorCode: colorCode,
        mediaType: mediaType,
        mediaId: mediaId,
        mediaUrl: mediaUrl,
        pageNo: pageNumber.toString());
    if (highlightId != 0) highlightTable.highlightId = highlightId;
    await _dataBaseHelper.insert(
        DbStatics.tableHighLight, highlightTable.toMap());
  }

  Future getLastReadPage() async {
    setState(ViewState.BUSY);
    startingPageNumber =
        await _dataBaseHelper.getLastReadBookPageNumber(bookId);
    setState(ViewState.IDLE);
  }

  Future insertTotalPageCountDetailsIntoDb(
      String bookId, String totalPage) async {
    var totalPageCount = TotalPageCount(
        bookId: bookId,
        chapterPageCount: '',
        totalPageCount: totalPage,
        orientation: '');
    await _dataBaseHelper.insert(
        DbStatics.tableTotalPageCount, totalPageCount.toJson());
    //isGetTotalPage = true;
    setState(ViewState.IDLE);
  }

  Future<int> getLastlyInsertedPrimaryKeyFromHighlight(
      int startPosition, int endPosition, int chapterId) async {
    return await _dataBaseHelper.getLastlyInsertedPrimaryKeyFromHighlight(
        startPosition, endPosition, chapterId);
  }

  Future<List<HighlightTable>> getHighlightAndNotesDetails(
      int chapterId) async {
    return await _dataBaseHelper.getHighlightAndNotesDetails(bookId, chapterId);
  }

  getNotesList() async {
    setState(ViewState.BUSY);
    notesList = await _dataBaseHelper.getNotesDetails(bookId);
    setState(ViewState.IDLE);
  }

  getHighlightList() async {
    setState(ViewState.BUSY);
    highlightList = await _dataBaseHelper.getHighlightDetails(bookId);
    setState(ViewState.IDLE);
  }

  updateNoteTitle(int highlightId, String noteTitle, String colorCode) async {
    setState(ViewState.BUSY);
    notesList = await _dataBaseHelper.updateNoteTitle(
        highlightId, noteTitle, colorCode);
    await getNotesList();
  }

  removeNote(int highlightId) async {
    await _dataBaseHelper.deleteHighlightOrNote(highlightId);
    getNotesList();
  }

  removeHighlight(int highlightId) async {
    await _dataBaseHelper.deleteHighlightOrNote(highlightId);
    getHighlightList();
  }

  addBookmark(int pageNumber, String timeStamp, String chapterTitle) async {
    var bookmarkTable = BookmarkTable(
        chapterId: pageNumber,
        bookId: int.parse(bookId),
        pageNumber: pageNumber,
        dateTime: timeStamp,
        chapterTitle: chapterTitle);
    await _dataBaseHelper.insert(
        DbStatics.tableBookMarkPage, bookmarkTable.toMap());
    bookmarkPageNumberList.add(pageNumber);
    setState(ViewState.IDLE);
  }

  deleteBookmark(int pageNumber) async {
    await _dataBaseHelper.deleteBookmark(int.parse(bookId), pageNumber);
    bookmarkPageNumberList.remove(pageNumber);
    setState(ViewState.IDLE);
  }

  getBookmarkPageNumbers() async {
    bookmarkList =
        (await _dataBaseHelper.getBookmarkDetails(int.parse(bookId)));
    bookmarkPageNumberList = bookmarkList.map((e) => e.pageNumber).toList();
    setState(ViewState.IDLE);
  }

  addLastReadBookDetails(
      String name, int pageNumber, int totalPageNumber, String orientation,
      {String totalPageCountForFreeFlow = ""}) async {
    var highestReadPageNumber =
        await _dataBaseHelper.getHighestReadBookPageNumber(bookId);
    //showLog("LoadPdfViewModel :: setLastReadPage() :: $highestPageNumber");
    if (pageNumber > highestReadPageNumber) {
      highestReadPageNumber = pageNumber;
    }
    var lastReadBookTable = LastReadBookTable(
        id: int.parse(bookId),
        name: name,
        //userId: int.parse(await ulektzApis.userId),
        userId: 1,
        orientation: orientation,
        chapterId: pageNumber,
        pageNumber: pageNumber,
        highestReadPageNumber: highestReadPageNumber,
        totalPageNumber: totalPageNumber,
        totalPageCountForFreeFlow: totalPageCountForFreeFlow,
        dateTime: DateTime.now().toString());
    await _dataBaseHelper.insert(
        DbStatics.tableLastReadBook, lastReadBookTable.toMap());
  }

  /*Future<int> getLastReadPage(String bookId) async {
    return await _dataBaseHelper.getLastReadBookPageNumber(bookId);
  }*/

  Future<List<VideoTag>> getVideoTagDetails(
      BuildContext context, String contentId) async {
    var response =
        (await ulektzApis.callEpubVideoTagDetails(context, contentId));
    if (response.output.status.toLowerCase() == 'success') {
      return response.output.oer;
    } else {
      return [];
    }
  }

  enableScreenshot(bool canTakeScreenshot) {
    //methodChannel.invokeMethod('preventScreenshot', {'canTakeScreenshot': canTakeScreenshot});
  }
}
