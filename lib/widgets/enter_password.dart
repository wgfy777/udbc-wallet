import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_password_field.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import '../common/global.dart';
import '../common/widget.dart';



class EnterPasswordView extends StatefulWidget {

  TextEditingController? controller;
  final String? hintText;
  final String? title;
  final String? errorText;
  final ValueChanged<String?>? onChanged;
  final TextInputType? textInputType;
  final ValueChanged<String?>? onConfirm;
  final bool? obscureText;

  EnterPasswordView({
    Key? key,
    this.controller,
    this.hintText,
    this.errorText,
    this.title,
    this.onChanged,
    this.textInputType,
    this.obscureText,
    this.onConfirm,
  }) : super(key: key);

  @override
  State createState() => _EnterPasswordViewState();

}

class _EnterPasswordViewState extends State<EnterPasswordView> with AutomaticKeepAliveClientMixin,TickerProviderStateMixin {

  final _passwordTextFieldFocusNode = FocusNode();

  String? text;
  bool _next = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant EnterPasswordView oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    if(widget.controller == null){
      widget.controller = TextEditingController();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(Constant.pagePadding),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.title ?? LanguageLocalizations.of(context)!.password,style: TextStyle(fontSize: 20,fontWeight: FontWeight.w400),),
                      // GestureDetector(
                      //   child: Text(LanguageLocalizations.of(context)!.cancel,style: Constant.subText,),
                      //   onTap: (){
                      //     Navigator.of(context).pop();
                      //     if(widget.onChanged != null){
                      //       widget.onChanged!(null);
                      //     }
                      //   },
                      // ),
                    ],
                  ),
                ),

                Container(
                  margin: EdgeInsets.fromLTRB(15, 20, 15, 10),
                  child: SmartTextField(
                    controller: widget.controller,
                    hintText: widget.hintText ?? LanguageLocalizations.of(context).enter_password,
                    autofocus: true,
                    // hintStyle: TextStyle(color: ColorStyle.mainTextColor,fontSize: 15),
                    onChanged: (value){
                      if(widget.onChanged != null){
                        widget.onChanged!(value);
                      }
                      widget.controller?.text = value ?? "";
                      checkNext();
                    },
                    focusNode: _passwordTextFieldFocusNode,
                    obscureText: true,
                  ),
                ),

                Row(
                  children: [

                    Container(
                      margin: EdgeInsets.only(left: 15),
                      child: Text(widget.errorText??"",style: TextStyle(fontSize: 14,color: ColorStyle.red),),
                    ),

                    // Expanded(child: Container()),
                    //
                    // Container(
                    //   margin: EdgeInsets.only(right: 15),
                    //   child: GestureDetector(
                    //     child: Text(LanguageLocalizations.of(context).forget_password,style: Constant.subText,),
                    //     onTap: (){
                    //       Navigator.of(context).pushNamed("find_payment_password");
                    //     },
                    //   ),
                    // ),

                  ],
                ),


                Container(
                  margin: EdgeInsets.only(left: 15,right: 15),
                  child: Row(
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
                            child: MainButton(LanguageLocalizations.of(context).confirm,onTap: _next ? () {
                              if(widget.onConfirm != null){
                                widget.onConfirm!(widget.controller!.text);
                              }
                            } : null,borderRadius: BorderRadius.circular(50)),
                          )
                      ),
                    ],
                  ),
                ),

                // Container(
                //     width: double.infinity,
                //     height: Constant.buttonHeight,
                //     margin: EdgeInsets.only(top: 50,bottom: 20),
                //     alignment: Alignment.center,
                //     child: CupertinoButton(
                //       color: ColorStyle.submitButtonColor,
                //       minSize: double.infinity,
                //       disabledColor: ColorStyle.submitButtonDisableColor,
                //       borderRadius: BorderRadius.circular(Constant.buttonRadius),
                //       child: Text(LanguageLocalizations.of(context)!.confirm,),
                //       onPressed: _next ? () {
                //         if(widget.onConfirm != null){
                //           widget.onConfirm!(text);
                //         }
                //       } : null,
                //     )
                // ),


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
      _next = widget.controller!.text.length > 0;
    });
  }



}
