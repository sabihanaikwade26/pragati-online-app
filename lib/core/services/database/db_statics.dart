class DbStatics {
  /*~~~~~~~~~~~~~~~~~~~~~~ common Database Field~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String dbName = "connect.db";
  static const int dbVersion = 1;
  static const _createTable = 'CREATE TABLE IF NOT EXISTS';
  static const _integer = 'INTEGER';
  static const _integerAutoIncrement = 'INTEGER PRIMARY KEY AUTOINCREMENT';
  static const _text = 'TEXT';
  static const _primaryKey = 'PRIMARY KEY';

  /*~~~~~~~~~~~~~~~~~~~~~~ collections_books ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static final String tableCollection = "collections_books";
  static const String colBookID = "id";
  static const String bookInfoBookID = "content_code";
  static const String colBookName = "name";
  static const String colBookThumbnailUrl = "image_path";
  static const String colBookStatus = "status";
  static const String colInstitutionName = "institutionName";
  static const String colFilePath = "file_path";
  static const String colBookDiffer = "book_differ";
  static const String colBookFileType = "file_type";
  static const String colBookType = "book_type";
  static const String colBookDownloadStatus = "download_status";
  static const String colExtractPath = "book_extract_path";
  static const String colBookAuthorName = "author_name";
  static const String colEncryptionType = "encryption";

  static String createCollectionBooksTable =
      '$_createTable $tableCollection ($colBookID $_text $_primaryKey,$bookInfoBookID $_text,$colBookName $_text,'
      '$colBookThumbnailUrl $_text,$colBookStatus $_integer,$colInstitutionName $_text,'
      '$colFilePath $_text,$colBookDiffer $_text ,$colBookFileType $_text,$colBookType $_text,$colBookDownloadStatus $_text,'
      '$colExtractPath $_text,$colBookAuthorName $_text,$colEncryptionType $_text)';

  static String selectFromCollectionBookTable = '$tableCollection';
  static String whereClause = '$bookInfoBookID = ?';
  static String whereClauseForGetPath = '$colBookID = ?';
  static String whereClauseForUpdate =
      '$colBookID = ? AND ' + '$colBookName = ?';

  static List<String> columns = [
    'id',
    'content_code',
    'name',
    'image_path',
    'status',
    'institutionName',
    'file_path',
    'book_differ',
    'file_type',
    'book_type',
    'download_status',
    'book_extract_path',
    'author_name',
    'encryption'
  ];

  static List<String> columnForVideoTag = [
    'id',
    'subject_code',
    'cntId',
    'file_name',
    'topic_id',
    'title',
    'url_link',
    'image_url'
  ];

  /*~~~~~~~~~~~~~~~~~~~~~~ library_books ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableLibrary = "library_books";
  static const String libraryBookID = "id";
  static const String libraryContentCode = "content_code";
  static const String libraryBookName = "name";
  static const String libraryBookThumbnailUrl = "image_path";
  static const String libraryExpiryStatus = "expiry_status";
  static const String libraryInstitutionName = "institutionName";
  static const String libraryBookDiffer = "book_differ";
  static const String libraryAuthorName = "author_name";
  static const String libraryBookType = "book_type";
  static const String librarySetBookLibraryType = "setBookLibraryType";
  static const String librarySetBookCategoryCount = "setBookCategoryCount";
  static const String libraryBookFileType = "file_type";
  static const String libraryExpiresMsg = "expiresMsg";
  static const String libraryLifetimeValidity = "lifetimeValidity";
  static const String libraryBuyAgain = "buyAgain";
  static const String libraryBookId = "bookId";

  static String createLibraryBookTable =
      '$_createTable $tableLibrary ($libraryBookID $_text,$libraryContentCode $_text,'
      '$libraryBookName $_text,$libraryBookThumbnailUrl $_text,$libraryExpiryStatus $_integer,'
      '$libraryInstitutionName $_text, $libraryBookDiffer $_text,$libraryAuthorName $_text,$libraryBookType $_text,'
      '$librarySetBookLibraryType $_text, $librarySetBookCategoryCount $_integer,$libraryBookFileType $_text,$libraryExpiresMsg $_text,$libraryLifetimeValidity $_text,$libraryBuyAgain $_text,$libraryBookId $_text)';

  static String selectFromLibraryBookTable = '$tableLibrary';

  /*~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Table Highlight ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableHighLight = "highlight";
  static const String highLightId = "highlight_id";
  static const String highLightChapterId = "chapter_id";
  static const String highLightStartPos = "start_pos";
  static const String highLightEndPos = "end_pos";
  static const String highLightSelectedText = "selected_text";
  static const String highLightBookId = "book_id";
  static const String highLightTimeStamp = "timestamp";
  static const String highLightType = "type";
  static const String highLightNoteText = "note_text";
  static const String highLightSyncId = "sync_id";
  static const String highLightColorCode = "color_code";
  static const String highLightMediaType = "media_type";
  static const String highLightMediaId = "media_id";
  static const String highLightMediaUrl = "media_url";
  static const String highLightPageNo = "page_no";

  static const String createHighLightTable = '$_createTable $tableHighLight ('
      '$highLightId $_integerAutoIncrement,'
      '$highLightChapterId $_integer,'
      '$highLightStartPos $_integer,'
      '$highLightEndPos $_integer,'
      '$highLightSelectedText $_text,'
      '$highLightBookId $_text,'
      '$highLightTimeStamp $_text,'
      '$highLightType $_text,'
      '$highLightNoteText $_text,'
      '$highLightSyncId $_text,'
      '$highLightColorCode $_text,'
      '$highLightMediaType $_text,'
      '$highLightMediaId $_text,'
      '$highLightMediaUrl $_text,'
      '$highLightPageNo $_text)';

  /*~~~~~~~~~~~~~~~~~~~~~~~~~~ Table Assessment Info ~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableAssessmentInfo = "assessment_info";
  static const String assessmentInfoUserId = "user_id";
  static const String assessmentInfoId = "assess_id";
  static const String assessmentInfoName = "a_name";
  static const String assessmentInfoDuration = "a_duration";
  static const String assessmentInfoPath = "a_path";
  static const String assessmentInfoStartDate = "a_start_date";
  static const String assessmentInfoEndDate = "a_end_date";
  static const String assessmentInfoNumberOfQuestions = "a_no_of_question";
  static const String assessmentInfoStatus = "a_status";
  static const String assessmentInfoTotalCorrect = "a_correct";
  static const String assessmentInfoTotalWrong = "a_wrong";
  static const String assessmentInfoTotalSpend = "a_spend";
  static const String assessmentInfoTotalTime = "a_total_time";
  static const String assessmentInfoTotalMarks = "a_marks";
  static const String assessmentInfoMarksObtained = "a_marks_obtained";
  static const String assessmentInfoTotalQuestion = "a_total_question";
  static const String assessmentInfoTotalAnswered = "a_total_answered";
  static const String assessmentInfoCourseId = "course_id";
  static const String assessmentInfoUploadedStatus = "upload_status";
  static const String assessmentInfoPercentage = "percentage";
  static const String assessmentInfoOverallPer = "overall_per";
  static const String assessmentInfoAttended = "attended_count";
  static const String assessmentInfoNotAttended = "notattended_count";
  static const String assessmentInfoAssessmentType = "assessment_type";
  static const String assessmentInfoAssessmentToc = "assessment_toc";
  static const String assessmentInfoAssessAssignType = "assign_type";
  static const String assessmentInfoClassId = "class_id";

  static const String createAssessmentInfoTable =
      '$_createTable $tableAssessmentInfo ('
      '$assessmentInfoUserId $_text,'
      '$assessmentInfoId $_text, '
      '$assessmentInfoName $_text, '
      '$assessmentInfoDuration $_text, '
      '$assessmentInfoPath $_text, '
      '$assessmentInfoStartDate $_text, '
      '$assessmentInfoEndDate $_text, '
      '$assessmentInfoNumberOfQuestions $_text, '
      '$assessmentInfoStatus $_text, '
      '$assessmentInfoTotalCorrect $_text, '
      '$assessmentInfoTotalWrong $_text, '
      '$assessmentInfoTotalSpend $_text, '
      '$assessmentInfoTotalTime $_text, '
      '$assessmentInfoTotalMarks $_text, '
      '$assessmentInfoMarksObtained $_text, '
      '$assessmentInfoTotalQuestion $_text, '
      '$assessmentInfoTotalAnswered $_text, '
      '$assessmentInfoCourseId $_text, '
      '$assessmentInfoPercentage $_text, '
      '$assessmentInfoOverallPer $_text, '
      '$assessmentInfoAttended $_text, '
      '$assessmentInfoNotAttended $_text, '
      '$assessmentInfoAssessmentType $_text, '
      '$assessmentInfoAssessmentToc $_text, '
      '$assessmentInfoAssessAssignType $_text, '
      '$assessmentInfoClassId $_text, '
      '$assessmentInfoUploadedStatus $_text)';

  /*~~~~~~~~~~~~~~~~~~~~~~~~~ Table Total Page Count ~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableTotalPageCount = "totalpagecount";
  static const String totalPageCountBookId = "book_id";
  static const String totalPageCountChapterPageCount = "chapter_page_count";
  static const String totalPageCountTotalPageCount = "total_page_count";
  static const String totalPageCountOrientation = "orientation";

  static const String createTotalPageCountTable =
      '$_createTable $tableTotalPageCount ('
      '$totalPageCountBookId $_text $_primaryKey,'
      '$totalPageCountChapterPageCount $_text,'
      '$totalPageCountTotalPageCount $_integer,'
      '$totalPageCountOrientation  $_text)';

  /*~~~~~~~~~~~~~~~~~~~~~~ Table Last Read Book Details ~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableLastRedDetails = "lastredbookDetails";
  static const String lastReadFileId = "file_id";
  static const String lastReadFileName = "file_name";
  static const String lastReadUserId = "user_id";
  static const String lastReadOrientation = "filetype";
  static const String lastReadChapterIndex = "chapter_index";
  static const String lastReadPageNumber = "page_no";
  static const String lastReadHighestReadBookPageNumber = "highest_page_number";
  static const String lastReadDateTime = "date_time";

  static const String createLastReadDetailsTable =
      '$_createTable  $tableLastRedDetails ('
      '$lastReadFileId $_text $_primaryKey,'
      '$lastReadFileName $_text, '
      '$lastReadUserId $_text, '
      '$lastReadOrientation $_text, '
      '$lastReadChapterIndex $_integer, '
      '$lastReadPageNumber $_integer, '
      '$lastReadHighestReadBookPageNumber $_integer, '
      '$lastReadDateTime $_text)';

  static const String tableLastReadBook = "lastreadbook";
  static const String lastReadBookId = "id";
  static const String lastReadBookName = "name";
  static const String lastReadBookUserId = "user_id";
  static const String lastReadBookOrientation = "orientation";
  static const String lastReadBookChapterId = "chapter_id";
  static const String lastReadBookPageNumber = "page_number";
  static const String lastReadBookHighestReadBookPageNumber =
      "highest_read_page_number";
  static const String lastReadBookTotalPageNumber = 'total_page_number';
  static const String lastReadBookTotalPageCountForFreeFlow =
      'total_page_count_for_free_flow';
  static const String lastReadBookDateTime = "date_time";

  static const String createLastReadBookTable =
      '$_createTable  $tableLastReadBook ('
      '$lastReadBookId $_integer $_primaryKey,'
      '$lastReadBookName $_text, '
      '$lastReadBookUserId $_text, '
      '$lastReadBookOrientation $_text, '
      '$lastReadBookChapterId $_integer, '
      '$lastReadBookPageNumber $_integer, '
      '$lastReadBookHighestReadBookPageNumber $_integer, '
      '$lastReadBookTotalPageNumber $_integer, '
      '$lastReadBookTotalPageCountForFreeFlow $_text, '
      '$lastReadBookDateTime $_text)';

  /*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Table Add Note ~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableAddNote = "addnote";
  static const String addNoteId = "addnote_id";
  static const String addNoteBookId = "book_id";
  static const String addNoteChapterId = "chapter_id";
  static const String addNotePageNumber = "page_number";
  static const String addNoteBookTitle = "book_title";
  static const String addNoteDateTime = "date_time";
  static const String addNoteTotalPage = "total_page";
  static const String addNoteAddNote = "add_note";
  static const String addNoteChapterTitle = "chapter_title";

  static const String createAddNoteTable = '$_createTable $tableAddNote ('
      '$addNoteId $_integer, '
      '$addNoteBookId $_text, '
      '$addNoteChapterId $_integer, '
      '$addNotePageNumber $_integer, '
      '$addNoteBookTitle $_text, '
      '$addNoteDateTime $_text, '
      '$addNoteTotalPage $_integer, '
      '$addNoteAddNote $_text, '
      '$addNoteChapterTitle $_text)';

  /*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ Table Book Mark ~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableBookMark = "bookmark";
  static const String bookMarkBookId = "book_id";
  static const String bookMarkChapterId = "chapter_id";
  static const String bookMarkPageNumber = "page_number";
  static const String bookMarkBookTitle = "book_title";
  static const String bookMarkDateTime = "date_time";
  static const String bookMarkTotalPage = "total_page";
  static const String bookMarkChapterTitle = "chapter_title";

  static const String createBookMarkTable = '$_createTable $tableBookMark ('
      '$bookMarkBookId $_text, '
      '$bookMarkChapterId $_integer, '
      '$bookMarkPageNumber $_integer, '
      '$bookMarkBookTitle $_text, '
      '$bookMarkDateTime $_text, '
      '$bookMarkTotalPage $_integer, '
      '$bookMarkChapterTitle $_text)';

  static const String tableBookMarkPage = "bookmarkPage";
  static const String bookMarkPageChapterId = "chapter_id";
  static const String bookMarkPageBookId = "book_id";
  static const String bookMarkPagePageNumber = "page_number";
  static const String bookMarkPageDateTime = "date_time";
  static const String bookMarkPageChapterTitle = "chapter_title";

  static const String createBookMarkPageTable =
      '$_createTable $tableBookMarkPage ('
      '$bookMarkPageChapterId $_integer $_primaryKey, '
      '$bookMarkPageBookId $_integer, '
      '$bookMarkPagePageNumber $_integer, '
      '$bookMarkPageDateTime $_text, '
      '$bookMarkPageChapterTitle $_text)';

  /*~~~~~~~~~~~~~~~~~~~~~~~~ Table Recently Read Book ~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableRecentlyReadBook = "RecentlyReadBook";
  static const String recentlyReadBookFileName = "file_Name";
  static const String recentlyReadBookFileType = "file_Type";
  static const String recentlyReadBookReadDate = "read_Date";

  static const String createRecentlyReadBookTable =
      '$_createTable $tableRecentlyReadBook ('
      '$recentlyReadBookFileName TEXT, '
      '$recentlyReadBookFileType TEXT, '
      '$recentlyReadBookReadDate TEXT)';

  /*~~~~~~~~~~~~~~~~~~~~~~~~~ Table External Links ~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String tableExternalLinks = "External_Links";
  static const String externalLinksBookId = "book_id";
  static const String externalLinksLinkId = "quest_id";
  static const String externalLinksVersId = "vers_id";
  static const String externalLinksTitle = "ques_type";
  static const String externalLinksSource = "imp_question";
  static const String externalLinksLink = "ext_link";

  static const String createExternalLinksTable =
      '$_createTable $tableRecentlyReadBook ('
      '$externalLinksBookId TEXT, '
      '$externalLinksLinkId TEXT, '
      '$externalLinksVersId TEXT, '
      '$externalLinksTitle TEXT, '
      '$externalLinksSource TEXT, '
      '$externalLinksLink TEXT)';

/*~~~~~~~~~~~~~~~~~~~~~~~~~ Table VideoTag Links ~~~~~~~~~~~~~~~~~~~~~~~~~~~~*/

  static const String getVideoTagTable = "Get_Video_Tag_Table";
  static const String videoTagID = "id";
  static const String videoTagSubjectCode = "subject_code";
  static const String videoTagContentID = "cntId";
  static const String videoTagFileName = "file_name";
  static const String videoTagTopicID = "topic_id";
  static const String videoTagTitle = "title";
  static const String videoTagUrlLink = "url_link";
  static const String videoTagImageUrl = "image_url";

  static const String createVideoTagTable = '$_createTable $getVideoTagTable ('
      '$videoTagID TEXT, '
      '$videoTagSubjectCode TEXT, '
      '$videoTagContentID TEXT, '
      '$videoTagFileName TEXT, '
      '$videoTagTopicID TEXT, '
      '$videoTagTitle TEXT, '
      '$videoTagUrlLink TEXT, '
      '$videoTagImageUrl TEXT)';
}
