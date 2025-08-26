// Ce fichier n’est jamais utilisé à l’exécution, il sert juste à satisfaire
// les imports conditionnels opposés (html/io) côté compilation.
import 'package:drift/drift.dart';

QueryExecutor openConnectionIo() =>
    throw UnsupportedError('openConnectionIo is not available on this platform');

QueryExecutor openConnectionWeb() =>
    throw UnsupportedError('openConnectionWeb is not available on this platform');
