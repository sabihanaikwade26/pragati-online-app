import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/constants/common_const.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/services/database/db_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/ui/my_book/epub/model/api_model/epub_video_tag_response.dart';
import 'package:ulektz/ui/my_book/model/common_collection_model.dart';
import 'package:ulektz/ui/my_book/model/common_library_book_model.dart';
import 'package:ulektz/ui/my_book/view/my_publisher_book_view.dart';
import 'package:ulektz/ui/my_book/view/my_sub_book_view.dart';

class MySubBookViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;
  DataBaseHelper dataBaseHelper = DataBaseHelper();
  final methodChannel = MethodChannel(CommonConst.nativeChannelName);
  List<CommonCollection> collectionInfo = [];
  List<CommonCollection> collectionInfoBookPath = [];
  CommonBookInfo commonBookInfo;

  DataConnectionStatus dataConnectionStatus;
  List<VideoTag> videoTagUrlList = [];
  MySubBookViewModel({this.ulektzApis, this.apiHandler});

  getPersonalCollectionModel(BuildContext context, String bookType,
      PublisherBookArguments arguments) async {
    setState(ViewState.BUSY);
    PublisherBookArguments publisherBookArguments;
    publisherBookArguments = arguments;
    collectionInfo = await dataBaseHelper.getCollectionBook(
        publisherBookArguments.bookSubjectCode,
        bookType,
        publisherBookArguments.rootBookID);
    await getLibraryBook(publisherBookArguments.rootBookID);
    showLog("bookID,$publisherBookArguments.bookSubjectCode");
    showLog("message,$collectionInfo");
    setState(ViewState.IDLE);
  }

  getLibraryBook(String id) async {
    commonBookInfo = await dataBaseHelper.getLibraryBookById(id);
  }

  getLibraryCollectionModel(
      BuildContext context, String bookType, SubBookArguments arguments) async {
    setState(ViewState.BUSY);
    SubBookArguments subBookArguments;
    subBookArguments = arguments;
    collectionInfo = await dataBaseHelper.getCollectionBook(
        subBookArguments.rootBookID,
        bookType,
        subBookArguments.bookSubjectCode);
    await getLibraryBook(subBookArguments.rootBookID);
    showLog("bookID,${subBookArguments.bookSubjectCode}");
    showLog("message,$collectionInfo");
    setState(ViewState.IDLE);
  }

  setDownloadStatus(int index, String downloadStatus) {
    collectionInfo[index].bookDownloadStatus = downloadStatus;
    setState(ViewState.IDLE);
  }

  updateDownloadBookInfo(
      String bookName, String bookID, String updateExtractedPath) async {
    var data = await dataBaseHelper.updateDownloadBookStatus(
        'DOWNLOADED', bookName, bookID, updateExtractedPath);
    setState(ViewState.IDLE);
  }

  getPdfExtractPath(String bookID) async {
    collectionInfoBookPath = await dataBaseHelper.getDownloadBookPath(bookID);
    //showLog("message,${collectionInfo[5].extractBookPath}");
    setState(ViewState.IDLE);
  }

  openEpubBook(CommonCollection collectionInfo) async {
    await getPdfExtractPath(collectionInfo.bookID);
    /*libraryBean.collection_id = "6751"
    libraryBean.bookID = "27265"
    libraryBean.user_id = "192277"
    libraryBean.bookName = "Unit I  - RT21023 Basic Electronics and Devices"
    libraryBean.file_Desc = ""
    libraryBean.book_type = "ePUB"
    libraryBean.filepath = "https://s3.ap-south-1.amazonaws.com/ulektzmumbai/Content/Publisher/7958/training_material/6751/encrypt_files/yqT3pC.epub"
    libraryBean.imageThumbnailUrl = "https://s3.ap-south-1.amazonaws.com/ulektzmumbai/Content/Publisher/7958/training_material/6751/OLP57c.png"
    libraryBean.cntId = ""
    libraryBean.book_cat_name = "collection"
    libraryBean.setmContentCode("RT21023")*/

    methodChannel.invokeMethod("epub", {
      'collection_id': '${collectionInfo.contentID}',
      'bookID': '${collectionInfo.bookID}',
      'user_id': '${await UlektzApis().userId}',
      'bookName': '${collectionInfo.bookName}',
      //'file_Desc': '${collectionInfo.fileDesc}',
      'book_type': '${collectionInfo.fileType}',
      'filepath': '${collectionInfo.bookFilePath}',
      'imageThumbnailUrl': '${collectionInfo.imagePath}',
      'cntId': '',
      'book_cat_name': 'collection',
      //'content_code': '${collectionInfo.}',
      'extractedPath': '${collectionInfoBookPath[0].extractBookPath}'
    });
  }

  openPdfBook(CommonCollection collectionInfo) async {
    await getPdfExtractPath(collectionInfo.bookID);
    /*libraryBean.collection_id = "6751"
    libraryBean.bookID = "27265"
    libraryBean.user_id = "192277"
    libraryBean.bookName = "Unit I  - RT21023 Basic Electronics and Devices"
    libraryBean.file_Desc = ""
    libraryBean.book_type = "ePUB"
    libraryBean.filepath = "https://s3.ap-south-1.amazonaws.com/ulektzmumbai/Content/Publisher/7958/training_material/6751/encrypt_files/yqT3pC.epub"
    libraryBean.imageThumbnailUrl = "https://s3.ap-south-1.amazonaws.com/ulektzmumbai/Content/Publisher/7958/training_material/6751/OLP57c.png"
    libraryBean.cntId = ""
    libraryBean.book_cat_name = "collection"
    libraryBean.setmContentCode("RT21023")*/

    showLog(
        "SubBookViewModel :: openPdfBook() ${collectionInfo.fileType} :: ${collectionInfo.bookID} :: ${collectionInfo.bookName}");
    methodChannel.invokeMethod("pdf", {
      'bookID': '${collectionInfo.bookID}',
      'bookName': '${collectionInfo.bookName}',
      //'filepath': '${collectionInfo.filePath}',
      'extractedPath': '${collectionInfoBookPath[0].extractBookPath}'
    });

    /*final methodChannel = MethodChannel(CommonConst.nativeChannelName);
    methodChannel.invokeMethod("epub", {
      'collection_id': '${collectionInfo.id}',
      'bookID': '${collectionInfo.id}',
      'user_id': '${await UlektzApis().userId}',
      'bookName': '${collectionInfo.name}',
      'file_Desc': '${collectionInfo.fileDesc}',
      'book_type': '${collectionInfo.fileType}',
      'filepath': '${collectionInfo.filePath}',
      'imageThumbnailUrl': '${collectionInfo.imagePath}',
      'cntId': '',
      'book_cat_name': 'collection',
      'content_code': '${collectionInfo.subjectCode}',
      'extractedPath': '${collectionInfo.extractBookPath}'
    });*/
  }

  Future<int> getLastReadPage(String bookId) async {
    return await dataBaseHelper.getLastReadBookPageNumber(bookId);
  }

  Future<String> getTotalPageCountForFreeFlow(String bookId) async {
    return await dataBaseHelper.getTotalPageCountForFreeFlow(bookId);
  }

  Future<List<VideoTag>> getVideoTagDetails(
      BuildContext context, String contentId) async {
    dataConnectionStatus =
        Provider.of<DataConnectionStatus>(context, listen: false);
    List<VideoTag> videoTagList =
        await dataBaseHelper.getVideoTagBook(contentId);
    showLog('libraryBook===>>>>${videoTagList.length}');

    if (videoTagList.isEmpty) {
      if (dataConnectionStatus == DataConnectionStatus.connected) {
        var response =
            (await ulektzApis.callEpubVideoTagDetails(context, contentId));
        if (response.output.status.toLowerCase() == 'success') {
          videoTagUrlList = response.output.oer;
          for (VideoTag videoTag in videoTagUrlList) {
            showLog('CollectionData,$videoTag');
            await dataBaseHelper.insertVideoTagBook(VideoTag(
              id: videoTag.id,
              subjectCode: videoTag.subjectCode,
              cntId: videoTag.cntId,
              fileName: videoTag.fileName,
              topicId: videoTag.topicId,
              title: videoTag.title,
              urlLink: videoTag.urlLink,
              imageUrl: videoTag.imageUrl,
            ));
          }
          return response.output.oer;
        } else {
          return videoTagList;
        }
      } else {
        showLog('libraryBook===>>>>${videoTagList.length}');
        return videoTagList;
      }
    } else {
      showLog('libraryBook===>>>>${videoTagList.length}');
      return videoTagList;
    }
  }

  Future<List<VideoTag>> getVideoTag(
      BuildContext context, String contentId) async {
    {
      List<VideoTag> videoTagList =
          await dataBaseHelper.getVideoTagBook(contentId);
      return videoTagList;
    }
  }
}
