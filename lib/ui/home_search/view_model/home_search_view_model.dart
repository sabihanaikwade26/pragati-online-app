import 'package:flutter/material.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/home_search/model/search_ebooks_model.dart';
import 'package:ulektz/ui/home_search/view/home_search_view.dart';
import 'package:ulektz/ui/home_search/view_model/search_provider.dart';

class HomeSearchViewModel extends BaseModel {
  List<SearchBook> searchEbookList = [];
  MiddleWare middleWare = MiddleWare();
  UlektzApis ulektzApis;
  SearchKeyProvider searchKeyProvider;
  BuildContext context;

  HomeSearchViewModel({this.context, this.ulektzApis, this.searchKeyProvider});

  SearchType searchType = SearchType.Ebooks;

  // Ebooks
  String bookCategoryName = '';
  String bookUniversityName = '';
  String bookPublisherName = '';
  String bookFileFormat = '';
  List<String> bookArgumentsList = [];
  String bookArguments = '';

  bool isEndOfThePageInEbook = false;

  // Ebook
  int ebookCurrentPage = 0;
  int ebookNumberOfItem = 0;

  SearchEbooksModel searchEbooksModel;

  setSearchOptionType(SearchType searchType) {
    try {
      this.searchType = searchType;
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  search(String key) async {
    try {
      setState(ViewState.BUSY);
      setArgumentsIntoQuery();
      if (searchType == SearchType.Ebooks) {
        String query = "";
        if (middleWare.strPubId.trim().isEmpty) {
          query = key.isNotEmpty
              ? '(name:(*$key*)) AND (publisher_id:"")' +
                  '${bookArguments.trim()}'
              : 'name:** ${bookArguments.trim() + ' AND (publisher_id:"")'}';
        } else {
          query = key.isNotEmpty
              ? '(name:(*$key*)) AND (publisher_id:${middleWare.strPubId})' +
                  '${bookArguments.trim()}'
              : 'name:** ${bookArguments.trim() + ' AND (publisher_id:${middleWare.strPubId})'}';
        }
        ebookCurrentPage = 0;
        searchEbooksModel = await ulektzApis.callSearchEbooks(
            query.replaceAll('&', 'and') +
                '&sort=${searchKeyProvider.bookSortByList.isNotEmpty ? searchKeyProvider.bookSortByList[0].id : searchKeyProvider.bookSortByHashMap[0]['id']}',
            ebookCurrentPage);
        if (searchEbooksModel.responseHeader != null) {
          ebookNumberOfItem = searchEbooksModel.response.numFound;
          searchEbookList.clear();
          isEndOfThePageInEbook = false;
          searchEbookList.addAll(searchEbooksModel.response.docs);
        }
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  getMoreSearch(String key) async {
    try {
      setState(ViewState.BUSY);
      if (searchType == SearchType.Ebooks) {
        String query = "";
        if (middleWare.strPubId.trim().isEmpty) {
          query = key.isNotEmpty
              ? '(name:(*$key*)) AND (publisher_id:"")' +
                  '${bookArguments.trim()}'
              : 'name:** ${bookArguments.trim() + ' AND (publisher_id:"")'}';
        } else {
          query = key.isNotEmpty
              ? '(name:(*$key*)) AND (publisher_id:${middleWare.strPubId})' +
                  '${bookArguments.trim()}'
              : 'name:** ${bookArguments.trim() + ' AND (publisher_id:${middleWare.strPubId})'}';
        }
        ebookCurrentPage = ebookCurrentPage + 1;
        var searchModel = await ulektzApis.callSearchEbooks(
            query.replaceAll('&', 'and') +
                '&sort=${searchKeyProvider.bookSortByList.isNotEmpty ? searchKeyProvider.bookSortByList[0].id : searchKeyProvider.bookSortByHashMap[0]['id']}',
            ebookCurrentPage);
        ebookNumberOfItem = searchModel.response.numFound;
        if (searchModel.response.docs.isNotEmpty) {
          searchEbookList.addAll(searchModel.response.docs);
          showLog(
              "HomeSearchViewModel :: getMoreSearch() :: ${searchEbookList.length}");
        } else
          isEndOfThePageInEbook = true;
      }
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  setArgumentsIntoQuery() {
    try {
      if (searchType == SearchType.Ebooks) {
        setBooksArguments();
      }
    } catch (e) {
      print(e);
    }
  }

  setBooksArguments() {
    try {
      bookArguments = '';
      bookArgumentsList.clear();
      bookCategoryName = searchKeyProvider.bookCategoryNameList.isNotEmpty
          ? searchKeyProvider.bookCategoryNameList[0].id.contains("0000")
              ? ''
              : '(catId:${searchKeyProvider.bookCategoryNameList[0].id})'
          : '';

      bookUniversityName = searchKeyProvider.bookUniversityList.isNotEmpty
          ? searchKeyProvider.bookUniversityList[0].id.contains("0000")
              ? ''
              : '(' +
                  (searchKeyProvider.bookUniversityList
                      .map((e) => 'univId:${e.id}')
                      .toList()
                      .toString()
                      .substring(
                          1,
                          searchKeyProvider.bookUniversityList
                                  .map((e) => 'univId:${e.id}')
                                  .toList()
                                  .toString()
                                  .length -
                              1)
                      .toString()
                      .replaceAll(', ', ' OR ')) +
                  ')'
          : '';

      bookPublisherName = searchKeyProvider.bookPublisherList.isNotEmpty
          ? '(' +
              (searchKeyProvider.bookPublisherList
                  .map((e) => 'publisher_id:${e.id}')
                  .toList()
                  .toString()
                  .substring(
                      1,
                      searchKeyProvider.bookPublisherList
                              .map((e) => 'publisher_id:${e.id}')
                              .toList()
                              .toString()
                              .length -
                          1)
                  .toString()
                  .replaceAll(', ', ' OR ')) +
              ')'
          : '';

      bookFileFormat = searchKeyProvider.bookFileFormatList.isNotEmpty
          ? '(' +
              (searchKeyProvider.bookFileFormatList
                  .map((e) => 'fileType:${e.id}')
                  .toList()
                  .toString()
                  .substring(
                      1,
                      searchKeyProvider.bookFileFormatList
                              .map((e) => 'fileType:${e.id}')
                              .toList()
                              .toString()
                              .length -
                          1)
                  .toString()
                  .replaceAll(', ', ' OR ')) +
              ')'
          : '';

      if (bookCategoryName.isNotEmpty) bookArgumentsList.add(bookCategoryName);
      if (bookUniversityName.isNotEmpty)
        bookArgumentsList.add(bookUniversityName);
      if (bookPublisherName.isNotEmpty)
        bookArgumentsList.add(bookPublisherName);
      if (bookFileFormat.isNotEmpty) bookArgumentsList.add(bookFileFormat);

      showLog(
          "HomeSearchViewModel :: setBooksArguments() :: ${bookArgumentsList.toString()}");
      if (bookArgumentsList.toString().length == 2) {
        bookArguments = '';
      } else {
        bookArguments = ' AND ' +
            bookArgumentsList
                .toString()
                .substring(1, bookArgumentsList.toString().length - 1)
                .replaceAll(', ', ' AND ');
      }
      showLog("HomeSearchViewModel :: setBooksArguments() :: $bookArguments");
    } catch (e) {
      print(e);
    }
  }
}
