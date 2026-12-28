import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'async_content.dart';
import 'headings.dart';

/// A titled list of records with a button to add one, e.g. all vaccinations.
class RecordSection<T> extends StatelessWidget {
  const RecordSection({
    super.key,
    required this.title,
    required this.records,
    required this.emptyText,
    required this.addLabel,
    required this.onAdd,
    required this.onRetry,
    required this.itemBuilder,
  });

  final String title;
  final AsyncValue<List<T>> records;
  final String emptyText;
  final String addLabel;
  final VoidCallback onAdd;
  final VoidCallback onRetry;
  final Widget Function(T record) itemBuilder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: SectionHeading(title)),
          IconButton(
            onPressed: onAdd,
            tooltip: addLabel,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      const SizedBox(height: 8),
      AsyncContent(
        value: records,
        onRetry: onRetry,
        builder: (records) => [
          if (records.isEmpty)
            Text(
              emptyText,
              style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
            ),
          for (final record in records) itemBuilder(record),
        ],
      ),
    ],
  );
}
