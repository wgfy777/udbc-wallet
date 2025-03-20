import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import '../common/style/common_style.dart';
import '../common/widget.dart';


class EnterTextView extends StatefulWidget {

  TextEditingController? controller;
  final String? hintText;
  final String? title;
  final String? content;
  final String? errorText;
  final TextInputType? textInputType;
  final ValueChanged<String?>? onConfirm;
  final GestureTapCallback? onTap;
  final FocusNode? focusNode;
  final bool? obscureText;
  final bool? authPop;
  final bool? autofocus;
  final int? limit;
  final bool? checkEmpty;

  EnterTextView({
    Key? key,
    this.controller,
    this.hintText,
    this.errorText,
    this.content,
    this.title,
    this.textInputType = TextInputType.text,
    this.obscureText,
    this.onConfirm,
    this.onTap,
    this.focusNode,
    this.limit,
    this.authPop = true,
    this.autofocus = false,
    this.checkEmpty = true,
  }) : super(key: key);

  @override
  State createState() => _EnterTextViewState();

}

class _EnterTextViewState extends State<EnterTextView> with AutomaticKeepAliveClientMixin,TickerProviderStateMixin {


  String? text;
  bool _next = false;

  @override
  void initState() {
    if(widget.controller == null){
      widget.controller = TextEditingController();
    }
    if(widget.controller != null && widget.content != null){
      widget.controller?.text = widget.content!;
    }
    super.initState();
  }

  @override
  void dispose() {
    if(widget.controller != null){
      widget.controller?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(Constant.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(widget.title ?? LanguageLocalizations.of(context)!.password,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold,fontFamily: Global.fontFamily),textAlign: TextAlign.center,),

              Container(
                margin: EdgeInsets.fromLTRB(0, 40, 0, 10),
                child: SmartTextField(
                  controller: widget.controller,
                  hintText: widget.hintText,
                  obscureText: widget.obscureText,
                  textInputType: widget.textInputType,
                  autofocus: widget.autofocus,
                  focusNode: widget.focusNode,
                  onTap: widget.onTap,
                  maxLines: 1,
                  onChanged: (value){
                    // if(value == null || value.length == 0){
                    //   text = "";
                    //   widget.controller!.text = "";
                    //   setState(() {
                    //     widget.controller!.selection = TextSelection.fromPosition(TextPosition(offset:widget.controller!.text.length));
                    //   });
                    //   checkNext();
                    //   return;
                    // }
                    // if(double.tryParse(value!) == null){
                    //   widget.controller?.text = text!;
                    //   widget.controller?.selection = TextSelection.fromPosition(TextPosition(offset:widget.controller!.text.length));
                    //   return;
                    // }
                    if(widget.limit != null){
                      if(value != null){
                        if(widget.limit! < value.length){
                          setState(() {
                            widget.controller?.text = text!;
                          });
                          return;
                        }
                      }
                    }
                    text = value;
                    checkNext();
                  },
                ),
              ),

              Container(
                margin: EdgeInsets.fromLTRB(15, 0, 15, 0),
                alignment: Alignment.centerLeft,
                child: Text(widget.errorText??"",style: TextStyle(fontSize: 14,color: ColorStyle.red),),
              ),

              Row(
                children: [
                  Expanded(
                      child: Container(
                        width: double.infinity,
                        height: Constant.buttonHeight,
                        margin: EdgeInsets.only(top: 20,bottom: 20),
                        alignment: Alignment.center,
                        child: SubButton(LanguageLocalizations.of(context).cancel, onTap: (){
                          Navigator.of(context).pop();
                        },borderRadius: BorderRadius.circular(50)),
                      )
                  ),
                  Container(width: 20,),

                  Expanded(
                      child: Container(
                        width: double.infinity,
                        height: Constant.buttonHeight,
                        margin: EdgeInsets.only(top: 20,bottom: 20),
                        alignment: Alignment.center,
                        child: MainButton(LanguageLocalizations.of(context)!.confirm,onTap: _next ? () {
                          if(widget.authPop == true){
                            Navigator.of(context).pop();
                          }
                          if(widget.onConfirm != null){
                            widget.onConfirm!(text);
                          }
                        } : null,borderRadius: BorderRadius.circular(50)),
                      )
                  ),
                ],
              ),


            ],
          ),
        )
      ],
    );

  }

  @override
  bool get wantKeepAlive => true;


  void checkNext(){
    setState(() {
      _next = (text!.length > 0) || widget.checkEmpty == false;
    });
  }



}
