import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/constants/route_const.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/home_books/model/home_books_model.dart';
import 'package:ulektz/ui/my_book/view/book_detail_view.dart';

class MyLibraryViewAllViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;

  List<TopSelling> eBook = List();
  HomeBooksModel homeBooksModel;
  BuildContext context;
  bool userLogin = false;

  MyLibraryViewAllViewModel({this.context, this.ulektzApis, this.apiHandler});

  getVideosData(BuildContext context, {bool isShowProgress = true}) async {
    try {
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      eBook.clear();

      if (isShowProgress) setState(ViewState.BUSY);

      homeBooksModel =
          await ulektzApis.callHomeBooks(context, await ulektzApis.userId);
      showLog("homeBooksModel :: $homeBooksModel");

      //EBook
      eBook = homeBooksModel.output.result.books.eBook;
      if (eBook == null || eBook.length < 0) {
        eBook = List();
      }

      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  getBookDetail(String bookId, String bookName, String imagePath,
      String heroTag, BuildContext context) {
    try {
      showLog("bookId : $bookId");
      /*Navigator.pushNamed(context, RoutePaths.BookDetailViewPage,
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

}
