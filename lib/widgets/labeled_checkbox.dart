import 'package:flutter/material.dart';

class LabeledCheckbox extends StatelessWidget {
  final bool value;
  final String title;
  final Function(bool) onChanged;
  final TextStyle titleStyle;
  final double width;
  final double height;

  LabeledCheckbox(
      {this.value,
      this.title,
      this.titleStyle,
      this.onChanged,
      this.width,
      this.height = 45});

  @override
  Widget build(BuildContext context) {
    /*return ListTile(
      leading: Checkbox(
        value: value,
        onChanged: onChanged,
//        activeColor: activeColor,
//        checkColor: checkColor,
//        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//        autofocus: autofocus,
//        tristate: tristate,
      ),
      title: Text(title, style: titleStyle,),
      onTap: onChanged != null ? () { onChanged(!value); } : null,
    );*/
    return Container(
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            onChanged(!value);
          },
          child: Row(
            children: [
              Checkbox(
                value: value,
                tristate: false,
                activeColor: Colors.blue,
                onChanged: onChanged,
              ),
              SizedBox(
                width: 4.0,
              ),
              Flexible(
                child: Opacity(
                  opacity: 0.85,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle,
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
