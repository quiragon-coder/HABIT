import 'package:flutter/material.dart';

class EmojiPickerSheet extends StatelessWidget {
  const EmojiPickerSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const EmojiPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final emojis = [
      '😀','😎','🧠','🏃‍♂️','📚','🎸','🧘','🍎','💤','📝','💪','🎯',
      '🚴','🎹','🧪','🧹','🍳','🧩','🎮','🌱','🚿','🧾','🧑‍🍳','🧵'
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choisis un émoji', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in emojis)
                  InkWell(
                    onTap: () {
                      // ⬇⬇⬇ ICI les accolades manquantes ont été ajoutées
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop(e);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
