


import 'package:encrypt/encrypt.dart';

import 'func.dart';

class EncryptUtils{

  static final iv = IV.fromLength(16);
  static final encrypter = Encrypter(AES(Key.fromUtf8("SPtEFDewGjBeMxXxEEMWPkNcLWyjsPMy"),mode:AESMode.ecb));

  static String encrypt(String content){
    final encrypted = encrypter.encrypt(content);
    return encrypted.base64;
  }

  static String decrypt(String encrypted){
    final decrypted = encrypter.decrypt64(encrypted);
    return decrypted;
  }



  static String encryptByKey(String content,String key){
    String md5Key = MD5(key);
    final encrypted = Encrypter(AES(Key.fromUtf8(md5Key),mode:AESMode.ecb)).encrypt(content);
    return encrypted.base64;
  }

  static String decryptByKey(String encrypted,String key){
    String md5Key = MD5(key);
    final decrypted = Encrypter(AES(Key.fromUtf8(md5Key),mode:AESMode.ecb)).decrypt64(encrypted);
    return decrypted;
  }

}