import 'dart:io';

/// Simple import/export sorter:
/// - Groups: dart:*, package:*, relative (others)
/// - Sorts alphabetically within each group
/// - Keeps 'show/hide/deferred as' suffixes attached to the same line
/// - Preserves comments outside the import block
/// This is conservative and won't modify code beyond the directive block.
void main(List<String> args) {
  final root = Directory.current;
  final targets = [
    Directory('lib'),
    Directory('app'),
  ].where((d) => d.existsSync());

  int filesChanged = 0;
  for (final dir in targets) {
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File) continue;
      if (!entity.path.endsWith('.dart')) continue;
      final changed = _processFile(entity);
      if (changed) filesChanged++;
    }
  }
  stdout.writeln('style_autofix: imports sorted in $filesChanged files.');
}

bool _processFile(File file) {
  final src = file.readAsStringSync();
  final lines = src.split('\n');

  // Find the first and last directive lines (imports/exports) contiguous block.
  int? start, end;
  for (var i = 0; i < lines.length; i++) {
    final l = lines[i].trimLeft();
    if (l.startsWith('import ') || l.startsWith('export ')) {
      start = i;
      break;
    }
  }
  if (start == null) return false;

  end = start;
  while (end! < lines.length) {
    final l = lines[end].trimLeft();
    if (l.startsWith('import ') || l.startsWith('export ') || l.isEmpty) {
      end++;
      continue;
    }
    // stop at first non-empty non-directive after the block
    break;
  }

  final block = lines.sublist(start, end);
  final before = lines.sublist(0, start);
  final after = lines.sublist(end);

  // Extract directives
  final directives = <String>[];
  for (final l in block) {
    final t = l.trim();
    if (t.startsWith('import ') || t.startsWith('export ')) {
      directives.add(t);
    }
  }
  if (directives.isEmpty) return false;

  // Group and sort
  int groupKey(String s) {
    final uri = _extractUri(s);
    if (uri == null) return 3;
    if (uri.startsWith('dart:')) return 0;
    if (uri.startsWith('package:')) return 1;
    return 2; // relative / others
  }

  directives.sort((a, b) {
    final ga = groupKey(a), gb = groupKey(b);
    if (ga != gb) return ga.compareTo(gb);
    return a.compareTo(b);
  });

  // Rebuild a compact block: directives followed by a single blank line
  final sortedBlock = [...directives, ''];

  final newContent = [
    ...before,
    ...sortedBlock,
    ...after,
  ].join('\n');

  if (newContent != src) {
    file.writeAsStringSync(newContent);
    return true;
  }
  return false;
}

String? _extractUri(String directiveLine) {
  final start = directiveLine.indexOf("'");
  if (start == -1) return null;
  final end = directiveLine.indexOf("'", start + 1);
  if (end == -1) return null;
  return directiveLine.substring(start + 1, end);
}
