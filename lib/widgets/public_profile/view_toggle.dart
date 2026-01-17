import 'package:flutter/material.dart';

import '../../providers/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ViewToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSocial = ref.watch(viewModeProvider);

    return Container(
      margin: const EdgeInsets.all(16),
      child: ToggleButtons(
        isSelected: [isSocial, !isSocial],
        onPressed: (index) {
          if (index == 0) {
            ref.read(viewModeProvider.notifier).state = true;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Company View coming soon 🚀')),
            );
          }
        },
        children: const [
          Padding(padding: EdgeInsets.all(12), child: Text('Social View')),
          Padding(padding: EdgeInsets.all(12), child: Text('Company View')),
        ],
      ),
    );
  }
}
