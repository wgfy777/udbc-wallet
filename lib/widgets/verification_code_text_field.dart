import 'package:FlutterProject/widgets/countdown.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import '../common/style/common_style.dart';
import '../i10n/localization_intl.dart';


typedef OnVerificationCodeClick = Future<void> Function(_VerificationCodeTextFieldState textField);

class VerificationCodeTextField extends StatefulWidget {

  TextEditingController? controller;
  final String? hintText;
  ValueChanged<String?>? onChanged;
  OnVerificationCodeClick? onGetVerificationCode;

  VerificationCodeTextField({
    Key? key,
    this.controller,
    this.hintText,
    this.onChanged,
    this.onGetVerificationCode,
  }) : super(key: key);


  @override
  State createState(){
    return _VerificationCodeTextFieldState();
  }

}

class _VerificationCodeTextFieldState extends State<VerificationCodeTextField>{

  String _text = "";
  bool _showCountDown = false;


  void startTime(){
    setState(() {
      _showCountDown = true;
    });
  }

  void stopTime(){
    setState(() {
      _showCountDown = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if(widget.controller == null){
      widget.controller = TextEditingController();
    }
    return Container(
      height: 48,
      padding: EdgeInsets.only(left: 15,right: 15),
      decoration: BoxDecoration(
          border: Border.all(color: ColorStyle.lineColor,width: 1),
          borderRadius: BorderRadius.circular(5)
      ),
      child: Row(
        children: [
          Expanded(
              child: TextField(
                onChanged: (value){
                  setState(() {
                    _text = value;
                  });
                  if(widget.onChanged != null){
                    widget.onChanged!(value);
                  }
                },
                controller: widget.controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    contentPadding: EdgeInsets.only(top: 0,bottom: 2),
                    border: InputBorder.none,
                    hintText: widget.hintText ?? "",
                    hintStyle: Constant.hintText
                ),
              )
          ),

          GestureDetector(
            child: _text.length > 0 ? Container(child: Image.asset("images/icon_clean.png") ,margin: EdgeInsets.only(right: widget.onGetVerificationCode!= null ? 10 : 0),): Container(),
            onTap: (){
              widget.controller?.clear();
              setState(() {
                _text = "";
              });
            },
          ),


          if(!_showCountDown && widget.onGetVerificationCode!= null) Container(
            child: GestureDetector(
              child: Text(LanguageLocalizations.of(context)!.get_verification_code,style: Constant.orangeText,),
              onTap:(){
                if(widget.onGetVerificationCode != null){
                  widget.onGetVerificationCode!(this);
                }
              },
            ),
          ),

          if(_showCountDown && widget.onGetVerificationCode!= null) CountDownWidget(
            onFinish: (){
              setState(() {
                _showCountDown = false;
              });
            },
          )

        ],
      ),
    );

  }




}
