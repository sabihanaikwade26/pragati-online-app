


class CommonBookInfo
{
  CommonBookInfo(
      {
        this.id,
        this.contentCode,
        this.name,
        this.imagePath,
        this.expiryStatus,
        this.institutionName,
        this.bookDiff,
        this.authorName,
        this.bookType,
        this.setBookLibraryType,
        this.setBookCategoryCount,
        this.fileType,
        this.expiresMsg,
        this.lifetimeValidity,
        this.buyAgain,
        this.bookId,
      });

  String id;
  String contentCode;
  String name;
  String imagePath;
  int expiryStatus;
  String institutionName;
  String bookDiff;
  String authorName;
  String bookType;
  String setBookLibraryType;
  int setBookCategoryCount;
  String fileType;
  String expiresMsg;
  String lifetimeValidity;
  String buyAgain;
  String bookId;

  factory CommonBookInfo.fromJson(Map<String, dynamic> json) => CommonBookInfo(
    id: json["id"],
    contentCode: json["content_code"],
    name: json["name"],
    imagePath: json["image_path"],
    expiryStatus: json["expiry_status"],
    institutionName: json["institutionName"] == null ? null : json["institutionName"],
    bookDiff: json["book_differ"],
    authorName: json["author_name"] == null ? null : json["author_name"],
    bookType: json["book_type"],
    setBookLibraryType: json["setBookLibraryType"],
    setBookCategoryCount: json["setBookCategoryCount"],
    fileType: json["file_type"],
    expiresMsg: json["expiresMsg"],
    lifetimeValidity: json["lifetimeValidity"],
    buyAgain: json["buyAgain"],
    bookId: json["bookId"],

  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "content_code": contentCode,
    "name": name,
    "image_path": imagePath,
    "expiry_status": expiryStatus,
    "institutionName": institutionName == null ? null : institutionName,
    "book_differ": bookDiff,
    "author_name": authorName == null ? null : authorName,
    "book_type" : bookType,
    "setBookLibraryType" : setBookLibraryType,
    "setBookCategoryCount" : setBookCategoryCount,
    "file_type" : fileType,
    "expiresMsg" : expiresMsg,
    "lifetimeValidity" : lifetimeValidity,
    "buyAgain" : buyAgain,
    "bookId" : bookId,
  };
}

