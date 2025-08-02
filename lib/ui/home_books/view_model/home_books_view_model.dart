import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/home_books/model/home_books_model.dart';
import 'package:ulektz/ui/my_book/model/common_collection_model.dart';
import 'package:ulektz/ui/my_book/model/common_library_book_model.dart';
import 'package:ulektz/ui/my_book/model/get_my_book_model.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';
import 'package:woocommerce/models/product_category.dart';
import 'package:woocommerce/models/products.dart';

import '../../../wooComm_ApiHandler/wooComApiHandler.dart';

class HomeBooksViewModel extends BaseModel {
  final CategoryArguments arguments;
  HomeBooksViewModel({this.context, this.ulektzApis, this.apiHandler,this.arguments});

  wooComApiHandler wooComapihandler =wooComApiHandler();
  UlektzApis ulektzApis;
  ApiHandler apiHandler;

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

  List<NewArrival> newArrival = List();
  List<TopSelling> topSelling = List();
  List<TopSelling> syllabus = List();
  List<TopSelling> eBook = List();
  List<TopSelling> notes = List();
  List<TopSelling> importantQuestions = List();
  List<Videos> videos = List();
  List<CategoryItems> categoryItems = List();
  HomeBooksModel homeBooksModel;
  BuildContext context;
  bool userLogin = false;
  bool isBuyNowStatus = false;
  MiddleWare middleWare = MiddleWare();
  DataConnectionStatus dataConnectionStatus;
 // List<WooProductCategory> ParentcategoryList =[];




