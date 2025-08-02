import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_book/model/common_collection_model.dart';
import 'package:ulektz/ui/my_book/model/common_library_book_model.dart';
import 'package:ulektz/ui/my_book/model/get_my_book_model.dart';

import '../../../core/middleware.dart';
import '../model/woocommMyLibraryModel.dart';

class MyBookViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;
  double _downloadProgress = 0.000001;

  get downloadProgress => _downloadProgress;
  DataBaseHelper dataBaseHelper = DataBaseHelper();
  bool isLoaded = false;
  bool isAvailableOfflineData = false;

  MyBookViewModel({this.ulektzApis, this.apiHandler});
  MiddleWare middleWare = MiddleWare();
  MyBookDetailModel mBookStoreDetail;
  MyLibraryModel myLibraryModel;
  List<Ebook> mybooks=[];
  List<Content> content=[];

  List<BookInfo> libraryBookInfo = [];
  List<ElibraryBookElement> personalBookInfo = [];
  List<ElibraryBookElement> eLibraryBookInfo = [];
  List<CommonBookInfo> commonBookInfo = [];
  DataConnectionStatus dataConnectionStatus;

  getMyBookDetail(BuildContext context) async {
    setState(ViewState.BUSY);
    dataConnectionStatus =
        Provider.of<DataConnectionStatus>(context, listen: false);
    List<CommonBookInfo> libraryBook = await dataBaseHelper.getLibraryBook();
    commonBookInfo = libraryBook;
    showLog('libraryBook===>>>>${libraryBook.length}');
    isLoaded = true;
   // setState(ViewState.IDLE);
    if (dataConnectionStatus == DataConnectionStatus.connected) {
      if (commonBookInfo.isNotEmpty) {
        getDataFromApi(commonBookInfo, context, false);
      } else {
        getDataFromApi(commonBookInfo, context, true);
      }
    }
    PreferenceConst.purchasedBooks="";
    var response =
    (await ulektzApis.getPurchasedBooks(context));
    if(response.length>0){
      await PreferenceHelper.setString(
          PreferenceConst.purchasedBooks,
          middleWare.validString(response.toString()));
    }
    print("commonBookInfo ${commonBookInfo.length}");
  }

  getDataFromApi(List<CommonBookInfo> libraryBook, BuildContext context,
      bool isShowProgress) async {
    try {
      if (isShowProgress) setState(ViewState.BUSY);
      myLibraryModel = await ulektzApis.getMyLibrarydetailWC(context,"");
      //mBookStoreDetail = await ulektzApis.getMyBookDetails(context, '');
      if (myLibraryModel.data != null) {
        mybooks = myLibraryModel.data.ebooks;
        print("List<Ebook> ebooks; ${mybooks.length} commonBookInfo length ${commonBookInfo.length}");
        // libraryBookInfo = mBookStoreDetail.output.institution.bookInfo;
        // personalBookInfo = mBookStoreDetail.output.personal.bookInfo;
        // eLibraryBookInfo = mBookStoreDetail.output.personal.elibraryBook;
        if(mybooks.length>0){
        for (Ebook libraryBookInfo in mybooks) {
          await dataBaseHelper.insertLibraryBook(CommonBookInfo(
            id: libraryBookInfo.id,
            contentCode: libraryBookInfo.bookId,
            name: libraryBookInfo.bookName,
            imagePath: libraryBookInfo.bookImage,
            //expiryStatus: libraryBookInfo.orderStatus,
            institutionName: libraryBookInfo.bookCategory,
            expiresMsg:libraryBookInfo.expiresMsg,
            lifetimeValidity: libraryBookInfo.lifetimeValidity,
            buyAgain: libraryBookInfo.buyAgain.toString(),
            bookId: libraryBookInfo.bookId,
            // bookDiff: libraryBookInfo.content.length != 0
            //     ? libraryBookInfo.content[0].bookDiff
            //     : null,
            authorName: libraryBookInfo.bookAuthor,
             bookType: libraryBookInfo.publishedOn,
             setBookLibraryType: libraryBookInfo.orderStatus,
            fileType: libraryBookInfo.bookType/*"pdf"*/ /*libraryBookInfo.content.length != 0
                  ? libraryBookInfo.content[0].collection[0].fileType
                  : ''*/,
            // setBookCategoryCount: libraryBookInfo.content.length > 0 ? 3 : 0,
          ));
          for (Content collection in libraryBookInfo.contents) {
            print("collection $collection");
            var downloadStatus =
            await dataBaseHelper.getDownloadStatusOfBook(collection.id);
            var extractPath =
            await dataBaseHelper.getExtractedBookPath(collection.id);
            await dataBaseHelper.insertCollectionBook(CommonCollection(
                bookID: collection.id,
                contentID: libraryBookInfo.bookId,
                bookName: collection.fileName,
                imagePath: libraryBookInfo.bookImage,
                //expiryStatus: collection.expiryStatus,
                institutionName: libraryBookInfo.bookCategory,
                //bookDiff: collection.bookDiff,
                fileType: libraryBookInfo.bookType,
                bookFilePath: collection.filePath,
                bookDownloadStatus: downloadStatus,
                setBookType: 'Publisher',
                extractBookPath: extractPath,
                bookAuthorName: libraryBookInfo.bookAuthor,
                encryptionType: '1'));
          }
        }}else {
          commonBookInfo =[];
        }
        /*if(mybooks.length>0){
          for (Ebook libraryBookInfo in mybooks) {
            await dataBaseHelper.insertLibraryBook(CommonBookInfo(
              id: libraryBookInfo.id,
              contentCode: libraryBookInfo.productId,
              name: libraryBookInfo.productName,
              imagePath: libraryBookInfo.productImage,
              //expiryStatus: libraryBookInfo.orderStatus,
              institutionName: libraryBookInfo.productCategory,
              // bookDiff: libraryBookInfo.content.length != 0
              //     ? libraryBookInfo.content[0].bookDiff
              //     : null,
              authorName: libraryBookInfo.productAuthor,
              // bookType: 'cloud',
              // setBookLibraryType: 'Publisher',
              fileType: "pdf" *//*libraryBookInfo.content.length != 0
                  ? libraryBookInfo.content[0].collection[0].fileType
                  : ''*//*,
              // setBookCategoryCount: libraryBookInfo.content.length > 0 ? 3 : 0,
            ));

            // for (ElibraryBookElement collection in libraryBookInfo) {
            //   var downloadStatus =
            //   await dataBaseHelper.getDownloadStatusOfBook(collection.id);
            //   var extractPath =
            //   await dataBaseHelper.getExtractedBookPath(collection.id);
            //   await dataBaseHelper.insertCollectionBook(CommonCollection(
            //       bookID: collection.id,
            //       contentID: collection.contentCode,
            //       bookName: collection.name,
            //       imagePath: collection.imagePath,
            //       expiryStatus: collection.expiryStatus,
            //       institutionName: collection.institutionName,
            //       bookDiff: collection.bookDiff,
            //       fileType: collection.collection[0].fileType,
            //       bookFilePath: collection.collection[0].bookpath,
            //       bookDownloadStatus: downloadStatus,
            //       setBookType: 'Publisher',
            //       extractBookPath: extractPath,
            //       bookAuthorName: null,
            //       encryptionType: collection.collection[0].encryptionType));
            // }
          }
        }else {
          commonBookInfo =[];
        }*/
        /*for (ElibraryBookElement personalBookInfo in personalBookInfo) {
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
                encryptionType: collection.encryptionType));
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
                encryptionType: collection.encryptionType));
          }
        }*/
        commonBookInfo = await dataBaseHelper.getLibraryBook();
        print("List<Ebook> after ${mybooks.length} commonBookInfo length ${commonBookInfo.length}, content length ${content.length}");
        isLoaded = true;
        await PreferenceHelper.setBool(
            PreferenceConst.openBookFirstTime, false);
      }
      /*else {
        libraryBookInfo = [];
        commonBookInfo = [];
      }*/
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}
