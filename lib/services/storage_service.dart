import 'package:hive/hive.dart';
import '../app/constants/app_constants.dart';

class StorageService {
  /// Widget tests use an in-memory store so no disk IO runs in fake async.
  static bool testMode = false;
  static final Map<String, dynamic> _memory = {};
  static void clearMemory() => _memory.clear();

  Box<dynamic> get box => Hive.box<dynamic>(AppConstants.hiveBox);

  T get<T>(String key, T fallback) {
    final v = testMode ? _memory[key] : box.get(key, defaultValue: fallback);
    return v is T ? v : fallback;
  }

  Future<void> put(String key, dynamic value) {
    if (testMode) {
      _memory[key] = value;
      return Future<void>.value();
    }
    return box.put(key, value);
  }
}
