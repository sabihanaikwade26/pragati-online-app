import 'package:flutter/material.dart';

class woopayment extends StatefulWidget {
  const woopayment({Key key}) : super(key: key);

  @override
  State<woopayment> createState() => _woopaymentState();
}

class _woopaymentState extends State<woopayment> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment'),
        leading: Icon(Icons.arrow_back_ios_outlined),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text('Woocomerce')],
      ),
    );
  }
}
