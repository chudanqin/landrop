import 'package:flutter/services.dart';

class NativeCommunication {

  static const EventChannel _channel = EventChannel('com.example.landrop.file_share');

  // /// 定义一个方法，用于从 iOS 获取文件路径
  // static Future<String?> requestFilePath() async {
  //   try {
  //     // 调用原生方法，'requestFilePath' 是方法名
  //     final String? result = await _channel.invokeMethod('requestFilePath');
  //     return result;
  //   } on PlatformException catch (e) {
  //     print("Error calling native code: '$e'");
  //     return null;
  //   }
  // }
  static Stream<String>? getFilePathStream() {
    return _channel.receiveBroadcastStream().map((event) => event as String);
  }

}