  getHomeBooksData(BuildContext context, {bool isShowProgress = true}) async {
    try {
      if (isShowProgress) setState(ViewState.BUSY);

      dataConnectionStatus =
          Provider.of<DataConnectionStatus>(context, listen: false);

      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);

      homeBooksModel =
          await ulektzApis.callHomeBooks(context, await ulektzApis.userId);
      showLog("homeBooksModel :: $homeBooksModel");

      categoryItems.clear();
      newArrival.clear();
      topSelling.clear();
      syllabus.clear();
      eBook.clear();
      notes.clear();
      importantQuestions.clear();
      videos.clear();

      //Top Selling
      topSelling = homeBooksModel.output.result.books.topSelling;
      if (topSelling != null && topSelling.length > 0) {
        categoryItems.add(CategoryItems(
            "Top Selling", "assets/images/top_selling.png", false));
      } else
        topSelling = List();

      //New Releases
      newArrival = homeBooksModel.output.result.books.newArrival;
      if (newArrival != null && newArrival.length > 0) {
        categoryItems.add(CategoryItems(
            "New Releases", "assets/images/new_releases.png", false));
      } else
        newArrival = List();

      //EBook
      eBook = homeBooksModel.output.result.books.eBook;
      if (eBook != null && eBook.length > 0) {
        categoryItems
            .add(CategoryItems("eBooks", "assets/images/ebooks.png", false));
      } else
        eBook = List();

      //Lecture Notes
      notes = homeBooksModel.output.result.books.notes;
      if (notes != null && notes.length > 0) {
        categoryItems.add(CategoryItems(
            "Lecture Notes", "assets/images/lecture_notes.png", false));
      } else
        notes = List();

      //Syllabus
      syllabus = homeBooksModel.output.result.books.syllabus;
      if (syllabus != null && syllabus.length > 0) {
        categoryItems.add(
            CategoryItems("Syllabus", "assets/images/syllabus.png", false));
      } else
        syllabus = List();

      //Important Questions
      importantQuestions =
          homeBooksModel.output.result.books.importantQuestions;
      if (importantQuestions != null && importantQuestions.length > 0) {
        categoryItems.add(CategoryItems(
            "Important Questions", "assets/images/question_paper.png", false));
      } else
        importantQuestions = List();

      //Videos
      if (middleWare.strPubId.trim().isNotEmpty) {
        videos = List();
      } else {
        videos = homeBooksModel.output.result.books.videos;
        if (videos != null && videos.length > 0) {
          categoryItems
              .add(CategoryItems("Videos", "assets/images/videos.png", false));
        } else
          videos = List();
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
  // getCategoryList(int parentId) async {
  //   ParentcategoryList = await wooComapihandler.wooCommerce.getProductCategories(parent:parentId,);
  // }

  getBookDetail(WooProduct bookdetailsList, BuildContext context) async {
    try {
      //showLog("bookId : $bookId");
      await Navigator.pushNamed(context, RoutePaths.BookDetailViewPage,
          arguments: BookDetailViewArguments(
              bookdetailsList: bookdetailsList,
          ));
      _getRefresh();
    } catch (e) {
      showLog("bookId Error : ${e.toString()}");
    }
  }

  _getRefresh() async {
    try {
      await getHomeBooksData(context, isShowProgress: false);
      var openBookFirstTime =
          await PreferenceHelper.getBool(PreferenceConst.openBookFirstTime);
      if (openBookFirstTime) {
        await getMyBookDetail(context, false);
      }
    } catch (e) {
      print(e);
    }
  }

  Future<String> callAddToMyVideos(String videoId) async {
    var statusMsg = await ulektzApis.callAddToMyVideos(context, videoId);
    refresh();
    return statusMsg;
  }

  refresh() {
    try {
      setState(ViewState.BUSY);
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  Future<String> addToCart(String bookId) async {
    var result = await ulektzApis.callAddBookToCart(context, bookId);
    return result;
  }

  getMyBookDetail(BuildContext context, bool buy,
      {bool isShowProgress = true}) async {
    if (isShowProgress) setState(ViewState.BUSY);
    if (buy) {
      try {
        userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);

        homeBooksModel =
            await ulektzApis.callHomeBooks(context, await ulektzApis.userId);
        showLog("homeBooksModel :: $homeBooksModel");

        categoryItems.clear();
        newArrival.clear();
        topSelling.clear();
        syllabus.clear();
        eBook.clear();
        notes.clear();
        importantQuestions.clear();
        videos.clear();

        //Top Selling
        topSelling = homeBooksModel.output.result.books.topSelling;
        if (topSelling != null && topSelling.length > 0) {
          categoryItems.add(CategoryItems(
              "Top Selling", "assets/images/top_selling.png", false));
        } else
          topSelling = List();

        //New Releases
        newArrival = homeBooksModel.output.result.books.newArrival;
        if (newArrival != null && newArrival.length > 0) {
          categoryItems.add(CategoryItems(
              "New Releases", "assets/images/new_releases.png", false));
        } else
          newArrival = List();

        //EBook
        eBook = homeBooksModel.output.result.books.eBook;
        if (eBook != null && eBook.length > 0) {
          categoryItems
              .add(CategoryItems("eBooks", "assets/images/ebooks.png", false));
        } else
          eBook = List();

        //Lecture Notes
        notes = homeBooksModel.output.result.books.notes;
        if (notes != null && notes.length > 0) {
          categoryItems.add(CategoryItems(
              "Lecture Notes", "assets/images/lecture_notes.png", false));
        } else
          notes = List();

        //Syllabus
        syllabus = homeBooksModel.output.result.books.syllabus;
        if (syllabus != null && syllabus.length > 0) {
          categoryItems.add(
              CategoryItems("Syllabus", "assets/images/syllabus.png", false));
        } else
          syllabus = List();

        //Important Questions
        importantQuestions =
            homeBooksModel.output.result.books.importantQuestions;
        if (importantQuestions != null && importantQuestions.length > 0) {
          categoryItems.add(CategoryItems("Important Questions",
              "assets/images/question_paper.png", false));
        } else
          importantQuestions = List();

        //Videos
        if (middleWare.strPubId.trim().isNotEmpty) {
          videos = List();
        } else {
          videos = homeBooksModel.output.result.books.videos;
          if (videos != null && videos.length > 0) {
            categoryItems.add(
                CategoryItems("Videos", "assets/images/videos.png", false));
          } else
            videos = List();
        }
      } catch (e) {
        print(e);
      }
    }

    List<CommonBookInfo> libraryBook = await dataBaseHelper.getLibraryBook();
    commonBookInfo = libraryBook;
    showLog('libraryBook===>>>>${libraryBook.length}');
    isLoaded = true;
    setState(ViewState.IDLE);
    if (dataConnectionStatus == DataConnectionStatus.connected) {
      if (commonBookInfo.isNotEmpty) {
        getDataFromApi(commonBookInfo, context, false);
      } else {
        getDataFromApi(commonBookInfo, context, true);
      }
    }
  }

  getDataFromApi(List<CommonBookInfo> libraryBook, BuildContext context,
      bool isShowProgress) async {
    if (isShowProgress) setState(ViewState.BUSY);
    mBookStoreDetail = await ulektzApis.getMyBookDetails(context, '');
    if (mBookStoreDetail.output != null) {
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
              bookAuthorName: null,
              encryptionType: collection.collection[0].encryptionType));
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
      }
      commonBookInfo = await dataBaseHelper.getLibraryBook();
      isLoaded = true;
      await PreferenceHelper.setBool(PreferenceConst.openBookFirstTime, false);
    }
    setState(ViewState.IDLE);
    //}
  }

