// Implémentation Android / iOS / Desktop (SQLite natif)
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Ouvre (paresseusement) une base SQLite stockée dans le dossier documents.
/// Requiert le package sqlite3_flutter_libs dans pubspec pour embarquer SQLite.
QueryExecutor openConnectionIo() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'habits_timer.sqlite'));
    // Active logStatements=true si tu veux tracer les requêtes SQL en debug.
    return NativeDatabase(file, logStatements: false);
  });
}
