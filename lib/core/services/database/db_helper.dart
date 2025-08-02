import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/my_book/epub/model/api_model/epub_video_tag_response.dart';
import 'package:ulektz/ui/my_book/epub/model/database_model/bookmark_table.dart';
import 'package:ulektz/ui/my_book/epub/model/database_model/highlight_table.dart';
import 'package:ulektz/ui/my_book/epub/view/epub_view.dart';
import 'package:ulektz/ui/my_book/model/common_collection_model.dart';
import 'package:ulektz/ui/my_book/model/common_library_book_model.dart';

import 'db_statics.dart';

class DataBaseHelper {
  static DataBaseHelper _dataBaseHelper;
  static DbStatics _dbStatics;

  DataBaseHelper._createInstance();

  static Database _database;

  factory DataBaseHelper() {
    if (_dataBaseHelper == null) {
      _dataBaseHelper = DataBaseHelper._createInstance();
    }
    return _dataBaseHelper;
  }

  get dbStatics {
    if (_dbStatics == null) {
      _dbStatics = DbStatics();
    }
  }

  Future<Database> get database async {
    if (_database == null) {
      _database = await _initializeDatabase();
    }
    return _database;
  }

  Future<Database> _initializeDatabase() async {
    String directoryPath = join(await getDatabasesPath(), 'connect.db');
    var bookDataBase = openDatabase(directoryPath,
        version: 2, onCreate: _createTable, onUpgrade: _upgradeTable);
    return bookDataBase;
  }

  void _createTable(Database db, int newVersion) async {
    await db.execute(DbStatics.createCollectionBooksTable);
    await db.execute(DbStatics.createLibraryBookTable);
    await db.execute(DbStatics.createHighLightTable);
    await db.execute(DbStatics.createAssessmentInfoTable);
    await db.execute(DbStatics.createTotalPageCountTable);
    await db.execute(DbStatics.createLastReadDetailsTable);
    await db.execute(DbStatics.createAddNoteTable);
    await db.execute(DbStatics.createBookMarkTable);
    await db.execute(DbStatics.createRecentlyReadBookTable);
    await db.execute(DbStatics.createExternalLinksTable);
    await db.execute(DbStatics.createBookMarkPageTable);
    await db.execute(DbStatics.createLastReadBookTable);
    await db.execute(DbStatics.createVideoTagTable);
  }

  void _upgradeTable(Database db, int newVersion, int oldVersion) async {
    if (newVersion > oldVersion) {}
  }

