import 'package:flutter/material.dart';

class LabeledRadio extends StatelessWidget {
  const LabeledRadio({
    this.label,
    this.padding,
    this.groupValue,
    this.value,
    this.onChanged,
  });

  final String label;
  final EdgeInsets padding;
  final dynamic groupValue;
  final dynamic value;
  final Function onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (value != groupValue) onChanged(value);
      },
      child: Padding(
        padding: padding,
        child: Container(
          height: 38,
          child: Row(
            children: <Widget>[
              Radio<dynamic>(
                groupValue: groupValue,
                value: value,
                activeColor: Colors.blue,
                onChanged: (dynamic newValue) {
                  onChanged(newValue);
                },
              ),
              Opacity(
                opacity: 0.8,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WidgetRadio extends StatelessWidget {
  const WidgetRadio(
      {this.widget,
      this.padding,
      this.groupValue,
      this.value,
      this.onChanged,
      this.height = 38});

  final Widget widget;
  final EdgeInsets padding;
  final dynamic groupValue;
  final dynamic value;
  final Function onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (value != groupValue) onChanged(value);
      },
      child: Padding(
        padding: padding,
        child: Container(
          height: height,
          child: Row(
            children: <Widget>[
              Container(
                child: Radio<dynamic>(
                  groupValue: groupValue,
                  value: value,
                  activeColor: Colors.blue,
                  onChanged: (dynamic newValue) {
                    onChanged(newValue);
                  },
                ),
              ),
              widget
            ],
          ),
        ),
      ),
    );
  }
}

class OptionsRadio extends StatelessWidget {
  const OptionsRadio({
    this.label,
    this.padding,
    this.groupValue,
    this.value,
    this.onChanged,
  });

  final String label;
  final EdgeInsets padding;
  final dynamic groupValue;
  final dynamic value;
  final Function onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (value != groupValue) onChanged(value);
        },
        child: Padding(
          padding: EdgeInsets.only(left: 18, right: 4),
          child: Container(
            //height: 45,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                        fontSize: 16.1,
                        fontWeight: FontWeight.w500,
                        height: 1.23),
                  ),
                ),
                Radio<dynamic>(
                  groupValue: groupValue,
                  value: value,
                  activeColor: Colors.blue,
                  onChanged: (dynamic newValue) {
                    onChanged(newValue);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
