import'package:flutter/material.dart';

class CustomRaisedButton extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color textColor;
  final FontWeight fontWeight;
  final Color buttonColor;
  final Function onPressed;
  final double borderRadius;
  final double elevation;
  const CustomRaisedButton(
      {Key key,
        this.text,
        this.fontSize = 16,
        this.fontWeight = FontWeight.w500,
        this.textColor = Colors.white,
        this.buttonColor = Colors.blue,
        this.onPressed,
        this.borderRadius = 5.0,
        this.elevation = 2.0,
      })
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return RaisedButton(
      elevation: elevation,
      color: buttonColor,
      splashColor: Colors.transparent,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: buttonColor)
      ),
      child: Text(text,style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: textColor,
      ),textAlign: TextAlign.center,),
      onPressed: onPressed ,
    );
  }
}