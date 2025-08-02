import 'dart:async';

import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/themes/theme.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_book/epub/model/database_model/highlight_table.dart';
import 'package:ulektz/ui/my_book/epub/view/epub_view.dart';
import 'package:ulektz/ui/my_book/epub/view_model/epub_view_page_view_model.dart';
import 'package:ulektz/ui/my_book/utils/epub_book_analyser.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/widgets/custom_raised_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotesListDialogView extends StatefulWidget {
  final EpubBookAnalyser bookAnalyser;
  final Function(HighlightTable highlightTable) onColorChanged;
  final Function(HighlightTable highlightTable) onNotesDeleted;
  final Function(HighlightTable highlightTable, String title) onTitleChanged;

  NotesListDialogView({
    this.bookAnalyser,
    this.onColorChanged,
    this.onNotesDeleted,
    this.onTitleChanged,
  });

  @override
  _NotesListDialogViewState createState() => _NotesListDialogViewState();
}

class _NotesListDialogViewState extends State<NotesListDialogView> {
  var _textEditingController = TextEditingController();
  double listViewHeight = 0;
  GlobalKey<__NotesListState> notesListState = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notes',
          style: TextStyle(color: Colors.black),
        ),
      ),
      backgroundColor: Colors.white,
      body: BaseWidget<EpubViewPageViewModel>(
        model: EpubViewPageViewModel(
            ulektzApis: Provider.of(context),
            bookId: widget.bookAnalyser.bookId),
        onModelReady: (model) => model.getNotesList(),
        builder: (context, model, child) {
          return Container(
            color: Colors.white,
            height: CustomAppTheme.fullHeight(context),
            child: model.notesList.isNotEmpty
                ? SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(height: 8),
                        //_notesList(model),
                        Padding(
                          padding: EdgeInsets.fromLTRB(19.0, 12.0, 14.0, 18.0),
                          child: Text(
                            widget.bookAnalyser.title,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        ),
                        Stack(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 29.0),
                              child: Container(
                                width: 2,
                                color: Colors.grey.withOpacity(0.2),
                                height: listViewHeight + 14.0,
                              ),
                            ),
                            _NotesList(
                              key: notesListState,
                              model: model,
                              onEdit: (HighlightTable note) {
                                _showAddOrEditNotesDialog(model, note);
                              },
                              onDelete: (HighlightTable note) {
                                _showDialogForDeleteNotes(model, note);
                              },
                              setHeight: (double height) {
                                setState(() {
                                  listViewHeight = height;
                                });
                              },
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 55.0, top: 0.0),
                          child: Container(
                            height: 1,
                            color: Colors.grey.withOpacity(0.3),
                          ),
                        ),
                      ],
                    ),
                  )
                : _emptyNotesView(),
          );
        },
      ),
    );
  }

  _notesList(EpubViewPageViewModel model) {
    return ListView.separated(
      shrinkWrap: true,
      physics: ClampingScrollPhysics(),
      itemCount: model.notesList.length,
      separatorBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.all(8.0),
          child: Container(
            height: 1,
            color: Colors.grey.withOpacity(0.3),
          ),
        );
      },
      itemBuilder: (context, index) {
        return _noteItemView(model.notesList[index], model);
      },
    );
  }

  _noteItemView(HighlightTable note, EpubViewPageViewModel model) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: lightIconBackgroundColor,
        child: Icon(
          Icons.assignment,
          color: Colors.black.withOpacity(0.7),
          size: 21,
        ),
      ),
      title: Text(
        note.noteText,
        style: TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 1),
          Text(
            note.selectedText,
            //dummyText1 + dummyText1,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            //style: TextStyle(fontSize: 15),
          ),
          SizedBox(height: 3),
          Text(
            //'Yesterday 10:00 pm',
            getDateFromTimeStampForPost(note.timestamp),
            style: TextStyle(fontWeight: FontWeight.w300, fontSize: 11.5),
          )
        ],
      ),
      trailing: IconButton(
        icon: Icon(Icons.edit),
        onPressed: () {
          _showAddOrEditNotesDialog(model, note);
        },
      ),
      onTap: () {
        Navigator.pop(context, note.pageNo);
      },
    );
  }

  _showAddOrEditNotesDialog1(
      EpubViewPageViewModel model, HighlightTable notes) async {
    ValueNotifier<bool> isError = ValueNotifier(false);
    _textEditingController.text = notes.noteText;
    var selectedColor = notes.colorCode;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: StatefulBuilder(builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                  top: 10.0, left: 16.0, right: 10.0, bottom: 4.0),
              child: Container(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 2.0),
                          child: Text(
                            'Edit Notes',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 23, fontWeight: FontWeight.w500),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.close),
                          ),
                        )
                      ],
                    ),
                    //SizedBox(height: 5),
                    Padding(
                      padding: EdgeInsets.only(bottom: 3.0),
                      child: Container(
                        //color: Colors.red,
                        height: 34,
                        child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          physics: ClampingScrollPhysics(),
                          itemCount: HighlightColor.values.length,
                          itemBuilder: (context, index) {
                            return selectedColor ==
                                    HighlightColor.values[index].name
                                ? Container(
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: Colors.grey.withOpacity(0.1)),
                                    child: Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color:
                                              HighlightColor.values[index].code,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  )
                                : InkWell(
                                    onTap: () {
                                      setState(() {
                                        selectedColor =
                                            HighlightColor.values[index].name;
                                      });
                                    },
                                    child: Container(
                                      child: Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Container(
                                          width: 18,
                                          height: 18,
                                          decoration: BoxDecoration(
                                            color: HighlightColor
                                                .values[index].code,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                          },
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: 6.0),
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: lightIconBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border:
                                Border.all(width: 0.2, color: Colors.black)),
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.0, bottom: 10.0),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding:
                                  EdgeInsets.fromLTRB(14.0, 4.0, 12.0, 4.0),
                              child: Text(
                                notes.selectedText,
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    Padding(
                      padding: EdgeInsets.only(left: 3.0),
                      child: TextFormField(
                        controller: _textEditingController,
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w300),
                        maxLines: null,
                        decoration: InputDecoration.collapsed(
                          hintText: 'Enter Title',
                          hintStyle: TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w300),
                        ),
                        onChanged: (String value) {
                          //_validateDescriptionText(value, model);
                        },
                      ),
                    ),
                    SizedBox(height: 25),
                    ValueListenableBuilder<bool>(
                      valueListenable: isError,
                      builder: (context, value, child) {
                        return value
                            ? Padding(
                                padding: EdgeInsets.only(left: 3.0),
                                child: Text(
                                  "Please enter notes title",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            : SizedBox();
                      },
                    ),
                    SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 43,
                      child: Padding(
                        padding: EdgeInsets.only(right: 3.0),
                        child: CustomRaisedButton(
                          text: 'SAVE',
                          borderRadius: 7.6,
                          onPressed: () async {
                            if (_textEditingController.text.isNotEmpty) {
                              await model.updateNoteTitle(notes.highlightId,
                                  _textEditingController.text, selectedColor);
                              if (selectedColor != notes.colorCode) {
                                notes.colorCode = selectedColor;
                                widget.onColorChanged(notes);
                              }
                              Navigator.pop(context);
                            } else {
                              isError.value = true;
                            }
                          },
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          height: 42,
                          child: Padding(
                            padding: EdgeInsets.only(right: 3.0),
                            child: FlatButton(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7.6),
                              ),
                              color: Theme.of(context).hoverColor,
                              child: Text(
                                "DELETE",
                                style: TextStyle(
                                    fontSize: 16.2, color: primaryColor),
                              ),
                              onPressed: () async {
                                await model.removeNote(notes.highlightId);
                                widget.onNotesDeleted(notes);
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
    _textEditingController.text = '';
  }

  _showAddOrEditNotesDialog(
      EpubViewPageViewModel model, HighlightTable notes) async {
    ValueNotifier<bool> isError = ValueNotifier(false);
    _textEditingController.text = notes.noteText;
    var selectedColor = notes.colorCode;
    var isTitleChanged = false;
    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      //barrierDismissible: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
      ),
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
                top: 10.0,
                left: 16.0,
                right: 10.0,
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 2.0),
                        child: Text(
                          'Edit Notes',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 23, fontWeight: FontWeight.w500),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(Icons.close),
                        ),
                      )
                    ],
                  ),
                  //SizedBox(height: 5),
                  Padding(
                    padding: EdgeInsets.only(bottom: 3.0),
                    child: Container(
                      //color: Colors.red,
                      height: 34,
                      child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        physics: ClampingScrollPhysics(),
                        itemCount: HighlightColor.values.length,
                        itemBuilder: (context, index) {
                          return selectedColor ==
                                  HighlightColor.values[index].name
                              ? Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey.withOpacity(0.1)),
                                  child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color:
                                            HighlightColor.values[index].code,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                )
                              : InkWell(
                                  onTap: () {
                                    setState(() {
                                      selectedColor =
                                          HighlightColor.values[index].name;
                                    });
                                  },
                                  child: Container(
                                    child: Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color:
                                              HighlightColor.values[index].code,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: 6.0),
                    child: Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          color: lightIconBackgroundColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(width: 0.2, color: Colors.black)),
                      child: Padding(
                        padding: EdgeInsets.only(top: 8.0, bottom: 10.0),
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(14.0, 4.0, 12.0, 4.0),
                            child: Text(
                              notes.selectedText,
                              style: TextStyle(fontSize: 15),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                  Padding(
                    padding: EdgeInsets.only(left: 3.0),
                    child: TextFormField(
                      controller: _textEditingController,
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.w400),
                      maxLines: null,
                      decoration: InputDecoration.collapsed(
                        hintText: 'Enter Title',
                        hintStyle: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w400),
                      ),
                      onChanged: (String value) {
                        //_validateDescriptionText(value, model);
                        isTitleChanged = true;
                      },
                    ),
                  ),
                  SizedBox(height: 25),
                  ValueListenableBuilder<bool>(
                    valueListenable: isError,
                    builder: (context, value, child) {
                      return value
                          ? Padding(
                              padding: EdgeInsets.only(left: 3.0),
                              child: Text(
                                "Please enter notes title",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          : SizedBox();
                    },
                  ),
                  SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    height: 43,
                    child: Padding(
                      padding: EdgeInsets.only(right: 3.0),
                      child: CustomRaisedButton(
                        text: 'SAVE',
                        borderRadius: 7.6,
                        onPressed: () async {
                          if (_textEditingController.text.isNotEmpty) {
                            await model.updateNoteTitle(notes.highlightId,
                                _textEditingController.text, selectedColor);
                            if (selectedColor != notes.colorCode) {
                              notes.colorCode = selectedColor;
                              widget.onColorChanged(notes);
                            }
                            Navigator.pop(context);
                          } else {
                            isError.value = true;
                          }
                        },
                      ),
                    ),
                  ),
                  /*Column(
                    children: [
                      SizedBox(height: 10),s
                      Container(
                        width: double.infinity,
                        height: 42,
                        child: Padding(
                          padding:  EdgeInsets.only(right: 3.0),
                          child: FlatButton(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7.6),
                            ),
                            color: Theme.of(context).hoverColor,
                            child: Text(
                              "DELETE",
                              style: TextStyle(
                                  fontSize: 16.2, color: primaryColor),
                            ),
                            onPressed: () async {
                              await model.removeNote(notes.highlightId);
                              widget.onNotesDeleted(notes);
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),*/
                  SizedBox(height: 14),
                ],
              ),
            ),
          );
        });
      },
    );
    if (isTitleChanged) {
      widget.onTitleChanged(notes, _textEditingController.text);
    }
    _textEditingController.text = '';
  }

  _showDialogForDeleteNotes(
      EpubViewPageViewModel model, HighlightTable highlight) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirmation"),
          content: Text(
            "Are you sure want to delete this Note?",
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            FlatButton(
              child: Text(
                "DELETE",
                style: TextStyle(color: Color(0xff009788), fontSize: 16),
              ),
              onPressed: () async {
                await model.removeNote(highlight.highlightId);
                widget.onNotesDeleted(highlight);
                Navigator.pop(context);
              },
            ),
            FlatButton(
              child: Text(
                "CANCEL",
                style: TextStyle(color: Color(0xff009788), fontSize: 16),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        );
      },
    );
    Timer(Duration(milliseconds: 100), () {
      setState(() {
        listViewHeight = notesListState.currentState.context.size.height;
      });
    });
  }

  _emptyNotesView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: 56.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              'assets/images/no_notes.png',
              width: 163,
              height: 163,
            ),
            SizedBox(height: 10),
            Opacity(
              opacity: 0.5,
              child: Text(
                "You haven't added any notes",
                style: TextStyle(
                  fontSize: 19.3,
                  fontWeight: FontWeight.w300,
                  //color: Colors.black.withOpacity(0.45),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotesListDialogViewReturnArguments {}

class _NotesList extends StatefulWidget {
  final EpubViewPageViewModel model;
  final Function(double height) setHeight;
  final Function(HighlightTable note) onEdit;
  final Function(HighlightTable note) onDelete;

  _NotesList({
    Key key,
    this.model,
    this.setHeight,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  __NotesListState createState() => __NotesListState();
}

class __NotesListState extends State<_NotesList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      widget.setHeight(context.size.height);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 8.0),
      child: ListView.separated(
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        itemCount: widget.model.notesList.length,
        separatorBuilder: (context, index) {
          return Padding(
            //padding: EdgeInsets.all(widget.isComeFromPdfView ? 0.0 : 10.0),
            padding: EdgeInsets.fromLTRB(45.0, 12.0, 0.0, 12.0),
            child: Container(
              height: 1.5,
              color: Colors.grey.withOpacity(0.2),
            ),
          );
        },
        itemBuilder: (context, index) {
          return InkWell(
            splashColor: Colors.transparent,
            onTap: () {
              Navigator.pop(context, widget.model.notesList[index].pageNo);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: CustomAppTheme.fullWidth(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              color: Colors.white,
                              child: Padding(
                                padding:
                                    EdgeInsets.fromLTRB(14.0, 6.0, 16.5, 6.0),
                                child: Image.asset(
                                  'assets/images/notes_icon.png',
                                  width: 14,
                                  height: 14,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Opacity(
                                    opacity: 0.92,
                                    child: Text(
                                      widget.model.notesList[index].noteText,
                                      style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Opacity(
                                    opacity: 0.61,
                                    child: Text(
                                      widget
                                          .model.notesList[index].selectedText,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w400),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(12.0, 8.0, 0.0, 0.0),
                        //child: Icon(Icons.edit, color: Colors.black54, size: 23),
                        child: PopupMenuButton(
                          offset: Offset(60, 40),
                          itemBuilder: (BuildContext context) {
                            return [
                              PopupMenuItem(
                                  height: 40,
                                  child: Row(
                                    children: [
                                      SizedBox(width: 2),
                                      Icon(Icons.edit, size: 16.5),
                                      SizedBox(width: 14),
                                      Text("Edit"),
                                      SizedBox(width: 30),
                                    ],
                                  ),
                                  value: "edit"),
                              PopupMenuItem(
                                  height: 40,
                                  child: Row(
                                    children: [
                                      SizedBox(width: 2),
                                      Icon(Icons.delete, size: 16.5),
                                      SizedBox(width: 14),
                                      Text("Delete"),
                                      SizedBox(width: 30),
                                    ],
                                  ),
                                  value: "delete"),
                            ];
                          },
                          onSelected: (selected) async {
                            if (selected == 'edit')
                              widget.onEdit(widget.model.notesList[index]);
                            else if (selected == 'delete')
                              widget.onDelete(widget.model.notesList[index]);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 4.0, right: 8.0),
                  child: Opacity(
                    opacity: 0.6,
                    child: Text(
                      //'Yesterday 10:00 pm',
                      getDateFromTimeStampForEpub(
                          widget.model.notesList[index].timestamp),
                      style: TextStyle(
                          fontWeight: FontWeight.w400, fontSize: 13.2),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
