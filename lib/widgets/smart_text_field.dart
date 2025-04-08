import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

import '../common/style/common_style.dart';
import '../i10n/localization_intl.dart';


class SmartTextField extends StatefulWidget {

  final TextEditingController? controller;
  final String? hintText;
  final String? title;
  final ValueChanged<String?>? onChanged;
  final ValueChanged<String?>? onSubmitted;
  final GestureTapCallback? onTap;
  final TextInputType? textInputType;
  final TextInputAction? textInputAction;
  final TextAlign? textAlign;
  final bool? obscureText;
  final bool? hideLine;
  final bool? autofocus;
  final bool? enableInteractiveSelection;
  final bool enabled;
  final int? maxLines;
  final FocusNode? focusNode;
  final double? fontSize;
  final int? maxLength;
  final TextStyle? hintStyle;
  final TextStyle? style;

  SmartTextField({
    Key? key,
    this.controller,
    this.title,
    this.hintText,
    this.onChanged,
    this.onTap,
    this.focusNode,
    this.onSubmitted,
    this.textInputAction,
    this.textInputType = TextInputType.emailAddress,
    this.textAlign = TextAlign.start,
    this.obscureText = false,
    this.hideLine = false,
    this.autofocus = false,
    this.enabled = true,
    this.hintStyle,
    this.style,
    this.maxLength,
    this.enableInteractiveSelection,
    this.maxLines = 1,
    this.fontSize = 16,
  }) : super(key: key);

  @override
  State createState() => _SmartTextFieldState();

}

class _SmartTextFieldState extends State<SmartTextField> {

  String _text = "";
  FocusNode? focusNode;
  bool? obscureText;
  bool? hasFocus;
  late TextEditingController? _controller;

  @override
  void initState() {
    if(widget.focusNode != null){
      focusNode = widget.focusNode;
    }else{
      focusNode = FocusNode();
    }
    obscureText = widget.obscureText ?? false;

    _controller = widget.controller;
    if(_controller == null){
      _controller = TextEditingController();
    }
    focusNode?.addListener((){
      setState(() {
        if (focusNode?.hasFocus == true) {
          hasFocus = true;
          print("hasFocus ${hasFocus}");
        } else {
          hasFocus = false;
          print("hasFocus ${hasFocus}");
        }
      });
    });


    super.initState();
  }

  @override
  void dispose() {
    _controller?.dispose();
    focusNode?.unfocus();
    focusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // if(widget.controller == null){
    //   widget.controller = TextEditingController();
    // }
    return Container(

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if(!TextUtils.isEmpty(widget.title))Container(
            height: 24,
            child: Text(widget.title!,style: TextStyle(color: ColorHolder.text),),
          ),
          if(!TextUtils.isEmpty(widget.title))Container(height: 6,),
          Container(
            padding: widget.hideLine == false ? EdgeInsets.only(left: 15,right: 15) : EdgeInsets.zero,
            decoration: widget.hideLine == false ? BoxDecoration(
                border: Border.all(color: hasFocus == true ? ColorHolder.text : ColorHolder.line,width: Constant.lineHeight),
                borderRadius: BorderRadius.circular(10)
            ) : BoxDecoration(

            ),
            child:Row(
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
                    onTap: widget.onTap,
                    enabled: widget.enabled,
                    style: widget.style ?? TextStyle(fontSize: widget.fontSize ?? 14,color: ColorHolder.text,fontFamily: Global.fontFamily),
                    textAlign: widget.textAlign ?? TextAlign.start,
                    controller: _controller,
                    keyboardType: widget.textInputType,
                    obscureText: obscureText ?? false,
                    maxLines: widget.maxLines,
                    focusNode: focusNode,
                    autofocus: widget.autofocus!,
                    maxLength: widget.maxLength,
                    enableInteractiveSelection: widget.enableInteractiveSelection,
                    textInputAction: widget.textInputAction ?? TextInputAction.newline,
                    onSubmitted: widget.onSubmitted ?? (value){

                    },
                    decoration: InputDecoration(
                        contentPadding: EdgeInsets.only(top: 0,bottom: 0),
                        border: InputBorder.none,
                        hintText: widget.hintText ?? "",
                        hintStyle: widget.hintStyle ?? TextStyle(color: ColorStyle.hintTextColor,fontFamily: Global.fontFamily,fontWeight: FontWeight.w100),
                        counterStyle: TextStyle(color: ColorStyle.subTextColor,fontFamily: Global.fontFamily)
                    ),
                  )
                ),

                // GestureDetector(
                //   child: _text.length > 0 ? Image.asset("images/icon_clean.png") : Container(),
                //   onTap: (){
                //     widget.controller?.clear();
                //     setState(() {
                //       _text = "";
                //     });
                //   },
                // ),

                if (widget.obscureText == true) Container(width: 10,),

                if (widget.obscureText == true) GestureDetector(
                  child: obscureText == false ? Image.asset("images/icon_eye_open.png") : Image.asset("images/icon_eye_close.png") ,
                  onTap: (){
                    setState(() {
                      obscureText = !obscureText!;
                    });
                  },
                ),
              ],
            ),
          ),
          // if(widget.hideLine != true)Container(height: 1,color: ColorStyle.lineColor,)
        ],

      ),
    );

  }



  @override
  bool get wantKeepAlive => true;


}
