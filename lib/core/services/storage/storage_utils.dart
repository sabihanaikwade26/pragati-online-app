import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:ulektz/core/constants/storage_const.dart';

class StorageUtils {
  Future<String> get _localPath async => (Platform.isIOS
          ? await getApplicationDocumentsDirectory()
          : await getExternalStorageDirectory())
      .path;

  Future<String> readLocalFiles(String fileName) async {
    final path = await _localPath;
    if (await File('$path/$fileName').exists()) {
      return File('$path/$fileName').readAsString();
    } else {
      return "";
    }
  }

  Future writeLocalFiles(String fileName, String contents) async {
    final path = await _localPath;
    if (!(await File('$path/$fileName').exists())) {
      await File('$path/$fileName').create(recursive: true);
    }
    await File('$path/$fileName').writeAsString(contents);
  }

  Future<File> getAppStorage() async {
    final path = await _localPath;
    return File('$path');
  }

  Future<File> getFile(String fileName) async {
    final path = await _localPath;
    if (!(await File('$path/$fileName').exists())) {
      await File('$path/$fileName').create(recursive: true);
    }
    return File('$path/$fileName');
  }

  Future deleteAllFolderBeforeLogin() async {
    try {
      final path = await _localPath;
      var recommendationsFolder =
          Directory(File('$path/${StorageConst.recommendationsFolder}').path);
      if (await recommendationsFolder.exists()) {
        recommendationsFolder.deleteSync(recursive: true);
      }
      var certificateFolder =
          Directory(File('$path/${StorageConst.certificateFolder}').path);
      if (await certificateFolder.exists()) {
        certificateFolder.deleteSync(recursive: true);
      }
      var uLektzBookFolder =
          Directory(File('$path/${StorageConst.uLektzBookFolder}').path);
      if (await uLektzBookFolder.exists()) {
        uLektzBookFolder.deleteSync(recursive: true);
      }
    } catch (e) {
      print("deleteAllFolderBeforeLogin Error ${e.toString()}");
    }
  }
}
