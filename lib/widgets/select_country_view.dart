import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../common/country_code.dart';
import '../common/style/common_style.dart';

class SelectCountryView extends StatefulWidget {

  ValueChanged<dynamic>? onValue;

  SelectCountryView({
    Key? key,
    @required this.onValue
  }) : super(key: key);

  @override
  State createState() => _SelectCountryViewState();

}

class _SelectCountryViewState extends State<SelectCountryView> {


  TextEditingController _keyController = new TextEditingController();
  FocusNode _keyFocusNode = FocusNode();
  Map<String,List> _countryMap = {};
  Map<String,List> _selectCountryMap = {};

  @override
  void initState() {
    var items = CountryCode.items.toList();
    var letters = ["A","B","C","D","E","F","G","H","I","J","K","L","N","M","O","P","Q","R","S","T","U","V","W","X","Y","Z"];
    List oftenList = [];
    _countryMap["常用"] = oftenList;
    letters.forEach((element) {
      List item = [];
      items.forEach((country) {
        if(country["dial_code"].toString().contains("+86")
            || country["dial_code"].toString().contains("+852")
            || country["dial_code"].toString().contains("+886") ){
          if(!oftenList.contains(country)){
            oftenList.add(country);
          }
        }
        if(country["name"].toString().substring(0,1) == element){
          item.add(country);
        }
      });
      if(item.isNotEmpty){
        _countryMap[element] = item;
      }
    });

    _selectCountryMap = _countryMap;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      // appBar: new AppBar(
      //   title: new Text(LanguageLocalizations.of(context).select_country_code, style: TextStyle(color: ColorStyle.white, fontSize: 16,fontWeight: FontWeight.bold),),
      //   leading: IconButton(icon: Icon(Platform.isIOS ? Icons.arrow_back_ios : Icons.arrow_back, color: ColorStyle.white,),splashRadius: 20, color: ColorStyle.white,
      //     onPressed: () {
      //       Navigator.of(context).pop();
      //     },),
      //   backgroundColor: ColorStyle.themeColor,
      // ),
        body:Column(
          children: [
            Container(
              margin: EdgeInsets.all(Constant.pagePadding),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: ColorStyle.lineColor,
              ),
              child: TextField(
                  controller: _keyController,
                  style: TextStyle(fontSize: 16),
                  onChanged: (value){
                    _searchCountry(value.toLowerCase());
                  },
                  decoration: InputDecoration(
                      prefixIcon: Image.asset("images/icon_search.png"),
                      hintText: LanguageLocalizations.of(context)!.search_for_country,
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: ColorStyle.hintTextColor)
                  )
              ),
            ),
            Expanded(child: ListView.builder(
                itemCount: _selectCountryMap.length,
                itemBuilder: (BuildContext context, int index) {
                  List<String> keys = _selectCountryMap.keys.toList();
                  var item = _selectCountryMap[keys[index]];
                  return ListTile(
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(keys[index],style: TextStyle(fontSize: 16,color: ColorStyle.hintTextColor),),
                        ListView.builder(
                            itemCount: item?.length,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (BuildContext context,int i){
                              var country = item?[i];
                              return GestureDetector(
                                onTap: (){
                                  if(widget.onValue != null){
                                    widget.onValue!(country);
                                  }
                                  Navigator.of(context).pop();
                                },
                                child: Container(
                                  padding: EdgeInsets.only(top: 15,bottom: 15),
                                  color: ColorStyle.white,
                                  child: Row(
                                    children: [
                                      CachedNetworkImage(
                                        width: 40,
                                        height: 30,
                                        fit: BoxFit.fitHeight,
                                        imageUrl: "https://flagpedia.net/data/flags/normal/${country['code'].toLowerCase()}.png",
                                        // placeholder: (context, url) => Image.asset("images/default_head.png"),
                                        errorWidget: (context, url, error) => Icon(Icons.error),
                                      ),
                                      Expanded(child: Container(
                                        margin: EdgeInsets.only(left: 20),
                                        child: Text(country['name'], style: TextStyle(fontSize: 16, color: ColorStyle.mainTextColor),),
                                      )),
                                      Text(country['dial_code'], style: TextStyle(fontSize: 16, color: ColorStyle.subTextColor),)
                                    ],
                                  ),
                                ),
                              );
                            })
                      ],
                    ),
                  );
                }
            ))
          ],
        )
    );
  }

  void _searchCountry(text){
    Map<String,List> tempCountryMap = {};
    _countryMap.forEach((key, value) {
      List list = [];
      value.forEach((element) {
        if(element['dial_code'].toString().toLowerCase().indexOf(_keyController.text.toLowerCase()) >= 0 || element['name'].toString().toLowerCase().indexOf(_keyController.text.toLowerCase()) >= 0){
          list.add(element);
        }
      });
      if(list.isNotEmpty){
        tempCountryMap[key] = list;
      }
    });
    setState(() {
      _selectCountryMap = tempCountryMap;
    });
  }

}