  Future<CommonCollection> insertCollectionBook(
      CommonCollection collection) async {
    Database database = await this.database;
    var result = await database.insert(
        DbStatics.tableCollection, collection.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    showLog('INSERT DATA$result');
    return collection;
  }

  Future<String> getDownloadStatusOfBook(String bookId) async {
    final Database database = await this.database;
    var maps = (await database.query(DbStatics.tableCollection,
        columns: [DbStatics.colBookDownloadStatus],
        where: '${DbStatics.colBookID} = ?',
        whereArgs: ['$bookId']));
    showLog(
        "DataBaseHelper :: getDownloadStatusOfBook() :: ${json.encode(maps)}");
    if (maps.isEmpty) {
      return "NOT_YET_DOWNLOAD";
    }
    return maps[0][DbStatics.colBookDownloadStatus];
  }

  Future<CommonBookInfo> insertLibraryBook(CommonBookInfo bookInfo) async {
    Database database = await this.database;
    var result =
        await database.insert(DbStatics.tableLibrary, bookInfo.toJson());
    showLog('INSERT DATA $result');
    return bookInfo;
  }

  Future<List<CommonBookInfo>> getLibraryBook() async {
    final Database database = await this.database;
    final maps = await database.query(DbStatics.selectFromLibraryBookTable,
        orderBy: '${DbStatics.libraryBookName} ASC',
        groupBy: '${DbStatics.libraryBookName}');
    List<CommonBookInfo> list = maps.isNotEmpty
        ? maps.map((e) => CommonBookInfo.fromJson(e)).toList()
        : [];
    return list;
  }

  Future<CommonBookInfo> getLibraryBookById(String id) async {
    final Database database = await this.database;
    final maps = await database.query(DbStatics.selectFromLibraryBookTable,
        where: '${DbStatics.libraryBookID} = ?', whereArgs: [id]);
    CommonBookInfo commonBookInfo =
        maps.isNotEmpty ? CommonBookInfo.fromJson(maps.first) : null;
    return commonBookInfo;
  }

  Future<List<CommonCollection>> getCollectionBook(
      String bookId, String bookType, String rootBookID) async {
    final Database database = await this.database;
    showLog('INSERT DATA$bookId');
    final maps = await database.query(DbStatics.selectFromCollectionBookTable,
        columns: DbStatics.columns,
        groupBy: '${DbStatics.colBookID}',
        where: '${DbStatics.whereClause}',
        whereArgs: ['$rootBookID']);
    List<CommonCollection> list = maps.isNotEmpty
        ? maps.map((e) => CommonCollection.fromJson(e)).toList()
        : [];
    return list;
  }

  Future<VideoTag> insertVideoTagBook(VideoTag videoTag) async {
    Database database = await this.database;
    var result = await database.insert(
        DbStatics.getVideoTagTable, videoTag.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    showLog('INSERT DATA$result');
    return videoTag;
  }

  Future<List<VideoTag>> getVideoTagBook(String bookId) async {
    showLog("ID$bookId");

    final Database database = await this.database;
    showLog('INSERT DATA$bookId');
    final maps = await database.query(DbStatics.getVideoTagTable,
        columns: DbStatics.columnForVideoTag,
        where: '${DbStatics.videoTagContentID} = ?',
        whereArgs: ['$bookId']);
    List<VideoTag> list =
        maps.isNotEmpty ? maps.map((e) => VideoTag.fromJson(e)).toList() : [];
    return list;
  }

  Future<List<String>> getAllDownloadedBooks() async {
    final Database database = await this.database;
    final maps = await database.query(DbStatics.selectFromCollectionBookTable,
        columns: [DbStatics.colBookID],
        where: '${DbStatics.colBookDownloadStatus} = ?',
        whereArgs: ['DOWNLOADED']);
    List<String> list = maps.isNotEmpty
        ? maps.map((e) => e['${DbStatics.colBookID}'] as String).toList()
        : [];
    return list;
  }

  Future<int> updateDownloadBookStatus(String bookDownloadStatus,
      String bookName, String bookID, String updateExtractedPath) async {
    Database database = await this.database;
    Map<String, dynamic> rowUpdate = {
      DbStatics.colBookDownloadStatus: '$bookDownloadStatus',
      DbStatics.colExtractPath: '$updateExtractedPath',
    };
    showLog('INSERT DATA updateDownloadBookStatus() :: $rowUpdate');
    var result = await database.update(DbStatics.tableCollection, rowUpdate,
        where: '${DbStatics.whereClauseForUpdate}',
        whereArgs: ['$bookID', '$bookName']);
    showLog('INSERT DATA$result');
    return result;
  }

  Future<List<CommonCollection>> getDownloadBookPath(String bookID) async {
    final Database database = await this.database;
    showLog('INSERT DATA$bookID');
    final maps = await database.query(DbStatics.selectFromCollectionBookTable,
        columns: DbStatics.columns,
        where: '${DbStatics.whereClauseForGetPath}',
        whereArgs: ['$bookID']);
    List<CommonCollection> list = maps.isNotEmpty
        ? maps.map((e) => CommonCollection.fromJson(e)).toList()
        : [];
    return list;
  }

  Future<String> getExtractedBookPath(String bookID) async {
    final Database database = await this.database;
    showLog('INSERT DATA$bookID');
    var maps = (await database.query(DbStatics.tableCollection,
        columns: [DbStatics.colExtractPath],
        where: '${DbStatics.colBookID} = ?',
        whereArgs: ['$bookID']));
    showLog('INSERT DATA :: getExtractedBookPath() => $maps');
    if (maps.isEmpty) {
      return null;
    }
    return maps[0][DbStatics.colExtractPath];
  }

  Future<int> getLastReadBookPageNumber(String bookID) async {
    final Database database = await this.database;
    var maps = (await database.query(DbStatics.tableLastReadBook,
        columns: [DbStatics.lastReadBookPageNumber],
        where: '${DbStatics.lastReadBookId} = ?',
        whereArgs: ['$bookID']));
    showLog(
        'DatabaseHelper :: getLastReadBookPageNumber() :: ${json.encode(maps)}');
    if (maps.isEmpty) return 1;
    return maps[0][DbStatics.lastReadBookPageNumber];
  }

  Future<String> getTotalPageCountForFreeFlow(String bookID) async {
    final Database database = await this.database;
    var maps = (await database.query(DbStatics.tableLastReadBook,
        columns: [DbStatics.lastReadBookTotalPageCountForFreeFlow],
        where: '${DbStatics.lastReadBookId} = ?',
        whereArgs: ['$bookID']));
    showLog(
        'DatabaseHelper :: getLastReadBookPageNumber() :: ${json.encode(maps)}');
    if (maps.isEmpty) return '';
    return maps[0][DbStatics.lastReadBookTotalPageCountForFreeFlow];
  }

  Future<int> getHighestReadBookPageNumber(String bookID) async {
    var maps = await (await database).query(DbStatics.tableLastReadBook,
        columns: [DbStatics.lastReadBookHighestReadBookPageNumber],
        where: '${DbStatics.lastReadBookId} = ?',
        whereArgs: ['$bookID']);
    if (maps.isEmpty) return 1;
    return maps[0][DbStatics.lastReadBookHighestReadBookPageNumber];
  }

  getTotalPageNumberOfBook(String bookID) async {
    final Database database = await this.database;
    List<Map<String, dynamic>> maps = (await database.query(
        DbStatics.tableTotalPageCount,
        columns: [DbStatics.totalPageCountTotalPageCount],
        where: '${DbStatics.totalPageCountBookId} = ?',
        whereArgs: ['$bookID']));
    return maps[0][DbStatics.totalPageCountTotalPageCount];
  }

  Future<List<HighlightTable>> getHighlightAndNotesDetails(
      String bookId, int chapterId) async {
    final maps = await (await database).query(DbStatics.tableHighLight,
        //columns: DbStatics.columns,
        where:
            '${DbStatics.highLightBookId} = ? AND ${DbStatics.highLightChapterId} = ?',
        whereArgs: [bookId, chapterId]);
    List<HighlightTable> list = maps.isNotEmpty
        ? maps.map((e) => HighlightTable.fromMap(e)).toList()
        : [];
    return list;
  }

  Future<List<HighlightTable>> getNotesDetails(String bookId) async {
    final maps = await (await database).query(DbStatics.tableHighLight,
        //columns: DbStatics.columns,
        where:
            '${DbStatics.highLightBookId} = ? AND ${DbStatics.highLightType} = ?',
        whereArgs: [bookId, HighlightType.Notes.name]);
    List<HighlightTable> list = maps.isNotEmpty
        ? maps.map((e) => HighlightTable.fromMap(e)).toList()
        : [];
    return list;
  }

  Future<List<HighlightTable>> getHighlightDetails(String bookId) async {
    final maps = await (await database).query(DbStatics.tableHighLight,
        //columns: DbStatics.columns,
        where:
            '${DbStatics.highLightBookId} = ? AND ${DbStatics.highLightType} = ?',
        whereArgs: [bookId, HighlightType.Highlight.name]);
    List<HighlightTable> list = maps.isNotEmpty
        ? maps.map((e) => HighlightTable.fromMap(e)).toList()
        : [];
    return list;
  }

  Future updateNoteTitle(
      int highlightId, String noteTitle, String colorCode) async {
    Map<String, dynamic> values = {
      DbStatics.highLightNoteText: noteTitle,
      DbStatics.highLightColorCode: colorCode
    };
    await (await database).update(DbStatics.tableHighLight, values,
        where: '${DbStatics.highLightId} = ?', whereArgs: [highlightId]);
  }

  Future deleteNote(int highlightId) async {
    await (await database).delete(DbStatics.tableHighLight,
        where: '${DbStatics.highLightId} = ?', whereArgs: [highlightId]);
  }

  Future deleteHighlightOrNote(int highlightId) async {
    await (await database).delete(DbStatics.tableHighLight,
        where: '${DbStatics.highLightId} = ?', whereArgs: [highlightId]);
  }

  Future deleteBookmark(int bookId, int pageNumber) async {
    await (await database).delete(DbStatics.tableBookMarkPage,
        where:
            '${DbStatics.bookMarkPageBookId} = ? AND ${DbStatics.bookMarkPagePageNumber} = ?',
        whereArgs: [bookId, pageNumber]);
  }

  Future<List<BookmarkTable>> getBookmarkDetails(int bookId) async {
    final maps = await (await database).query(DbStatics.tableBookMarkPage,
        //columns: DbStatics.columns,
        where: '${DbStatics.bookMarkPageBookId} = ?',
        whereArgs: [bookId]);
    List<BookmarkTable> list = maps.isNotEmpty
        ? maps.map((e) => BookmarkTable.fromMap(e)).toList()
        : [];
    return list;
  }

  getLastlyInsertedPrimaryKeyFromHighlight(
      int startPosition, int endPosition, int chapterId) async {
    final Database database = await this.database;
    List<Map<String, dynamic>> maps = (await database.query(
        DbStatics.tableHighLight,
        columns: [DbStatics.highLightId],
        where:
            '${DbStatics.highLightStartPos} = ? AND ${DbStatics.highLightEndPos} = ? AND ${DbStatics.highLightChapterId} = ?',
        whereArgs: ['$startPosition', '$endPosition', '$chapterId']));
    return maps[0][DbStatics.highLightId];
  }

  Future insert(String tableName, Map<String, dynamic> map) async {
    showLog('DbHelper :: INSERT :: TABLE => $tableName :: VALUES => $map');
    (await database)
        .insert(tableName, map, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> cleanDatabase() async {
    try {
      final db = await database;
      await db.transaction((txn) async {
        var batch = txn.batch();
        batch.delete(DbStatics.tableLibrary);
        batch.delete(DbStatics.tableCollection);
        batch.delete(DbStatics.tableHighLight);
        batch.delete(DbStatics.tableAssessmentInfo);
        batch.delete(DbStatics.tableTotalPageCount);
        batch.delete(DbStatics.tableLastRedDetails);
        batch.delete(DbStatics.tableLastReadBook);
        batch.delete(DbStatics.tableAddNote);
        batch.delete(DbStatics.tableBookMark);
        batch.delete(DbStatics.tableBookMarkPage);
        batch.delete(DbStatics.tableRecentlyReadBook);
        batch.delete(DbStatics.getVideoTagTable);
        await batch.commit();
      });
    } catch (error) {
      throw Exception('DbBase.cleanDatabase: ' + error.toString());
    }
  }

  Future deleteMyBook() async {
    try {
      await (await database).delete(DbStatics.tableCollection);
      await (await database).delete(DbStatics.tableCollection);
      await (await database).delete(DbStatics.tableHighLight);
      await (await database).delete(DbStatics.tableAssessmentInfo);
      await (await database).delete(DbStatics.tableTotalPageCount);
      await (await database).delete(DbStatics.tableLastRedDetails);
      await (await database).delete(DbStatics.tableLastReadBook);
      await (await database).delete(DbStatics.tableAddNote);
      await (await database).delete(DbStatics.tableBookMark);
      await (await database).delete(DbStatics.tableBookMarkPage);
      await (await database).delete(DbStatics.tableRecentlyReadBook);
      await (await database).delete(DbStatics.getVideoTagTable);
    } catch (e) {
      print(e);
    }
  }
}
