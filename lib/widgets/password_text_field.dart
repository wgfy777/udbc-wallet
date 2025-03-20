import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';

import '../common/global.dart';
import '../common/style/common_style.dart';
import '../i10n/localization_intl.dart';


class PasswordTextField extends StatefulWidget {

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
  final TextStyle? hintStyle;

  PasswordTextField({
    Key? key,
    this.controller,
    this.title,
    this.hintText,
    this.onChanged,
    this.onTap,
    this.focusNode,
    this.onSubmitted,
    this.textInputAction,
    this.textInputType = TextInputType.multiline,
    this.textAlign = TextAlign.start,
    this.obscureText = false,
    this.hideLine = false,
    this.autofocus = false,
    this.enabled = true,
    this.hintStyle,
    this.enableInteractiveSelection,
    this.maxLines = 1,
    this.fontSize = 16,
  }) : super(key: key);

  @override
  State createState() => _PasswordTextFieldState();

}

class _PasswordTextFieldState extends State<PasswordTextField> {


  final _textFieldFocusNode = FocusNode();

  var _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // if(widget.controller == null){
    //   widget.controller = TextEditingController();
    // }
    return Container(
      height: 90,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SmartTextField(
            controller: _controller,
            title: LanguageLocalizations.of(context).set_token_password,
            obscureText: true,
            focusNode: _textFieldFocusNode,
            hintText: LanguageLocalizations.of(context).enter_password_not_digits,
            textInputType: TextInputType.visiblePassword,
            onChanged: (value){
              if(widget.onChanged != null){
                widget.onChanged!(value);
              }
            },
          )
        ],
      ),
    );

  }





}
