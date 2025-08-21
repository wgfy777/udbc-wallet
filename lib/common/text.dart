

class TextUtils{


  static bool isEmpty(String? str){
    if(str == null){
      return true;
    }
    return str.trim().length == 0;
  }

  static bool isEthereumAddress(String? address) {
    if(address == null)return false;
    final RegExp ethereumAddressRegex = RegExp(r'^0x[a-fA-F0-9]{40}$');
    return ethereumAddressRegex.hasMatch(address);
  }

  static String simplifyAddress(String? address,{int? decimal}) {
    if(address == null)return "";
    if(address.trim().isEmpty)return "";
    if(decimal != null){
      return "${address.substring(0,8)}...${address.substring(address.length - 8,address.length)}";
    }
    return "${address.substring(0,6)}...${address.substring(address.length - 6,address.length)}";
  }

  static String simplifyAddress2(String? address) {
    if(address == null)return "";
    if(address.trim().isEmpty)return "";
    return "${address.substring(0,6)}...${address.substring(address.length - 6,address.length)}";
  }

  static String simplifyAddress3(String? address) {
    if(address == null)return "";
    if(address.trim().isEmpty)return "";
    return "${address.substring(0,4)}...${address.substring(address.length - 6,address.length)}";
  }

  static List<int> hexStringToByteArray(String hexString) {
    // 去除可能包含的前缀 "0x"
    if (hexString.startsWith('0x')) {
      hexString = hexString.substring(2);
    }

    // 确保字符串长度为偶数
    if (hexString.length % 2 != 0) {
      throw Exception('Invalid hex string');
    }

    // 将每两个字符转换为一个字节
    List<int> byteArray = [];
    for (int i = 0; i < hexString.length; i += 2) {
      String byte = hexString.substring(i, i + 2);
      byteArray.add(int.parse(byte, radix: 16));
    }

    return byteArray;
  }

  static String formatPrice(double? price) {
    // 处理null值
    if (price == null) {
      return '0';
    }

    // 处理非数字值（如double.infinity, double.nan）
    if (price.isNaN || price.isInfinite) {
      return '0';
    }

    // 处理负数（按绝对值处理，然后添加负号）
    bool isNegative = price < 0;
    price = price.abs();

    String formatted;
    if (price >= 10) {
      formatted = price.toStringAsFixed(2); // 大于10保留两位
    } else if (price >= 1) {
      formatted = price.toStringAsFixed(2); // 1-10保留两位
    } else if (price >= 0.1) {
      formatted = price.toStringAsFixed(3); // 0.1-1保留三位
    } else if (price >= 0.01) {
      formatted = price.toStringAsFixed(4); // 0.01-0.1保留四位
    } else if (price >= 0.001) {
      formatted = price.toStringAsFixed(5); // 0.001-0.01保留五位
    } else {
      formatted = price.toStringAsFixed(6); // 小于0.001保留六位
    }

    // 去除小数点后多余的0
    formatted = formatted.replaceAll(RegExp(r'0+$'), '');
    formatted = formatted.replaceAll(RegExp(r'\.$'), '');

    // 恢复负号
    if (isNegative) {
      formatted = '-$formatted';
    }

    return formatted.isEmpty ? '0' : formatted;
  }

  static List<int> hexToBytes(String hexString) {
    if (hexString.startsWith('0x')) {
      hexString = hexString.substring(2);
    }
    final bytes = <int>[];
    for (var i = 0; i < hexString.length; i += 2) {
      final hex = hexString.substring(i, i + 2);
      final byte = int.parse(hex, radix: 16);
      bytes.add(byte);
    }
    return bytes;
  }

  static String byteToHex(List<int> bytes) {
    StringBuffer sb = StringBuffer();
    for (int i = 0; i < bytes.length; i++) {
      sb.write('${bytes[i].toRadixString(16).padLeft(2, '0')}');
    }
    return sb.toString();
  }

  static String copyToLength(int length,String? text){
    String content = "";
    for(int i=0;i<length;i++){
      content = content + (text ?? "");
    }
    return content;
  }

  static bool isNumber(String? value) {
    if (isEmpty(value)) {
      return false;
    }
    return num.tryParse(value!) != null;
  }

}