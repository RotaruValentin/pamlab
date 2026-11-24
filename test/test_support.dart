import 'dart:convert';

import 'package:pamlab/data/storage/app_storage.dart';

class MemoryStorage implements AppStorage {
  Map<String, dynamic>? data;
  bool failWrites = false;
  @override
  Future<Map<String, dynamic>?> read() async => data == null
      ? null
      : jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  @override
  Future<void> write(Map<String, dynamic> data) async {
    if (failWrites) throw Exception('Disk unavailable');
    this.data = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  }
}
