import 'package:hive_ce_flutter/hive_flutter.dart';

import '../constants/hive_boxes.dart';
import '../error/exceptions.dart';

/// Initializes Hive local NoSQL storage on device startup, opens all ROTA
/// boxes defined in [HiveBoxes], and provides typed box accessors and reset
/// utilities for offline-first persistence and testing.
class HiveInitService {
  /// Initializes Hive and opens every box declared in [HiveBoxes.allBoxNames].
  ///
  /// When [testPath] is provided, uses [Hive.init] directly without invoking
  /// `path_provider` so unit tests can run deterministically in isolation.
  Future<void> initHive({String? subDir, String? testPath}) async {
    try {
      if (testPath != null && testPath.trim().isNotEmpty) {
        Hive.init(testPath);
      } else {
        await Hive.initFlutter(subDir);
      }

      for (final String boxName in HiveBoxes.allBoxNames) {
        if (!Hive.isBoxOpen(boxName)) {
          await Hive.openBox<dynamic>(boxName);
        }
      }
    } catch (error) {
      throw LocalCacheException(
        'Failed to initialize Hive storage: $error',
      );
    }
  }

  Box<dynamic> _getOpenBox(HiveBoxes box) {
    if (!Hive.isBoxOpen(box.boxName)) {
      throw LocalCacheException(
        'Hive box "${box.boxName}" is not open. Call initHive() first.',
      );
    }
    return Hive.box<dynamic>(box.boxName);
  }

  /// Open box storing student accounts keyed by user ID.
  Box<dynamic> get usersBox => _getOpenBox(HiveBoxes.users);

  /// Open box storing academic courses keyed by course ID.
  Box<dynamic> get coursesBox => _getOpenBox(HiveBoxes.courses);

  /// Open box storing published lecture notes keyed by note ID.
  Box<dynamic> get notesBox => _getOpenBox(HiveBoxes.notes);

  /// Open box storing bookmarked note IDs keyed by user ID.
  Box<dynamic> get savedNotesBox => _getOpenBox(HiveBoxes.savedNotes);

  /// Open box storing course discussion posts keyed by post ID.
  Box<dynamic> get discussionsBox => _getOpenBox(HiveBoxes.discussions);

  /// Open box storing OCR correction objections keyed by objection ID.
  Box<dynamic> get objectionsBox => _getOpenBox(HiveBoxes.objections);

  /// Open box storing local notifications keyed by notification ID.
  Box<dynamic> get notificationsBox => _getOpenBox(HiveBoxes.notifications);

  /// Open box storing pending upload drafts keyed by draft ID.
  Box<dynamic> get draftsBox => _getOpenBox(HiveBoxes.draft);

  /// Safely clears all records across every open ROTA Hive box.
  Future<void> clearAllBoxes() async {
    try {
      for (final String boxName in HiveBoxes.allBoxNames) {
        if (Hive.isBoxOpen(boxName)) {
          await Hive.box<dynamic>(boxName).clear();
        }
      }
    } catch (error) {
      throw LocalCacheException(
        'Failed to clear Hive boxes: $error',
      );
    }
  }

  /// Closes all open ROTA Hive boxes.
  Future<void> closeAllBoxes() async {
    try {
      for (final String boxName in HiveBoxes.allBoxNames) {
        if (Hive.isBoxOpen(boxName)) {
          await Hive.box<dynamic>(boxName).close();
        }
      }
    } catch (error) {
      throw LocalCacheException(
        'Failed to close Hive boxes: $error',
      );
    }
  }
}
