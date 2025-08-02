import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomTextField extends StatefulWidget {
  TextEditingController textEditingController;
  String label;
  TextInputType textInputType;

  CustomTextField(
      {this.label,
      this.textEditingController,
      this.textInputType = TextInputType.text});

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: widget.textInputType,
      decoration: InputDecoration(
        //floatingLabelBehavior: FloatingLabelBehavior.auto,
        contentPadding: EdgeInsets.all(0),
        labelText: widget.label,
        labelStyle: TextStyle(fontSize: 16.4, fontWeight: FontWeight.w500),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue[600], width: 1.2),
        ),
        //enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.blue[600], width: 1.2)),
      ),
      onChanged: (String value) {},
    );
  }
}
