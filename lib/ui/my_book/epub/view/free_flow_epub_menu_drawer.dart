import 'package:ulektz/core/constants/shared_preference_const.dart';
import 'package:ulektz/core/services/shared_preference_helper.dart';
import 'package:ulektz/core/utils/ael_utils.dart';
import 'package:ulektz/ui/base_widget.dart';
import 'package:ulektz/ui/my_book/epub/model/database_model/highlight_table.dart';
import 'package:ulektz/ui/my_book/epub/view/bookmark_list_dialog_view.dart';
import 'package:ulektz/ui/my_book/epub/view/notes_list_dialog_view.dart';
import 'package:ulektz/ui/my_book/epub/view_model/epub_view_page_view_model.dart';
import 'package:ulektz/ui/my_book/utils/epub_book_analyser.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:screen/screen.dart';
import 'package:ulektz/widgets/expansion_tile.dart';

import 'highlights_list_dialog_view.dart';

class FreeFlowEpubMenuDrawer extends StatefulWidget {
  //SkillCourseDetailsProvider questionsStatusProvider;
  final EpubBookAnalyser bookAnalyser;
  final Function(int newFontSize) onFontSizeChange;
  final Function(String themeColor) onThemeChange;
  final Function(int pageNumber) navigateWhenClosed;
  final Function() onOpenTopics;
  final Function(HighlightTable highlightTable) onColorChanged;
  final Function(HighlightTable highlightTable) onNotesDeleted;
  final Function(HighlightTable highlight) onDeleteHighlight;
  final Function(int chapterId) onDeleteBookmark;
  final Function(HighlightTable highlightTable, String title) onNotesTitleChanged;

  FreeFlowEpubMenuDrawer({
    this.bookAnalyser,
    this.onFontSizeChange,
    this.onThemeChange,
    this.navigateWhenClosed,
    this.onOpenTopics,
    this.onColorChanged,
    this.onNotesDeleted,
    this.onDeleteHighlight,
    this.onDeleteBookmark,
    this.onNotesTitleChanged,
  });

  @override
  _FreeFlowEpubMenuDrawerState createState() => _FreeFlowEpubMenuDrawerState();
}

