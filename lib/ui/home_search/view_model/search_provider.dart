import 'package:flutter/cupertino.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/home_search/model/book_search_keys_model.dart';

class SearchKeyProvider extends BaseModel {
  List bookSortByHashMap = [
    {
      'name': 'Popularity',
      'id': 'id desc',
    },
    {
      'name': 'Price low to high',
      'id': 'price asc',
    },
    {
      'name': 'Price high to low',
      'id': 'price desc',
    }
  ];
  List<BookKey> bookCategoryNameList = []; // catName
  List<BookKey> bookUniversityList = []; // univName
  List<BookKey> bookPublisherList = []; // publisherName
  List<BookKey> bookFileFormatList = [];
  List<BookKey> bookSortByList = [];

  List<BookKey> bookCategoryInfoList = [];
  List<BookKey> bookUniversityInfoList = [];
  List<BookKey> bookPublisherInfoList = [];
  List<BookKey> bookFileFormatInfoList = [];

  Future getBookSearchKeysInfo(
      BuildContext context, UlektzApis ulektzApis) async {
    setState(ViewState.BUSY);
    var response = await ulektzApis.callBookSearchKeysInfo(context);
    bookCategoryInfoList = response.categories;
    bookCategoryInfoList.insert(0, BookKey(name: "All", id: "0000"));
    bookUniversityInfoList = response.universities;
    bookUniversityInfoList.insert(0, BookKey(name: "All", id: "0000"));
    bookPublisherInfoList = response.publisher;
    bookFileFormatInfoList = response.fileType;
    setState(ViewState.IDLE);
  }
}
