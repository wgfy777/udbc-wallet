

import 'package:FlutterProject/common/country_code.dart';
import 'package:flutter/material.dart';

typedef CompleteCallback(String code);

class CountryCodeWidget extends StatefulWidget {

  final String countryCode;
  final CompleteCallback? completeCallback;

  CountryCodeWidget({
    Key? key,
    this.countryCode = '+1',
    this.completeCallback
  }) : super(key: key);

  @override
  _CountryCodeWidgetState createState() => new _CountryCodeWidgetState();
}

class _CountryCodeWidgetState extends State<CountryCodeWidget> {

  TextEditingController _keyController = new TextEditingController();
  FocusNode _keyFocusNode = FocusNode();


  @override
  void initState() {
    super.initState();
    _keyFocusNode.addListener(() {
      // setState(() {
      //   widget.countryCode = _keyController.text;
      // });
    });
  }

  @override
  Widget build(BuildContext context) {
    var items = CountryCode.items.where((item) {
      return item['dial_code'].toString().indexOf(_keyController.text) >= 0 || item['name'].toString().indexOf(_keyController.text) >= 0;
    }).toList();
    return ListView.builder(
        itemCount: items.length + 1,
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return TextField(
                focusNode: _keyFocusNode,
                controller: _keyController,
                style: TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search),
                )
            );
          } else {
            var item = items[index-1];
            return new ListTile(
              leading: Icon(widget.countryCode == item['dial_code'] ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              title: Flex(
                direction: Axis.horizontal,
                children: <Widget>[
                  Image.asset("images/flags/${item['code']}.png", width: 45,),
                  Padding(
                    padding: EdgeInsets.only(left: 10),
                    child: Container(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          new Text(item['dial_code'], style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
                          new Text(item['name'], style: TextStyle(fontSize: 12, color: Colors.black54),)
                        ],
                      ),
                    ),
                  )
                ],
              ),
              onTap: () async {
                if (widget.completeCallback != null) {
                  widget.completeCallback!(item['dial_code']);
                }
              },
            );
          }
        }
    );
  }
}