import 'dart:async';

import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:flutter/material.dart';

import '../common/style/common_style.dart';

class CountDownWidget extends StatefulWidget {

  final VoidCallback? onFinish;

  CountDownWidget({Key? key, this.onFinish}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _CountDownWidgetState();
  }
}

class _CountDownWidgetState extends State<CountDownWidget> {

  Timer? _timer;
  int _second = 60;


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 1), (callback) {
      if (_second == 0) {
        setState(() {
          _second = 60;
        });
        _timer?.cancel();
        if (widget.onFinish != null) {
          widget.onFinish!();
        }
      } else {
        setState(() {
          _second = _second - 1;
        });
      }
    });
  }

  @override
  void dispose() {
    if (_timer != null && _timer?.isActive == true) {
      _timer?.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text("${_second}${LanguageLocalizations.of(context)!.second}", style: TextStyle(color: ColorStyle.subTextColor),);
  }
}