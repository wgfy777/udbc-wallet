import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import '../common/style/common_style.dart';


class EnterNumberView extends StatefulWidget {

  TextEditingController? controller;
  final String? hintText;
  final String? title;
  final TextInputType? textInputType;
  final ValueChanged<String?>? onConfirm;
  final bool? obscureText;

  EnterNumberView({
    Key? key,
    this.controller,
    this.hintText,
    this.title,
    this.textInputType,
    this.obscureText,
    this.onConfirm,
  }) : super(key: key);

  @override
  State createState() => _EnterNumberViewState();

}

class _EnterNumberViewState extends State<EnterNumberView> with AutomaticKeepAliveClientMixin,TickerProviderStateMixin {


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
  Widget build(BuildContext context) {
    if(widget.controller == null){
      widget.controller = TextEditingController();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(Constant.pagePadding),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.title ?? LanguageLocalizations.of(context)!.password,style: TextStyle(fontSize: 20,fontWeight: FontWeight.bold),),
                  GestureDetector(
                    child: Text(LanguageLocalizations.of(context)!.cancel,style: Constant.subText,),
                    onTap: (){
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),


              Container(
                margin: EdgeInsets.fromLTRB(20, 40, 20, 10),
                child: SmartTextField(
                  controller: widget.controller,
                  onChanged: (value){
                    if(value == null || value.length == 0){
                      text = "";
                      widget.controller!.text = "";
                      setState(() {
                        widget.controller!.selection = TextSelection.fromPosition(TextPosition(offset:widget.controller!.text.length));
                      });
                      checkNext();
                      return;
                    }
                    if(double.tryParse(value!) == null){
                      widget.controller?.text = text!;
                      widget.controller?.selection = TextSelection.fromPosition(TextPosition(offset:widget.controller!.text.length));
                      return;
                    }
                    text = value;
                    checkNext();
                  },
                  textInputType: TextInputType.number,
                ),
              ),



              Container(
                  width: double.infinity,
                  height: Constant.buttonHeight,
                  margin: EdgeInsets.only(top: 50,bottom: 20),
                  alignment: Alignment.center,
                  child: CupertinoButton(
                    color: ColorStyle.submitButtonColor,
                    minSize: double.infinity,
                    disabledColor: ColorStyle.submitButtonDisableColor,
                    borderRadius: BorderRadius.circular(Constant.buttonRadius),
                    child: Text(LanguageLocalizations.of(context)!.confirm,),
                    onPressed: _next ? () {
                      Navigator.of(context).pop();
                      if(widget.onConfirm != null){
                        widget.onConfirm!(text);
                      }
                    } : null,
                  )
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
      _next = (text!.length > 0);
    });
  }



}
