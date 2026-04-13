import 'package:hive_flutter/hive_flutter.dart';

class AppStorage {
  static const String boxName = 'addresses_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }
}