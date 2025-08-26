// Décide du moteur en fonction de la plateforme.
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'connection_io.dart' if (dart.library.html) 'stub.dart';
import 'connection_web.dart' if (dart.library.io) 'stub.dart';

/// Point d’entrée unique utilisé par AppDatabase (database.dart).
QueryExecutor openConnection() {
  if (kIsWeb) {
    return openConnectionWeb();
  } else {
    return openConnectionIo();
  }
}
