import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:ulektz/themes/app_colors.dart';
import 'package:ulektz/themes/theme.dart';

class ExpandableText extends StatefulWidget {
  const ExpandableText(
    this.text, {
    this.style,
    Key key,
    this.trimLines = 2,
  })  : assert(text != null),
        super(key: key);

  final String text;
  final int trimLines;
  final TextStyle style;

  @override
  ExpandableTextState createState() => ExpandableTextState();
}

class ExpandableTextState extends State<ExpandableText> {
  bool _readMore = true;

  void _onTapLink() {
    setState(() => _readMore = !_readMore);
  }

  @override
  Widget build(BuildContext context) {
    //final DefaultTextStyle defaultTextStyle = DefaultTextStyle.of(context);
    final colorClickableText = Colors.blue;
    final widgetColor = Colors.black;

    TextSpan textlink = TextSpan(
        text: widget.text,
        style: widget.style,
        recognizer: TapGestureRecognizer()..onTap = _onTapLink);

    TextSpan link = TextSpan(
        text: _readMore ? "... See more" : "  See less",
        style: widget.style.apply(color: primaryColor, fontSizeFactor: 0.9),
        /*style: TextStyle(
          color: colorClickableText,
        ),*/
        recognizer: TapGestureRecognizer()..onTap = _onTapLink);

    Widget result = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        assert(constraints.hasBoundedWidth);
        final double maxWidth = constraints.maxWidth;
        // Create a TextSpan with data
        final text = TextSpan(text: widget.text, style: widget.style);
        // Layout and measure link
        TextPainter textPainter = TextPainter(
          text: link,
          textDirection: TextDirection.ltr,
          //better to pass this from master widget if ltr and rtl both supported
          maxLines: widget.trimLines,
          ellipsis: '...',
        );
        TextPainter textPainter1 = TextPainter(
          text: textlink,
          textDirection: TextDirection.ltr,
          //better to pass this from master widget if ltr and rtl both supported
          maxLines: widget.trimLines,
          ellipsis: '...',
        );
        textPainter.layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        textPainter1.layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        List<LineMetrics> lines = textPainter1.computeLineMetrics();
        int numberOfLines = lines.length;
        //showLog('ExpandableTextState :: lines :: $numberOfLines');
        final linkSize = textPainter.size;
        // Layout and measure text
        textPainter.text = text;
        textPainter.layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        final textSize = textPainter.size;
        // Get the endIndex of data
        int endIndex;
        final pos = textPainter.getPositionForOffset(Offset(
          textSize.width - linkSize.width,
          textSize.height,
        ));
        endIndex = textPainter.getOffsetBefore(pos.offset);
        var textSpan;
        /*if (textPainter.didExceedMaxLines) {
          textSpan = TextSpan(
            text: _readMore
                ? widget.text.substring(0, endIndex)
                : widget.text,
            style: TextStyle(
              color: widgetColor,
            ),
            children: <TextSpan>[link],
          );
        } else {
          textSpan = TextSpan(
            text: "${widget.text} dgdsggdxgxgv",
          );
        }*/
        return numberOfLines <= widget.trimLines
            ? Container(
                width: double.infinity,
                child: Text(
                  widget.text,
                  style: widget.style,
                  textAlign: TextAlign.left,
                ))
            : RichText(
                softWrap: true,
                overflow: TextOverflow.clip,
                text: TextSpan(
                  text: _readMore
                      ? widget.text.substring(0, endIndex)
                      : widget.text,
                  style: widget.style,
                  /*style: TextStyle(
              color: widgetColor,
            ),*/
                  children: <TextSpan>[link],
                ),
              );
      },
    );
    return result;
  }
}

// ignore: must_be_immutable
class ConstrainedText extends StatelessWidget {
  String text1;
  TextStyle style;
  int maxLines;
  TextAlign textAlign;
  Color dotColor;
  double textWidth;
  double opacity;

  ConstrainedText(this.text1,
      {this.style,
      this.maxLines,
      this.textAlign = TextAlign.left,
      //this.dotColor = primaryColor,
      this.dotColor = Colors.black,
      this.textWidth = 0,
      this.opacity = 1});

  bool _readMore = true;

  @override
  Widget build(BuildContext context) {
    TextSpan textlink = TextSpan(
      text: text1,
      style: style,
    );

    style = style.copyWith(
        color: CustomAppTheme.brightness(context) == Brightness.light
            ? Colors.black.withOpacity(opacity)
            : Colors.white.withOpacity(opacity));

    dotColor = CustomAppTheme.brightness(context) == Brightness.light
        ? Colors.black.withOpacity(opacity)
        : Colors.white.withOpacity(opacity);

    TextSpan link = TextSpan(
      text: _readMore ? " ..." : "",
      style: style.apply(color: dotColor, fontSizeFactor: 0.9),
    );

    Widget result = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        assert(constraints.hasBoundedWidth);
        final double maxWidth = constraints.maxWidth - textWidth;
        // Create a TextSpan with data
        final text = TextSpan(text: text1, style: style);
        // Layout and measure link
        TextPainter textPainter = TextPainter(
          text: link,
          textDirection: TextDirection.ltr,
          textAlign: textAlign,
          //better to pass this from master widget if ltr and rtl both supported
          maxLines: maxLines,
          ellipsis: '...',
        );
        TextPainter textPainter1 = TextPainter(
          text: textlink,
          textAlign: textAlign,
          textDirection: TextDirection.ltr,
          //better to pass this from master widget if ltr and rtl both supported
          maxLines: maxLines,
          ellipsis: '...',
        );
        textPainter.layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        textPainter1.layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        List<LineMetrics> lines = textPainter1.computeLineMetrics();
        int numberOfLines = lines.length;
        //showLog('ExpandableTextState :: lines :: $numberOfLines');
        final linkSize = textPainter.size;
        // Layout and measure text
        textPainter.text = text;
        textPainter.layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        final textSize = textPainter.size;
        // Get the endIndex of data
        int endIndex;
        final pos = textPainter.getPositionForOffset(Offset(
          textSize.width - linkSize.width,
          textSize.height,
        ));
        endIndex = textPainter.getOffsetBefore(pos.offset);
        return numberOfLines <= maxLines
            ? Container(
                width: double.infinity,
                child: Text(
                  text1,
                  style: style,
                  textAlign: textAlign,
                ))
            : RichText(
                softWrap: true,
                textAlign: textAlign,
                overflow: TextOverflow.clip,
                text: TextSpan(
                  text: _readMore ? text1.substring(0, endIndex) : text1,
                  style: style,
                  children: <TextSpan>[link],
                ),
              );
      },
    );
    return result;
  }
}
