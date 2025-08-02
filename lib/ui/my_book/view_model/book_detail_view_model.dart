import 'package:flutter/material.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_book/model/book_details_model.dart';
import 'package:ulektz/ui/my_book/model/common_collection_model.dart';
import 'package:ulektz/ui/my_book/model/common_library_book_model.dart';
import 'package:ulektz/ui/my_book/model/get_my_book_model.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';
import 'package:ulektz/wooComm_ApiHandler/relatted_Books/relatted_Book_Model.dart';

class BookDetailViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;
  BuildContext context;

  BookDetailViewModel({this.context, this.ulektzApis, this.apiHandler});

  //MyBook Model

  double _downloadProgress = 0.000001;

  get downloadProgress => _downloadProgress;
  DataBaseHelper dataBaseHelper = DataBaseHelper();
  bool isLoaded = false;
  bool isAvailableOfflineData = false;

  MyBookDetailModel mBookStoreDetail;
  List<BookInfo> libraryBookInfo = [];
  List<ElibraryBookElement> personalBookInfo = [];
  List<ElibraryBookElement> eLibraryBookInfo = [];
  List<CommonBookInfo> commonBookInfo = [];

  //BookStoreDetail mBookStoreDetail;
  BookDetailsModel bookDetailsModel;
  RelattedBookModel relattedBookModel;
  BookDetailInfo mBookInfo;
  bool isBuyNowButtonProgress = false;
  List<RelatedBooks> relatedBooks;
  bool userLogin = false;
  List<Datum> woorelattedBooks=[];

  getBookStoreDetail(String bookId) async {
    try {
      setState(ViewState.BUSY);
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      bookDetailsModel = await ulektzApis.callBookDetail(context, bookId);
      mBookInfo = bookDetailsModel.bookInfo;
      //Related Books
      relatedBooks = bookDetailsModel.relatedBooks;
      if (relatedBooks == null || relatedBooks.length < 0)
      {
        relatedBooks = List();
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  Future<RelattedBookModel> getWooRelattedBooks({BuildContext context, String bookId, String perPage}) async {
    try{
      setState(ViewState.BUSY);
      var result= await ulektzApis.relattedBooks(context:context,bookId:bookId,perpage:perPage);
      woorelattedBooks.addAll(result.data);
      print('lenth1$woorelattedBooks');
      setState(ViewState.IDLE);
    } catch(e){
      print(e);
    }}

  Future<String> addToCart(String bookId) async {
    isBuyNowButtonProgress = true;
    setState(ViewState.IDLE);
    var result = await ulektzApis.callAddBookToCart(context, bookId);
    isBuyNowButtonProgress = false;
    setState(ViewState.IDLE);
    return result;
  }

  getBookDetail(
      {String bookId,
      String bookName,
      String imagePath,
      String heroTag,
      BuildContext context}) {
    try {
      showLog("bookId : $bookId");
     /* Navigator.pushNamed(context, RoutePaths.BookDetailViewPage,
          arguments: BookDetailViewArguments(
              id: bookId,
              bookName: bookName,
              imagePath: imagePath,
              offeredBy: "",
              heroTag: heroTag));*/
    } catch (e) {
      showLog("bookId Error : ${e.toString()}");
    }
  }


  getMyBookDetail(BuildContext context) async
  {
    if (!userLogin) {
      setState(ViewState.IDLE);
      return;
    }
    List<CommonBookInfo> libraryBook = await dataBaseHelper.getLibraryBook();
    commonBookInfo = libraryBook;
    showLog('libraryBook===>>>>${libraryBook.length}');
    isLoaded = true;
    if (commonBookInfo.isNotEmpty) {
      getDataFromApi(commonBookInfo, context, false);
    } else {
      getDataFromApi(commonBookInfo, context, true);
    }
  }

  getDataFromApi(List<CommonBookInfo> libraryBook, BuildContext context,
      bool isShowProgress) async {
    mBookStoreDetail = await ulektzApis.getMyBookDetails(context, '');
    libraryBookInfo = mBookStoreDetail.output.institution.bookInfo;
    personalBookInfo = mBookStoreDetail.output.personal.bookInfo;
    eLibraryBookInfo = mBookStoreDetail.output.personal.elibraryBook;

    for (BookInfo libraryBookInfo in libraryBookInfo) {
      await dataBaseHelper.insertLibraryBook(CommonBookInfo(
        id: libraryBookInfo.subjectId,
        contentCode: libraryBookInfo.subjectCode,
        name: libraryBookInfo.subjectName,
        imagePath: libraryBookInfo.content.length != 0
            ? libraryBookInfo.content[0].imagePath
            : null,
        expiryStatus: libraryBookInfo.content.length != 0
            ? libraryBookInfo.content[0].expiryStatus
            : null,
        institutionName: libraryBookInfo.content.length != 0
            ? libraryBookInfo.content[0].institutionName
            : null,
        bookDiff: libraryBookInfo.content.length != 0
            ? libraryBookInfo.content[0].bookDiff
            : null,
        authorName: null,
        bookType: 'cloud',
        setBookLibraryType: 'Publisher',
        fileType: libraryBookInfo.content.length != 0
            ? libraryBookInfo.content[0].collection[0].fileType
            : '',
        setBookCategoryCount: libraryBookInfo.content.length > 0 ? 3 : 0,
      ));
      for (ElibraryBookElement collection in libraryBookInfo.content) {
        var downloadStatus =
            await dataBaseHelper.getDownloadStatusOfBook(collection.id);
        var extractPath =
            await dataBaseHelper.getExtractedBookPath(collection.id);
        await dataBaseHelper.insertCollectionBook(CommonCollection(
            bookID: collection.id,
            contentID: collection.contentCode,
            bookName: collection.name,
            imagePath: collection.imagePath,
            expiryStatus: collection.expiryStatus,
            institutionName: collection.institutionName,
            bookDiff: collection.bookDiff,
            fileType: collection.collection[0].fileType,
            bookFilePath: collection.collection[0].bookpath,
            bookDownloadStatus: downloadStatus,
            setBookType: 'Publisher',
            extractBookPath: extractPath,
            bookAuthorName: null));
      }
    }
    for (ElibraryBookElement personalBookInfo in personalBookInfo) {
      await dataBaseHelper.insertLibraryBook(CommonBookInfo(
          id: personalBookInfo.id,
          contentCode: personalBookInfo.contentCode,
          name: personalBookInfo.name,
          imagePath: personalBookInfo.imagePath,
          expiryStatus: personalBookInfo.expiryStatus,
          institutionName: null,
          bookDiff: personalBookInfo.bookDiff,
          authorName: personalBookInfo.authorName,
          bookType: 'cloud',
          setBookLibraryType: 'Personal',
          fileType: personalBookInfo.collection.length != 0
              ? personalBookInfo.collection[0].fileType
              : '',
          setBookCategoryCount: 0));
      for (Collection collection in personalBookInfo.collection) {
        showLog('CollectionData,$collection');
        var downloadStatus =
            await dataBaseHelper.getDownloadStatusOfBook(collection.id);
        var extractPath =
            await dataBaseHelper.getExtractedBookPath(collection.id);
        await dataBaseHelper.insertCollectionBook(CommonCollection(
          bookID: collection.id,
          contentID: collection.contentId,
          bookName: collection.name,
          imagePath: personalBookInfo.imagePath,
          expiryStatus: personalBookInfo.expiryStatus,
          institutionName: null,
          bookDiff: personalBookInfo.bookDiff,
          fileType: collection.fileType,
          bookFilePath: collection.bookpath,
          bookDownloadStatus: downloadStatus,
          setBookType: 'Personal',
          extractBookPath: extractPath,
          bookAuthorName: personalBookInfo.authorName,
        ));
      }
    }
    for (ElibraryBookElement eLibraryBookInfo in eLibraryBookInfo) {
      await dataBaseHelper.insertLibraryBook(CommonBookInfo(
          id: eLibraryBookInfo.id,
          contentCode: eLibraryBookInfo.contentCode,
          name: eLibraryBookInfo.name,
          imagePath: eLibraryBookInfo.imagePath,
          expiryStatus: eLibraryBookInfo.expiryStatus,
          institutionName: eLibraryBookInfo.institutionName,
          bookDiff: eLibraryBookInfo.bookDiff,
          authorName: null,
          bookType: 'ELibrary',
          setBookLibraryType: 'Publisher',
          fileType: eLibraryBookInfo.collection.length != 0
              ? eLibraryBookInfo.collection[0].fileType
              : '',
          setBookCategoryCount: 0));
      for (Collection collection in eLibraryBookInfo.collection) {
        showLog('CollectionData,$collection');
        var downloadStatus =
            await dataBaseHelper.getDownloadStatusOfBook(collection.id);
        var extractPath =
            await dataBaseHelper.getExtractedBookPath(collection.id);
        await dataBaseHelper.insertCollectionBook(CommonCollection(
          bookID: collection.id,
          contentID: collection.contentId,
          bookName: collection.name,
          imagePath: eLibraryBookInfo.imagePath,
          expiryStatus: eLibraryBookInfo.expiryStatus,
          institutionName: eLibraryBookInfo.institutionName,
          bookDiff: eLibraryBookInfo.bookDiff,
          fileType: collection.fileType,
          bookFilePath: collection.bookpath,
          bookDownloadStatus: downloadStatus,
          setBookType: 'ElibraryBook',
          extractBookPath: extractPath,
          bookAuthorName: null,
        ));
      }
    }
    commonBookInfo = await dataBaseHelper.getLibraryBook();
    isLoaded = true;
    await PreferenceHelper.setBool(PreferenceConst.openBookFirstTime, false);
    setState(ViewState.IDLE);
    //}
  }
}
