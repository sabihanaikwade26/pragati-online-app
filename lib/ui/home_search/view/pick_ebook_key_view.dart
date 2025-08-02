import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/home_search/model/book_search_keys_model.dart';
import 'package:ulektz/ui/home_search/view/ebook_filter_view.dart';
import 'package:ulektz/ui/home_search/view_model/search_provider.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:ulektz/widgets/labeled_checkbox.dart';

class PickEbookKeyView extends StatefulWidget {
  final String searchKeyType;

  PickEbookKeyView({this.searchKeyType});

  @override
  _PickEbookKeyViewState createState() => _PickEbookKeyViewState();
}

class _PickEbookKeyViewState extends State<PickEbookKeyView> {
  bool isLoadFirst = false;

  List<BookKey> _bookKeyInfoList = [];
  List<BookKey> _keyList = [];

  SearchKeyProvider model;

  @override
  void initState() {
    super.initState();
  }

  _init() {
    try {
      if (!isLoadFirst) {
        if (model.bookCategoryInfoList.isEmpty ||
            model.bookUniversityInfoList.isEmpty ||
            model.bookPublisherInfoList.isEmpty ||
            model.bookFileFormatInfoList.isEmpty) {
          model
              .getBookSearchKeysInfo(
                  context, Provider.of(context, listen: false))
              .then((value) {
            _setValuesIntoList();
            isLoadFirst = true;
          });
        } else {
          _setValuesIntoList();
          isLoadFirst = true;
        }
        setState(() {});
      }
    } catch (e) {
      print(e);
    }
  }

  _setValuesIntoList() {
    try {
      if (widget.searchKeyType == SearchKeyType.bookUniversity) {
        _keyList = model.bookUniversityList;
        model.bookUniversityInfoList.forEach((element) {
          _bookKeyInfoList.add(BookKey(
              id: element.id,
              name: element.name,
              isChecked: element.isChecked));
        });
      } else if (widget.searchKeyType == SearchKeyType.bookPublisher) {
        _keyList = model.bookPublisherList;
        model.bookPublisherInfoList.forEach((element) {
          _bookKeyInfoList.add(BookKey(
              id: element.id,
              name: element.name,
              isChecked: element.isChecked));
        });
      } else {
        _keyList = model.bookFileFormatList;
        model.bookFileFormatInfoList.forEach((element) {
          _bookKeyInfoList.add(BookKey(
              id: element.id,
              name: element.name,
              isChecked: element.isChecked));
        });
      }
      for (BookKey element in _bookKeyInfoList) {
        for (BookKey element1 in _keyList) {
          if (element1.id == element.id) {
            element.isChecked = true;
          }
        }
      }
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.searchKeyType,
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
                      : Container(
                          color: Theme.of(context).backgroundColor,
                          child: Stack(
                            children: [
                              Padding(
                                  padding: const EdgeInsets.only(
                                      top: 6.0, bottom: 64.0),
                                  child: _keyListView()),
                              _bottomView(context)
                            ],
                          ),
                        )
                  : Container(),
            ),
          );
        },
      ),
    );
  }

  _keyListView() {
    return ListView.builder(
      itemCount: _bookKeyInfoList.length,
      itemBuilder: (context, index) {
        return Column(
          children: [
            Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: LabeledCheckbox(
                  height: 54,
                  width: MediaQuery.of(context).size.width - 8,
                  value: _bookKeyInfoList[index].isChecked,
                  title: _bookKeyInfoList[index].name,
                  titleStyle:
                      TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                  onChanged: (value) {
                    try {
                      setState(() {
                        BookKey bookKey = this._bookKeyInfoList[index];
                        bookKey.isChecked = !bookKey.isChecked;
                        if (widget.searchKeyType ==
                            SearchKeyType.bookFileFormat) {
                          if (value) {
                            _keyList.add(bookKey);
                          } else {
                            _keyList
                                .removeWhere((item) => item.id == bookKey.id);
                          }
                        } else {
                          if (value) {
                            _keyList.add(bookKey);
                          } else {
                            _keyList
                                .removeWhere((item) => item.id == bookKey.id);
                          }
                        }
                        showLog("_keyList ${_keyList.length}");
                      });
                    } catch (e) {
                      print(e);
                    }
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 60.0),
              child: Container(
                height: 1,
                color: Colors.grey.withOpacity(0.35),
              ),
            )
          ],
        );
      },
    );
  }

  _bottomView(BuildContext context) {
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
                Navigator.pop(context, _keyList);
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
