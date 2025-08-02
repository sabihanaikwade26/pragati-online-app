class CommonCollection {
  CommonCollection({
    this.bookID,
    this.contentID,
    this.bookName,
    this.imagePath,
    this.expiryStatus,
    this.institutionName,
    this.bookDiff,
    this.bookFilePath,
    this.fileType,
    this.setBookType,
    this.bookDownloadStatus,
    this.extractBookPath,
    this.bookAuthorName,
    this.encryptionType
  });

  String bookID;
  String contentID;
  String bookName;
  String imagePath;
  int expiryStatus;
  String institutionName;
  String bookDiff;
  String bookFilePath;
  String fileType;
  String setBookType;
  String bookDownloadStatus;
  String extractBookPath;
  String bookAuthorName;
  String encryptionType;

  factory CommonCollection.fromJson(Map<String, dynamic> json) =>
      CommonCollection(
        bookID: json["id"],
        contentID: json["content_code"],
        bookName: json["name"],
        imagePath: json["image_path"],
        expiryStatus: json["status"],
        institutionName: json["institutionName"],
        bookFilePath: json["file_path"],
        bookDiff: json["book_differ"],
        fileType: json["file_type"],
        setBookType: json["book_type"],
        bookDownloadStatus: json["download_status"],
        extractBookPath: json["book_extract_path"],
        bookAuthorName: json["author_name"],
        encryptionType: json["encryption"],
      );

  Map<String, dynamic> toJson() => {
        "id": bookID,
        "content_code": contentID,
        "name": bookName,
        "image_path": imagePath,
        "status": expiryStatus,
        "institutionName": institutionName,
        "file_path": bookFilePath,
        "book_differ": bookDiff,
        "file_type": fileType,
        "book_type": setBookType,
        "download_status": bookDownloadStatus,
        "book_extract_path": extractBookPath,
        "author_name": bookAuthorName,
        "encryption": encryptionType,

  };
}
