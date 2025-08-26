// Implémentation Web (IndexedDB via drift/web.dart)
import 'package:drift/drift.dart';
import 'package:drift/web.dart';

QueryExecutor openConnectionWeb() {
  // Le nom sert d’ID d’IndexedDB (persistant).
  return WebDatabase(
    'habits_timer',
    logStatements: false,
  );
}
