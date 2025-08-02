import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/home_search/model/book_search_keys_model.dart';
import 'package:ulektz/ui/home_search/view_model/search_provider.dart';
import 'package:ulektz/widgets/common.dart';

class PickEbookCategoryKeyView extends StatefulWidget {
  @override
  _PickEbookCategoryKeyViewState createState() =>
      _PickEbookCategoryKeyViewState();
}

class _PickEbookCategoryKeyViewState extends State<PickEbookCategoryKeyView> {
  bool isLoadFirst = false;

  String categoryName = '';
  SearchKeyProvider model;
  List<BookKey> categoryNameList = [];

  @override
  void initState() {
    super.initState();
  }

  _init() {
    if (!isLoadFirst) {
      if (model.bookCategoryInfoList.isEmpty ||
          model.bookUniversityInfoList.isEmpty ||
          model.bookPublisherInfoList.isEmpty ||
          model.bookFileFormatInfoList.isEmpty) {
        model
            .getBookSearchKeysInfo(context, Provider.of(context, listen: false))
            .then((value) {
          categoryNameList = model.bookCategoryNameList;
          isLoadFirst = true;
        });
      } else {
        categoryNameList = model.bookCategoryNameList;
        isLoadFirst = true;
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Categories',
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black
                  : Colors.white),
        ),
      ),
      body: Consumer<SearchKeyProvider>(
        builder: (context, model, child) {
          this.model = model;
          return Container(
            color: Theme.of(context).backgroundColor,
            child: NetworkConnectivity(
              onNetworkAvailable: () async {
                await _init();
                return true;
              },
              onReadyToShow: (value) => value
                  ? model.state == ViewState.BUSY
                      ? Center(
                          child: CircularProgressIndicator(),
                        )
                      : Stack(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 64.0),
                              child: Container(
                                child: ListView.builder(
                                  itemCount: model.bookCategoryInfoList.length,
                                  itemBuilder: (context, index) {
                                    return Material(
                                      color: Colors.transparent,
                                      child: Container(
                                        child: ListTile(
                                          title: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 12.0),
                                            child: Text(
                                              model.bookCategoryInfoList[index]
                                                  .name,
                                              style: TextStyle(
                                                fontSize: 17.4,
                                                fontWeight: FontWeight.w500,
                                                color: categoryNameList
                                                        .isNotEmpty
                                                    ? (categoryNameList[0]
                                                                .name ==
                                                            model
                                                                .bookCategoryInfoList[
                                                                    index]
                                                                .name
                                                        ? Colors.blue
                                                        : Colors.black)
                                                    : Colors.black,
                                              ),
                                            ),
                                          ),
                                          onTap: () {
                                            setState(() {
                                              categoryNameList.insert(
                                                  0,
                                                  model.bookCategoryInfoList[
                                                      index]);
                                              showLog(
                                                  "CourseFilterView :: ProviderValue :: 1 :: ${categoryNameList[0].id}");
                                            });
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            _bottomView(context, model)
                          ],
                        )
                  : Container(),
            ),
          );
        },
      ),
    );
  }

  _bottomView(BuildContext context, SearchKeyProvider model) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          Material(
            color: Colors.transparent,
            child: InkWell(
              splashColor: Colors.red,
              onTap: () => Navigator.pop(context),
              child: Container(
                  width: MediaQuery.of(context).size.width * 0.5,
                  height: 64,
                  color: Theme.of(context).hoverColor,
                  child: FlatButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Opacity(
                      opacity: 0.7,
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 17.3,
                        ),
                      ),
                    ),
                  )),
            ),
          ),
          Container(
            height: 64,
            width: MediaQuery.of(context).size.width * 0.5,
            color: Colors.blue[600],
            child: FlatButton(
              onPressed: () {
                Navigator.pop(context, categoryNameList);
              },
              child: Text(
                "Select",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 17.3,
                  color: Colors.white,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
