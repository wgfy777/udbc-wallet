// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../widgets/push/firebase_push.dart';

class FirebaseCore{

  static FirebaseCore? _instance;


  static FirebaseCore? getInstance() {
    if (_instance == null) {
      _instance = FirebaseCore();
    }

    return _instance;
  }


  Future<void> init() async{
    // await Firebase.initializeApp();
  }




}