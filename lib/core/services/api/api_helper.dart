import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:ulektz/core/constants/api_url_const.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/widgets/common.dart';
import 'package:xml/xml.dart' as xml;

class ApiHandler {
  var restHeader = {
    'Accept': 'application/json',
    'Authorization': '',
    'Content-type': 'application/json',
    //'Content-type': 'text/xml',
  };

  var soapHeader = {
    'Content-type': 'text/xml',
  };

  requestRestApi(BuildContext context, Map<String, dynamic> params,
      {MethodType methodType = MethodType.POST,
      String nameSpace = nameSpace,
      bool isForeground = true}) async {
    try {
      showLog(
          'REST Request: Url:$nameSpace, Body:${json.encode(params)}, headers:$restHeader}');
      var response = methodType == MethodType.POST
          ? await http.post(Uri.parse(nameSpace),
              body: json.encode(params), headers: restHeader)
          : await http.get(Uri.parse(nameSpace), headers: restHeader);
      showLog(
          'REST Response Body: STATUS => ${response.statusCode} :: BODY => ${response.body}');
      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception(response.statusCode);
      }
    } on SocketException {
      showLog('No network connection');
      if (isForeground) {
        if (context != null) {
          showOfflineSnackBar(context);
        }
      }
    }
  }

  requestSoapApi(
      BuildContext context, String methodName, Map<String, dynamic> params,
      {bool isForeground = true}) async {
    final keyValuesInXml = getXmlFromMap(methodName, params);
    try {
      showLog(
          'SOAP Request: Url:$soapNameSpace/$methodName, Body:$keyValuesInXml, headers:$soapHeader }');
      var response = await http.post(Uri.parse(soapNameSpace),
          body: keyValuesInXml, headers: soapHeader);

      showLog(
          'SOAP Response Body: STATUS => ${response.statusCode} :: BODY => ${response.body}');

      showLog(
          'SOAP Response Body: STATUS => ${response.statusCode} :: BODY => ${response.body}');
      var result = xml.parse(response.body);
      showLog("ApiHandler :: requestSoapApi() $result");
      showLog(
          "ApiHandler :: requestSoapApi() ${result.toXmlString(pretty: true, indent: '\t')}");
      final resultAsJson = result.descendants
          .where((node) => node is xml.XmlText && node.text.trim().isNotEmpty)
          .join('\n');
      if (response.statusCode == 200) {
        return resultAsJson;
      } else {
        throw Exception(response.statusCode);
      }
    } on SocketException {
      showLog('No network connection');
      if (isForeground) showSnackBar(context, content: Text("You are Offline"));
    }
  }

  getXmlFromMap(String methodName, Map<String, dynamic> map) {
    final builder = xml.XmlBuilder();
    builder.element('Envelope', nest: () {
      builder.attribute('xmlns', "http://schemas.xmlsoap.org/soap/envelope/");
      builder.element('Body', nest: () {
        builder.element('$methodName', nest: () {
          builder.attribute(
              'xmlns', "http://www.ulektz.com/soap/EdulektzWebServices");
          map.forEach((key, value) {
            builder.element('$key', nest: '$value');
          });
        });
      });
    });
    return builder.build().toString();
  }

  Future<String> uploadImage(File file, Map<String, String> map,
      OnUploadProgressCallback onUploadProgress) async {
    /* var request = http.MultipartRequest('POST', Uri.parse(nameSpace));
    request.files.add(await http.MultipartFile.fromPath('image', file.path));
    request.headers.addAll(restHeader);
    map.forEach((key, value) {
      request.fields[key] = value;
    });
    var totalLength = request.contentLength;
    var byteCount = 0;*/

    //var msStream = request.finalize();
    /*Stream<List<int>> streamUpload = msStream.transform(
      new StreamTransformer.fromHandlers(
        handleData: (data, sink) {
          sink.add(data);

          byteCount += data.length;
          showLog('ApiHandler :: uploadImage() :: $byteCount');
//          if (onUploadProgress != null) {
//            onUploadProgress(byteCount, totalByteLength);
//            // CALL STATUS CALLBACK;
//          }
        },
        handleError: (error, stack, sink) {
          throw error;
        },
        handleDone: (sink) {
          sink.close();
          // UPLOAD DONE;
        },
      ),
    );*/

    /*   var response = await request.send();
    //var msStream = request.finalize();
    //http.ByteStream(streamUpload);
    response.stream.listen((value) {
      showLog('ApiHandler :: uploadImage() :: streamdata :: $value');
    }).onDone(() async {
      final response1 = await http.Response.fromStream(response);
      showLog('ApiHandler :: uploadImage() :: ${response1.statusCode} :: ${response1.body}');
      return response1.body;
    });*/

    final request = MultipartRequest(
      'POST',
      Uri.parse(nameSpace),
      onProgress: (int bytes, int total) {
        final progress = bytes / total;
        //showLog('progress: $progress ($bytes/$total)');
        showLog('ApiHandler :: uploadImage() :: ($bytes/$total)');
        onUploadProgress(bytes, total);
      },
    );

    request.headers.addAll(restHeader);
    map.forEach((key, value) {
      request.fields[key] = value;
    });

    if (file != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'media', file.path,
          //contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    final streamedResponse = await request.send();
    final response1 = await http.Response.fromStream(streamedResponse);
    /*showLog(
        'ApiHandler :: uploadImage() :: ${response1.statusCode} :: ${response1.body}');*/
    return response1.body;
  }
}

class MultipartRequest extends http.MultipartRequest {
  MultipartRequest(
    String method,
    Uri url, {
    this.onProgress,
  }) : super(method, url);

  final void Function(int bytes, int totalBytes) onProgress;

  http.ByteStream finalize() {
    final byteStream = super.finalize();
    if (onProgress == null) return byteStream;

    final total = this.contentLength;
    int bytes = 0;

    final t = StreamTransformer.fromHandlers(
      handleData: (List<int> data, EventSink<List<int>> sink) {
        bytes += data.length;
        onProgress(bytes, total);
        sink.add(data);
      },
    );
    final stream = byteStream.transform(t);
    return http.ByteStream(stream);
  }
}

typedef void OnUploadProgressCallback(int sentBytes, int totalBytes);

enum MethodType { POST, GET }
