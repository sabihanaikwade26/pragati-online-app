import 'package:data_connection_checker/data_connection_checker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ulektz/core/common_providers/connectivity_service.dart';
import 'package:ulektz/core/middleware.dart';
import 'package:ulektz/core/services/api/api_helper.dart';
import 'package:ulektz/core/services/api/ulektz_apis.dart';
import 'package:ulektz/core/view_models/base_model.dart';
import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/ui/home_books/model/home_books_model.dart';
import 'package:ulektz/ui/home_books/model/videos_model.dart';
import 'package:ulektz/widgets/common.dart';

class VideosViewModel extends BaseModel {
  UlektzApis ulektzApis;
  ApiHandler apiHandler;
  List<Videos> videosList = List();
  MiddleWare middleWare = MiddleWare();
  BuildContext context;
  ConnectivityService connectivityService;
  int currentPage = 1;
  bool isLoaded = false;
  bool isEndOfThePage = false;
  var userId;
  VideosModel videosModel;
  bool userLogin = false;

  VideosViewModel({this.context, this.ulektzApis, this.apiHandler});

  getInitialVideos() async {
    try {
      connectivityService =
          ConnectivityService(context: context, isCurrent: true);
      userId = await PreferenceHelper.getString(PreferenceConst.userId);
      setState(ViewState.BUSY);
      userLogin = await PreferenceHelper.getBool(PreferenceConst.isUserLogin);
      currentPage = 1;
      isEndOfThePage = false;
      videosModel = await ulektzApis.callVideos(context, currentPage);
      videosList.clear();
      videosList = videosModel.output.result.videos;

      if (videosList != null && videosList.length > 0) {
        isLoaded = true;
      } else {
        videosList = List();
      }
      print("videosList length ${videosList.length}");
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }

  getVideosForPagination() async {
    try {
      if (Provider.of<DataConnectionStatus>(context, listen: false) ==
          DataConnectionStatus.connected) {
        currentPage = currentPage + 1;
        videosModel = await ulektzApis.callVideos(context, currentPage);
        var postList = videosModel.output.result.videos;
        if (postList != null && postList.length > 0) {
          videosList.addAll(postList);
        } else {
          isEndOfThePage = true;
        }
        print("videosList length ${videosList.length}");
        setState(ViewState.IDLE);
      } else {
        showOfflineSnackBar(context);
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
      setState(ViewState.IDLE);
    } catch (e) {
      print(e);
    }
  }
}
