import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/firebase_core.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/states/profile_change_notifier.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';


typedef RequestFirebaseSmsCallback(String verificationId);

class Authorization{

  static Authorization? _instance;

  Authorization._internal();

  static Authorization? getInstance() {
    if (_instance == null) {
      _instance = Authorization._internal();
    }

    return _instance;
  }


  void onSignInWithFacebook(BuildContext context) async {
    showLoading(context);
    try {
      // final result = await FacebookAuth.instance.login();
      // if(result != null){
      //   print("result "+result.toString());
      //   switch (result.status) {
      //     case LoginStatus.success:
      //       try {
      //         showLoading(context);
      //         var user = await Api(context).loginByFacebook(result.accessToken.token, "");
      //         Provider
      //             .of<UserModel>(context, listen: false)
      //             .user = user;
      //         // 返回
      //         Navigator.of(context).pop();
      //         _loginSuccess(context);
      //       } catch (ex) {
      //         //登录失败则提示
      //         Navigator.of(context).pop();
      //         showError(context, ex?.message);
      //       }
      //       break;
      //     case LoginStatus.failed:
      //       Navigator.of(context).pop();
      //       showError(context, result.message);
      //       break;
      //     default:
      //       Navigator.of(context).pop();
      //       break;
      //   }
      // }else{
      //   Navigator.of(context).pop();
      // }
    } catch (ex) {
      //登录失败则提示
      print("ex "+ex.toString());
      Navigator.of(context).pop();
      showError(context, ex?.toString());
    }
  }

  void onSignInWithGoogle(BuildContext context) async {
    showLoading(context);
    // try {
    //   final GoogleSignIn googleSignIn = GoogleSignIn();
    //   final GoogleSignInAccount googleUser = await googleSignIn.signIn();
    //   final GoogleSignInAuthentication googleAuth = await googleUser
    //       .authentication;
    //   var user = await Api(context).loginByGoogle(googleAuth.idToken, "");
    //   Provider
    //       .of<UserModel>(context, listen: false)
    //       .user = user;
    //   // 返回
    //   Navigator.of(context).pop();
    //   _loginSuccess(context);
    // } catch (ex) {
    //   Navigator.of(context).pop();
    //   showError(context, LanguageLocalizations.of(context).failed_operation);
    // }
  }



  void _loginSuccess(BuildContext context) async{
    showSuccess(context, "Login Success");
    await Navigator.of(context).pushNamedAndRemoveUntil("home", (route) => route == null);
  }




}