  buyNowStatus(TopSelling topSelling) async {
    {
      topSelling.isBuyNowProcess = true;
      setState(ViewState.IDLE);
      await getBuyNowStatusMyBookDetail(context, true);
      topSelling.isBuyNowProcess = false;
      setState(ViewState.IDLE);
    }
  }

  buyNowStatusNewArrival(NewArrival topSelling) async {
    {
      topSelling.isBuyNowProcess = true;
      setState(ViewState.IDLE);
      await getBuyNowStatusMyBookDetail(context, true);
      topSelling.isBuyNowProcess = false;
      setState(ViewState.IDLE);
    }
  }

  getBuyNowStatusMyBookDetail(BuildContext context, bool buy,
      {bool isShowProgress = true}) async {
    isBuyNowStatus = true;
    setState(ViewState.IDLE);
    if (buy) {
      try {
        userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);

        homeBooksModel =
            await ulektzApis.callHomeBooks(context, await ulektzApis.userId);
        showLog("homeBooksModel :: $homeBooksModel");

        categoryItems.clear();
        newArrival.clear();
        topSelling.clear();
        syllabus.clear();
        eBook.clear();
        notes.clear();
        importantQuestions.clear();
        videos.clear();

        //Top Selling
        topSelling = homeBooksModel.output.result.books.topSelling;
        if (topSelling != null && topSelling.length > 0) {
          categoryItems.add(CategoryItems(
              "Top Selling", "assets/images/top_selling.png", false));
        } else
          topSelling = List();

        //New Releases
        newArrival = homeBooksModel.output.result.books.newArrival;
        if (newArrival != null && newArrival.length > 0) {
          categoryItems.add(CategoryItems(
              "New Releases", "assets/images/new_releases.png", false));
        } else
          newArrival = List();

        //EBook
        eBook = homeBooksModel.output.result.books.eBook;
        if (eBook != null && eBook.length > 0) {
          categoryItems
              .add(CategoryItems("eBooks", "assets/images/ebooks.png", false));
        } else
          eBook = List();

        //Lecture Notes
        notes = homeBooksModel.output.result.books.notes;
        if (notes != null && notes.length > 0) {
          categoryItems.add(CategoryItems(
              "Lecture Notes", "assets/images/lecture_notes.png", false));
        } else
          notes = List();

        //Syllabus
        syllabus = homeBooksModel.output.result.books.syllabus;
        if (syllabus != null && syllabus.length > 0) {
          categoryItems.add(
              CategoryItems("Syllabus", "assets/images/syllabus.png", false));
        } else
          syllabus = List();

        //Important Questions
        importantQuestions =
            homeBooksModel.output.result.books.importantQuestions;
        if (importantQuestions != null && importantQuestions.length > 0) {
          categoryItems.add(CategoryItems("Important Questions",
              "assets/images/question_paper.png", false));
        } else
          importantQuestions = List();

        //Videos
        if (middleWare.strPubId.trim().isNotEmpty) {
          videos = List();
        } else {
          videos = homeBooksModel.output.result.books.videos;
          if (videos != null && videos.length > 0) {
            categoryItems.add(
                CategoryItems("Videos", "assets/images/videos.png", false));
          } else
            videos = List();
        }
      } catch (e) {
        print(e);
      }
    }

    List<CommonBookInfo> libraryBook = await dataBaseHelper.getLibraryBook();
    commonBookInfo = libraryBook;
    showLog('libraryBook===>>>>${libraryBook.length}');
    if (commonBookInfo.isNotEmpty) {
      getBuyNowStatusDataFromApi(commonBookInfo, context, false);
    } else {
      getBuyNowStatusDataFromApi(commonBookInfo, context, true);
    }
  }

  getBuyNowStatusDataFromApi(List<CommonBookInfo> libraryBook,
      BuildContext context, bool isShowProgress) async {
    try {
      if (isShowProgress) setState(ViewState.BUSY);
      mBookStoreDetail = await ulektzApis.getMyBookDetails(context, '');
      if (mBookStoreDetail.output != null) {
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
                bookAuthorName: null,
                encryptionType: collection.collection[0].encryptionType));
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
        }
        commonBookInfo = await dataBaseHelper.getLibraryBook();
        isLoaded = true;
        await PreferenceHelper.setBool(
            PreferenceConst.openBookFirstTime, false);
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}
class CategoryArguments{
  int categoryId;
  String displayName;
  CategoryArguments({this.categoryId,this.displayName});
}

