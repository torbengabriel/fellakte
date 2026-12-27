import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import 'loading_failed.dart';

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
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onAdd,
            tooltip: addLabel,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ...switch (records) {
        AsyncValue(:final value?, hasError: false) => [
          if (value.isEmpty)
            Text(
              emptyText,
              style: const TextStyle(fontSize: 15, color: AppColors.textMuted),
            ),
          for (final record in value) itemBuilder(record),
        ],
        AsyncValue(hasError: true, isLoading: false) => [
          LoadingFailed(onRetry: onRetry),
        ],
        _ => const [
          Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      },
    ],
  );
}
