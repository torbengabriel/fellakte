import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'loading_failed.dart';

/// Shows data from the backend, or that it is loading or could not be loaded.
class AsyncContent<T> extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final List<Widget> Function(T data) builder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: switch (value) {
      AsyncValue(:final value?, hasError: false) => builder(value),
      AsyncValue(hasError: true, isLoading: false) => [
        LoadingFailed(onRetry: onRetry),
      ],
      _ => const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    },
  );
}
