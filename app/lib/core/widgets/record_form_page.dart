import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../page_width.dart';

/// Asks before something is deleted.
typedef DeleteQuestion = ({String title, String message});

/// The common part of all pages that create or edit a record.
///
/// Subclasses provide the [fields] and say how to save and delete.
abstract class RecordFormState<T extends ConsumerStatefulWidget>
    extends ConsumerState<T> {
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;

  String get title;

  /// Whether the record exists already and can be deleted.
  bool get canDelete;

  DeleteQuestion get deleteQuestion;

  List<Widget> get fields;

  /// Called with valid input only.
  Future<void> save();

  Future<void> delete();

  void closeAfterDelete() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (canDelete)
            IconButton(
              onPressed: _busy ? null : _confirmDelete,
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  ...fields,
                  FilledButton(
                    onPressed: _busy ? null : _validateAndSave,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _validateAndSave() async {
    if (_formKey.currentState!.validate()) {
      await _run(
        save,
        onSuccess: () => Navigator.of(context).pop(),
        errorMessage: AppLocalizations.of(context).savingFailed,
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(deleteQuestion),
    );
    if (confirmed == true && mounted) {
      await _run(
        delete,
        onSuccess: closeAfterDelete,
        errorMessage: AppLocalizations.of(context).deletingFailed,
      );
    }
  }

  /// If [action] fails, the page stays open and keeps the input.
  Future<void> _run(
    Future<void> Function() action, {
    required VoidCallback onSuccess,
    required String errorMessage,
  }) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) {
        onSuccess();
      }
    } on Exception {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog(this.question);

  final DeleteQuestion question;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(question.title),
      content: Text(question.message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    );
  }
}
