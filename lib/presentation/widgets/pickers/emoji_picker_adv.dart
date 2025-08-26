import 'package:flutter/material.dart';

typedef EmojiSelected = void Function(String emoji);

Future<String?> showEmojiPickerDialog(
  BuildContext context, {
  List<String>? presets,
  String? initialEmoji, // accepté pour compat, non utilisé
}) {
  final items = presets ?? const ['🎯','📚','📝','🎸','🎨','🏃‍♂️','🧘','🖥️','📖','☕'];
  return showDialog<String>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('Choisir un emoji'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in items)
              InkWell(
                onTap: () => Navigator.pop(ctx, e),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(ctx).dividerColor),
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 20)),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fermer')),
        ],
      );
    },
  );
}

class EmojiPickerAdv extends StatelessWidget {
  final EmojiSelected onSelected;
  final List<String> presets;
  const EmojiPickerAdv({
    super.key,
    required this.onSelected,
    this.presets = const ['🎯','📚','📝','🎸','🎨','🏃‍♂️','🧘','🖥️','📖','☕'],
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in presets)
          InkWell(
            onTap: () => onSelected(e),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Text(e, style: const TextStyle(fontSize: 20)),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () {
            showEmojiPickerDialog(context, presets: presets).then((value) {
              if (value != null) onSelected(value);
            });
          },
          icon: const Icon(Icons.add),
          label: const Text('Plus...'),
        ),
      ],
    );
  }
}