class _FreeFlowEpubMenuDrawerState extends State<FreeFlowEpubMenuDrawer> {
  ValueNotifier<double> _screenBrightnessNotifier = ValueNotifier(1);
  ValueNotifier<double> _fontSizeNotifier = ValueNotifier(1);
  ValueNotifier<String> _fontStyleNotifier = ValueNotifier("");
  ValueNotifier<String> _textAlignmentNotifier = ValueNotifier("");
  ValueNotifier<String> _themeNotifier = ValueNotifier("");

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      //epubViewPageViewModel.preventScreenshot(true);
      PreferenceHelper.getDouble(PreferenceConst.epubScreenBrightness)
          .then((value) {
        if (value == 0.0) {
          Screen.brightness.then((value) {
            showLog(
                "FreeFlowEpubMenuDrawer :: initState() :: brightness :: $value");
            _screenBrightnessNotifier.value = value;
            PreferenceHelper.setDouble(
                PreferenceConst.epubScreenBrightness, value);
          });
        } else
          _screenBrightnessNotifier.value = value;
      });
      PreferenceHelper.getInt(PreferenceConst.epubFontSize).then((value) {
        _fontSizeNotifier.value = value == 0 ? 1 : value.toDouble();
      });
      PreferenceHelper.getString(PreferenceConst.epubFontStyle).then((value) {
        if (value.isEmpty) {
          PreferenceHelper.setString(PreferenceConst.epubFontStyle,
              EpubTextFontStyle.PUBLISHER_DEFAULT.name);
          _fontStyleNotifier.value = EpubTextFontStyle.PUBLISHER_DEFAULT.name;
        } else
          _fontStyleNotifier.value = value;
      });
      PreferenceHelper.getString(PreferenceConst.epubTextAlignment)
          .then((value) {
        if (value.isEmpty) {
          PreferenceHelper.setString(PreferenceConst.epubTextAlignment,
              EpubTextAlignment.PUBLISHER_DEFAULT.name);
          _textAlignmentNotifier.value =
              EpubTextAlignment.PUBLISHER_DEFAULT.name;
        } else
          _textAlignmentNotifier.value = value;
      });
      PreferenceHelper.getString(PreferenceConst.epubTheme).then((value) {
        if (value.isEmpty) {
          PreferenceHelper.setString(
              PreferenceConst.epubTheme, EpubColorTheme.PUBLISHER_DEFAULT.name);
          _themeNotifier.value = EpubColorTheme.PUBLISHER_DEFAULT.name;
        } else
          _themeNotifier.value = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    //questionsStatusProvider = Provider.of<SkillCourseDetailsProvider>(context);
    /*List<Assessment> assessmentList =
        questionsStatusProvider.file.assessmentJson.output.result.assessment;*/
    return Drawer(
      child: BaseWidget<EpubViewPageViewModel>(
        model: EpubViewPageViewModel(),
        //onModelReady: (model) => model.getInitialData(),
        builder: (context, model, child) => ValueListenableBuilder<String>(
          valueListenable: _themeNotifier,
          builder: (context, themeColor, child) {
            return Container(
              color: _getBackgroundColor(themeColor),
              child: ListView(
                children: <Widget>[
                  _contentsView(context, themeColor),
                  _divider(),
                  _brightnessView(context, themeColor),
                  _divider(),
                  _fontSizeView(context, themeColor),
                  _divider(),
                  _fontStyleView(context, themeColor),
                  _divider(),
                  _textAlignmentView(context, themeColor),
                  _divider(),
                  _themesView(context, themeColor),
                  _divider(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  _contentsView(BuildContext context, String colorTheme) {
    return ExpansionTiles(
      //height: 20,
      leading: Icon(
        Icons.format_list_bulleted,
        color: _iconColor(colorTheme),
      ),
      //leading: Container(width: 30,height: 30,color: Colors.red,),
      title: Text(
        "Contents",
        style: TextStyle(fontSize: 17, color: _getTextColor(colorTheme)),
      ),
      trailing: Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle, color: _iconBackgroundColor(colorTheme)),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: _iconColor(colorTheme),
          ),
        ),
      ),
      children: <Widget>[
        Container(
          color: _iconBackgroundColor(colorTheme),
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  widget.onOpenTopics();
                  Navigator.pop(context);
                },
                child: Row(
                  children: [
                    Padding(
                      padding:
                      const EdgeInsets.fromLTRB(72.0, 14.0, 14.0, 14.0),
                      child: Text(
                        "Topics",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _getTextColor(colorTheme)),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      var pageNumber = await Navigator.of(context)
                          .push(new MaterialPageRoute(
                          builder: (BuildContext context) {
                            return NotesListDialogView(
                              bookAnalyser: widget.bookAnalyser,
                              onColorChanged:
                                  (HighlightTable highlightTable) =>
                                  widget.onColorChanged(highlightTable),
                              onNotesDeleted:
                                  (HighlightTable highlightTable) =>
                                  widget.onNotesDeleted(highlightTable),
                              onTitleChanged:
                                  (HighlightTable highlightTable,
                                  String title) =>
                                  widget.onNotesTitleChanged(
                                      highlightTable, title),
                            );
                          },
                          fullscreenDialog: true));
                      if (pageNumber != null) {
                        widget.navigateWhenClosed(int.parse(pageNumber));
                      }
                      Navigator.pop(context);
                      //navigationPageNumber = int.parse(pageNumber);
                    },
                    child: Padding(
                      padding:
                      const EdgeInsets.fromLTRB(72.0, 14.0, 14.0, 14.0),
                      child: Text(
                        "Notes",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _getTextColor(colorTheme)),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      var pageNumber = await Navigator.of(context)
                          .push(new MaterialPageRoute(
                          builder: (BuildContext context) {
                            return HighlightsListDialogView(
                                bookAnalyser: widget.bookAnalyser,
                                onDeleteHighlight:
                                    (HighlightTable highlight) => widget
                                    .onDeleteHighlight(highlight));
                          },
                          fullscreenDialog: true));
                      if (pageNumber != null) {
                        widget.navigateWhenClosed(int.parse(pageNumber));
                      }
                      Navigator.pop(context);
                      //navigationPageNumber = int.parse(pageNumber);
                    },
                    child: Padding(
                      padding:
                      const EdgeInsets.fromLTRB(72.0, 14.0, 14.0, 14.0),
                      child: Text(
                        "Highlights",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _getTextColor(colorTheme)),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () async {
                      var pageNumber = await Navigator.of(context)
                          .push(new MaterialPageRoute(
                          builder: (BuildContext context) {
                            return BookmarkListDialogView(
                              bookId: widget.bookAnalyser.bookId,
                              bookName: widget.bookAnalyser.title,
                              onDeleteBookmark: (int chapterId) =>
                                  widget.onDeleteBookmark(chapterId),
                            );
                          },
                          fullscreenDialog: true));
                      if (pageNumber != null) {
                        widget.navigateWhenClosed(pageNumber);
                      }
                      Navigator.pop(context);
                      //navigationPageNumber = int.parse(pageNumber);
                    },
                    child: Padding(
                      padding:
                      const EdgeInsets.fromLTRB(72.0, 14.0, 14.0, 14.0),
                      child: Text(
                        "Bookmarks",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _getTextColor(colorTheme)),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        )
      ],
    );
  }

  _brightnessView(BuildContext context, String colorTheme) {
    return ExpansionTiles(
      //height: 20,
      leading: Icon(
        Icons.wb_sunny,
        color: _iconColor(colorTheme),
      ),
      //leading: Container(width: 30,height: 30,color: Colors.red,),
      title: Text(
        "Brightness",
        style: TextStyle(fontSize: 17, color: _getTextColor(colorTheme)),
      ),
      trailing: Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle, color: _iconBackgroundColor(colorTheme)),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: _iconColor(colorTheme),
          ),
        ),
      ),
      children: <Widget>[
        Container(
          color: _iconBackgroundColor(colorTheme),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(13.0),
                child: Icon(
                  Icons.remove,
                  color: _iconColor(colorTheme),
                ),
              ),
              Expanded(
                child: Container(
                  height: 15,
                  child: ValueListenableBuilder<double>(
                      valueListenable: _screenBrightnessNotifier,
                      builder: (context, value, child) {
                        return Slider(
                          value: value,
                          min: 0,
                          max: 1,
                          activeColor: Colors.blue,
                          inactiveColor: Colors.grey.withOpacity(0.45),
                          onChanged: (double newValue) {
                            _screenBrightnessNotifier.value = newValue;
                            Screen.setBrightness(newValue);
                          },
                          onChangeEnd: (double newValue) async {
                            showLog(
                                "FreeFlowEpubMenuDrawer :: _fontSizeView() :: $newValue");
                            await PreferenceHelper.setDouble(
                                PreferenceConst.epubScreenBrightness, newValue);
                          },
                        );
                      }),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(13.0),
                child: Icon(
                  Icons.add,
                  color: _iconColor(colorTheme),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  _fontSizeView(BuildContext context, String colorTheme) {
    return ExpansionTiles(
      //height: 20,
      leading: Icon(
        Icons.text_fields_rounded,
        color: _iconColor(colorTheme),
      ),
      title: Text(
        "Font Size",
        style: TextStyle(fontSize: 17, color: _getTextColor(colorTheme)),
      ),
      trailing: Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle, color: _iconBackgroundColor(colorTheme)),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: _iconColor(colorTheme),
          ),
        ),
      ),
      children: <Widget>[
        Container(
          color: _iconBackgroundColor(colorTheme),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(13.0),
                child: Icon(
                  Icons.remove,
                  color: _iconColor(colorTheme),
                ),
              ),
              Expanded(
                child: Container(
                  //height: 15,
                  child: ValueListenableBuilder<double>(
                      valueListenable: _fontSizeNotifier,
                      builder: (context, value, child) {
                        return Slider(
                          value: value,
                          min: 1,
                          max: 100,
                          activeColor: Colors.blue,
                          inactiveColor: Colors.grey.withOpacity(0.45),
                          onChanged: (double newValue) {
                            _fontSizeNotifier.value = newValue;
                          },
                          onChangeEnd: (double newValue) async {
                            showLog(
                                "FreeFlowEpubMenuDrawer :: _fontSizeView() :: $newValue");
                            await PreferenceHelper.setInt(
                                PreferenceConst.epubFontSize, newValue.toInt());
                            widget.onFontSizeChange(newValue.toInt());
                          },
                        );
                      }),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(13.0),
                child: Icon(
                  Icons.add,
                  color: _iconColor(colorTheme),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  _fontStyleView(BuildContext context, String colorTheme) {
    return ExpansionTiles(
      //height: 20,
      //leading: FaIcon(FontAwesomeIcons),
      leading: Image.asset(
        'assets/images/ic_font_style.png',
        color: _iconColor(colorTheme),
      ),
      title: Text(
        "Font Style",
        style: TextStyle(fontSize: 17, color: _getTextColor(colorTheme)),
      ),
      trailing: Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle, color: _iconBackgroundColor(colorTheme)),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: _iconColor(colorTheme),
          ),
        ),
      ),
      children: [
        ValueListenableBuilder<String>(
            valueListenable: _fontStyleNotifier,
            builder: (context, value, child) {
              return ListView(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                children: EpubTextFontStyle.values
                    .map((e) => Container(
                  color: _iconBackgroundColor(colorTheme),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        await PreferenceHelper.setString(
                            PreferenceConst.epubFontStyle, e.name);
                        _fontStyleNotifier.value = e.name;
                        widget.onFontSizeChange(1);
                        Navigator.pop(context);
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            72.0, 14.0, 14.0, 14.0),
                        child: Text(
                          e.name,
                          style: e.name == value
                              ? TextStyle(
                              fontSize: 16,
                              color: Colors.blue,
                              fontWeight: FontWeight.w500)
                              : TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: _getTextColor(colorTheme)),
                        ),
                      ),
                    ),
                  ),
                ))
                    .toList(),
              );
            })
      ],
    );
  }

  _textAlignmentView(BuildContext context, String colorTheme) {
    return ExpansionTiles(
      //height: 20,
      leading: Icon(
        Icons.format_align_left,
        color: _iconColor(colorTheme),
      ),
      title: Text(
        "Text Alignment",
        style: TextStyle(fontSize: 17, color: _getTextColor(colorTheme)),
      ),
      trailing: Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle, color: _iconBackgroundColor(colorTheme)),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: _iconColor(colorTheme),
          ),
        ),
      ),
      children: <Widget>[
        ValueListenableBuilder<String>(
            valueListenable: _textAlignmentNotifier,
            builder: (context, value, child) {
              return ListView(
                shrinkWrap: true,
                physics: ClampingScrollPhysics(),
                children: EpubTextAlignment.values
                    .map((e) => Container(
                  color: _iconBackgroundColor(colorTheme),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        await PreferenceHelper.setString(
                            PreferenceConst.epubTextAlignment, e.name);
                        _textAlignmentNotifier.value = e.name;
                        widget.onFontSizeChange(1);
                        Navigator.pop(context);
                      },
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                                72.0, 14.0, 14.0, 14.0),
                            child: Text(
                              e.name,
                              style: e.name == value
                                  ? TextStyle(
                                  fontSize: 16,
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w500)
                                  : TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: _getTextColor(colorTheme)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ))
                    .toList(),
              );
            })
      ],
    );
  }

  _themesView(BuildContext context, String colorTheme) {
    return ExpansionTiles(
      //height: 20,
      leading: Icon(
        Icons.palette_rounded,
        color: _iconColor(colorTheme),
      ),
      title: Text(
        "Themes",
        style: TextStyle(fontSize: 17, color: _getTextColor(colorTheme)),
      ),
      trailing: Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle, color: _iconBackgroundColor(colorTheme)),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: _iconColor(colorTheme),
          ),
        ),
      ),
      children: <Widget>[
        ListView(
          shrinkWrap: true,
          physics: ClampingScrollPhysics(),
          children: EpubColorTheme.values
              .map((e) => Container(
            color: _iconBackgroundColor(colorTheme),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  await PreferenceHelper.setString(
                      PreferenceConst.epubTheme, e.name);
                  _themeNotifier.value = e.name;
                  //widget.onFontSizeChange(1);
                  widget.onThemeChange(e.name);
                  //Navigator.pop(context);
                },
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          72.0, 14.0, 14.0, 14.0),
                      child: Text(
                        e.name,
                        style: e.name == colorTheme
                            ? TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            fontWeight: FontWeight.w500)
                            : TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _getTextColor(colorTheme)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ))
              .toList(),
        )
      ],
    );
  }

  _divider() {
    return Container(
      height: 1,
      color: Colors.grey.withOpacity(0.35),
    );
  }

  _getBackgroundColor(String colorTheme) {
    /*if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name)
      return Color(0xffffffff);
    else if (colorTheme == EpubColorTheme.SEPIA.name)
      return Color(0xffeae6db);
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xff000000);*/
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name)
      return Color(0xffffffff);
    else if (colorTheme == EpubColorTheme.SEPIA.name)
      return Color(0xffeae6db);
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xff000000).withOpacity(0.94);
  }

  _getTextColor(String colorTheme) {
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name ||
        colorTheme == EpubColorTheme.SEPIA.name)
      return Color(0xff000000);
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xffffffff);
  }

  _iconBackgroundColor(String colorTheme) {
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name ||
        colorTheme == EpubColorTheme.SEPIA.name)
      return lightIconBackgroundColor;
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xff19191B);
  }

  _iconColor(String colorTheme) {
    if (colorTheme == EpubColorTheme.PUBLISHER_DEFAULT.name ||
        colorTheme == EpubColorTheme.SEPIA.name)
      return Colors.black87;
    else if (colorTheme == EpubColorTheme.NIGHT_MODE.name)
      return Color(0xffffffff);
  }
}

