import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef InputCompleteCallback(String content);

class CellInputWidget extends StatefulWidget {
  final int cellCount;
  final InputType? inputType;
  final InputCompleteCallback? inputCompleteCallback;
  final bool autofocus;
  final BorderRadiusGeometry? borderRadius;
  final Color solidColor;
  final Color strokeColor;
  final Color textColor;
  final double fontSize;
  final String defaultText;

  CellInputWidget(
      {Key? key,
        this.cellCount = 6,
        this.inputType = InputType.number,
        this.autofocus = true,
        this.inputCompleteCallback,
        this.borderRadius,
        this.solidColor = Colors.black87,
        this.strokeColor = Colors.blue,
        this.textColor = Colors.black87,
        this.fontSize = 22,
        this.defaultText = "",
      })
      : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _CellInputWidgetState();
  }
}

enum InputType {
  password,
  number,
  text,
}

class _CellInputWidgetState extends State<CellInputWidget> {
  String _inputStr = "";


  final TextEditingController _controller = new TextEditingController();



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
    return new Container(
      height: 80,
      child: Stack(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: getCells(),
          ),
          Container(
            height: 50,
            width: double.infinity,
            child: TextField(
              controller: _controller,
              keyboardType: _keyboardType(),
              enableInteractiveSelection: false,
              inputFormatters: [LengthLimitingTextInputFormatter(widget.cellCount)],
              decoration: InputDecoration(border: InputBorder.none),
              cursorWidth: 0,
              style: TextStyle(color: Colors.transparent),
              autofocus: widget.autofocus,
              onChanged: (v) {
                setState(() {
                  _inputStr = _controller.text;
                });
//                if (_controller.text.length == _cellCount) {
                  if (widget.inputCompleteCallback != null) {
                    widget.inputCompleteCallback!(_controller.text);
                  }
//                }
              },
            ),
          ),
        ],
      ),
    );
  }

  String getIndexStr(int index) {
    if (_inputStr.isEmpty) return "";
    if (_inputStr.length > index) {
      if (widget.inputType == InputType.password) {
        return "●";
      } else {
        return _inputStr[index];
      }
    } else {
      return "";
    }
  }

  TextInputType _keyboardType() {
    if (widget.inputType == InputType.number) {
      return TextInputType.number;
    } else if (widget.inputType == InputType.password) {
      return TextInputType.number;
    } else {
      return TextInputType.text;
    }
  }

  List<Widget> getCells() {
    var cells = <Widget>[];
    for (var i = 0; i < widget.cellCount; i++) {
      cells.add(Expanded(
        flex: 1,
        child: Center(
          child: Container(
            height: 50,
            alignment: Alignment.center,
            child: Text(
              getIndexStr(i),
              style: TextStyle(
                  fontSize: widget.fontSize,
                  color: widget.textColor,
                  fontWeight: FontWeight.w600),
            ),
            decoration: BoxDecoration(
                color: widget.solidColor,
                border: Border.all(width: 1, color: widget.strokeColor),
                borderRadius: widget.borderRadius),
          ),
        ),
      ));
      if( i < widget.cellCount - 1){
        cells.add(Container(width: 10,));
      }
    }

    return cells;
  }

  Color getBoarderColor(int index) {
    if (_inputStr == null || _inputStr.isEmpty) {
      if (index == 0) {
        return widget.strokeColor;
      } else {
        return widget.solidColor;
      }
    } else {
      if (index == _inputStr.length) {
        return widget.strokeColor;
      } else {
        return widget.solidColor;
      }
    }
  }
}