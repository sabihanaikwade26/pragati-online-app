import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/database/db_statics.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_book/pdf/model/database_model/last_read_book_details.dart';
import 'package:ulektz/ui/my_book/pdf/model/database_model/total_page_count.dart';
import 'package:flutter/material.dart';

class LoadPdfViewModel extends BaseModel {
  BuildContext context;
  UlektzApis ulektzApis;

  LoadPdfViewModel({this.context, this.ulektzApis});

  DataBaseHelper _dataBaseHelper = DataBaseHelper();
  int startingPageNumber = 0;
  bool isGetTotalPage = false;

  Future getLastReadPage(String bookId) async {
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
    isGetTotalPage = true;
    setState(ViewState.IDLE);
  }

  Future setLastReadPage(String bookId, String bookName, int currentPageNumber,
      int totalPageNumber,
      {String totalPageCountForFreeFlow = ""}) async {
    var highestReadPageNumber =
        await _dataBaseHelper.getHighestReadBookPageNumber(bookId);
    showLog(
        "LoadPdfViewModel :: setLastReadPage() 1 :: $highestReadPageNumber");
    if (currentPageNumber > highestReadPageNumber) {
      highestReadPageNumber = currentPageNumber;
    }
    showLog(
        "LoadPdfViewModel :: setLastReadPage() 11 :: $highestReadPageNumber");
    var lastReadBookTable = LastReadBookTable(
        id: int.parse(bookId),
        name: bookName,
        //userId: int.parse(await ulektzApis.userId),
        userId: 192277,
        orientation: "",
        chapterId: currentPageNumber,
        pageNumber: currentPageNumber,
        highestReadPageNumber: highestReadPageNumber,
        totalPageNumber: totalPageNumber,
        totalPageCountForFreeFlow: totalPageCountForFreeFlow,
        dateTime: DateTime.now().toString());
    showLog(
        "LoadPdfViewModel :: setLastReadPage() 2 :: $highestReadPageNumber");
    await _dataBaseHelper.insert(
        DbStatics.tableLastReadBook, lastReadBookTable.toMap());
    showLog(
        "LoadPdfViewModel :: setLastReadPage() 3 :: $highestReadPageNumber");
  }

  /*addBookmark(int bookId, int pageNumber, String timeStamp, String chapterTitle) async {
    var bookmarkTable = BookmarkTable(
        chapterId: pageNumber,
        bookId: bookId,
        pageNumber: pageNumber,
        dateTime: timeStamp,
        chapterTitle: chapterTitle);
    await _dataBaseHelper.insert(
        DbStatics.tableBookMarkPage, bookmarkTable.toMap());
    bookmarkPageNumberList.add(pageNumber);
    setState(ViewState.IDLE);
  }*/

}