enum EpubTextFontStyle {
  PUBLISHER_DEFAULT,
  ARIAL,
  COURIER_NEW,
  TIMES_NEW_ROMAN
}

extension EpubTextFontStyleExtension on EpubTextFontStyle {
  static const epubTextFontStyleNames = {
    EpubTextFontStyle.PUBLISHER_DEFAULT: 'Publisher Default',
    EpubTextFontStyle.ARIAL: 'Arial',
    EpubTextFontStyle.COURIER_NEW: 'Courier New',
    EpubTextFontStyle.TIMES_NEW_ROMAN: 'Times New Roman'
  };

  String get name => epubTextFontStyleNames[this];
}

enum EpubTextAlignment { PUBLISHER_DEFAULT, LEFT, RIGHT, JUSTIFY }

extension EpubTextAlignmentExtension on EpubTextAlignment {
  static const epubTextAlignmentNames = {
    EpubTextAlignment.PUBLISHER_DEFAULT: 'Publisher Default',
    EpubTextAlignment.LEFT: 'Left',
    EpubTextAlignment.RIGHT: 'Right',
    EpubTextAlignment.JUSTIFY: 'Justify',
  };

  String get name => epubTextAlignmentNames[this];
}

enum EpubColorTheme { PUBLISHER_DEFAULT, SEPIA, NIGHT_MODE }

extension EpubThemeExtension on EpubColorTheme {
  static const epubEpubThemeNames = {
    EpubColorTheme.PUBLISHER_DEFAULT: 'Publisher Default',
    EpubColorTheme.SEPIA: 'Sepia',
    EpubColorTheme.NIGHT_MODE: 'Night Mode',
  };

  /*static const epubEpubThemeColors = {
    EpubTheme.PUBLISHER_DEFAULT: 0xffffff,
    EpubTheme.SEPIA: 'Sepia',
    EpubTheme.NIGHT_MODE: 'Night Mode',
  };*/

  String get name => epubEpubThemeNames[this];
}
