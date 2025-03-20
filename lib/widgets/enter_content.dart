import 'dart:io';

import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../common/style/common_style.dart';


class EnterContentView extends StatefulWidget {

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

  EnterContentView({
    Key? key,
    this.controller,
    this.hintText,
    this.errorText,
    this.content,
    this.title,
    this.textInputType,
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
  State createState() => _EnterContentViewState();

}

class _EnterContentViewState extends State<EnterContentView> with AutomaticKeepAliveClientMixin,TickerProviderStateMixin {


  String? text;
  TextEditingController? _controller;
  bool _showFace = false;
  bool _next = false;
  var emojiSet = defaultEmojiSet.sublist(0,1);

  @override
  void initState() {
    if(widget.controller != null){
      _controller = widget.controller!;
    }else{
      _controller = TextEditingController();
    }
    _controller!.addListener(() {
      checkNext();
    });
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
    return Container(
      height: _showFace ? 330 : 80,
      child: Column(
        children: [
          Container(
            height: 80,
            padding: EdgeInsets.all(15),
            color: ColorStyle.gray,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                          color: ColorStyle.white,
                          borderRadius: BorderRadius.circular(5)
                      ),
                      padding: EdgeInsets.only(left: 10,right: 10),
                      child: SmartTextField(
                        controller: _controller,
                        hintText: widget.hintText,
                        obscureText: widget.obscureText,
                        textInputType: widget.textInputType,
                        autofocus: widget.autofocus,
                        focusNode: widget.focusNode,
                        onTap: widget.onTap,
                        hideLine: true,
                        maxLines: 1,
                        onChanged: (value){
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
                    )
                ),

                GestureDetector(
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.only(top: 5,bottom: 5,right: 15,left: 15),
                    child: Image.asset("images/icon_moment_face.png",color: _showFace ? ColorStyle.actionBlue : ColorStyle.mainTextColor,),
                  ),
                  onTap: (){
                    setState(() {
                      _showFace = !_showFace;
                    });
                  },
                ),


                Container(
                  padding: EdgeInsets.only(top: 5,bottom: 5,right: 5),
                  child: SmartButton(
                    text: LanguageLocalizations.of(context).send,
                    backgroundColor:_next ? ColorStyle.themeColor : ColorStyle.themeColor.withAlpha(150),
                    textColor: ColorStyle.white,
                    radius: 10,
                    onPressed: _next ? () {
                      if(widget.authPop == true){
                        Navigator.of(context).pop();
                      }
                      if(widget.onConfirm != null){
                        widget.onConfirm!(_controller?.text);
                      }
                    } : null,
                  ),
                ),


              ],
            ),
          ),
          if(_showFace)Container(
            height: 250,
            width: double.infinity,
            child: EmojiPicker(
              textEditingController: _controller,
              config: Config(
                height: 256,
                checkPlatformCompatibility: true,
                emojiSet: emojiSet,
                emojiViewConfig: EmojiViewConfig(
                  emojiSizeMax: 28 * (Platform.isIOS ?  1.20 : 1.0),
                  columns: 7,
                  backgroundColor: ColorHolder.background,
                ),
                viewOrderConfig: ViewOrderConfig(
                  top: EmojiPickerItem.categoryBar,
                  middle: EmojiPickerItem.emojiView,
                ),
                skinToneConfig: SkinToneConfig(
                    dialogBackgroundColor:Colors.white,
                    indicatorColor: Colors.grey,
                ),
                categoryViewConfig: CategoryViewConfig(
                  initCategory: Category.SMILEYS,
                  indicatorColor: ColorStyle.themeLightColor,
                  iconColor: Colors.grey,
                  iconColorSelected: ColorStyle.themeLightColor,
                  backspaceColor: ColorStyle.themeLightColor,
                ),
                bottomActionBarConfig: BottomActionBarConfig(
                  enabled: false
                ),
              ),
            ),
          )
        ],
      ),
    );

  }

  @override
  bool get wantKeepAlive => true;


  void checkNext(){
    setState(() {
      _next = (_controller!.text.length > 0) || widget.checkEmpty == false;
    });
  }



}
