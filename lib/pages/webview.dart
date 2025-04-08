import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../i10n/localization_intl.dart';
import '../widgets/appbar.dart';

class WebViewScreen extends StatefulWidget {

  WebViewScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  _WebViewScreenState createState() => new _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> with WidgetsBindingObserver {

  WebViewController? _webviewController;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _webviewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xfff9f9f9))
      ..runJavaScript('''
        // 方法1：强制所有 <pre> 换行
        var style = document.createElement('style');
        style.innerHTML = 'pre { white-space: pre-wrap !important; overflow-x: auto !important; }';
        document.head.appendChild(style);
        
        // 方法2：或者直接修改所有 <pre> 的样式
        document.querySelectorAll('pre').forEach((pre) => {
          pre.style.whiteSpace = 'pre-wrap';
          pre.style.overflowX = 'auto';
        });
      ''')
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {

          },
          onPageStarted: (String url) {
            print('Page started loading: $url');
          },
          onPageFinished: (String url) {
            print('Page finished loading: $url');
            setState(() {
              _loading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.arguments?['url']));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return new Scaffold(
      appBar:Appbar(title: _loading ? LanguageLocalizations.of(context)!.loading : widget.arguments?['title']).init(context),
      body: WebViewWidget(controller: _webviewController!,),
    );
  }
}