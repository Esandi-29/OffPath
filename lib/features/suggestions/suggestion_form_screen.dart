import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/countries.dart';
import '../../core/utils/form_submitted.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/message_view.dart';
import '../../data/models/suggestion.dart';
import '../auth/auth_providers.dart';
import 'suggestion_providers.dart';
import 'suggestion_style.dart';


/// "Suggest a gem" form for a new suggestion, or for editing a pending one
/// (mockup 19).
class SuggestionFormScreen extends ConsumerWidget {
  const SuggestionFormScreen({super.key, this.suggestionId});

  final String? suggestionId; // null = new suggestion

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = suggestionId;
    if (id == null) return const _SuggestionForm(existing: null);

    // Editing: wait for the suggestion first, so the form starts filled in.
    final suggestion = ref.watch(suggestionProvider(id));

    Scaffold message(String title, String text) => Scaffold(
      appBar: AppBar(leading: const _CloseButton()),
      body: MessageView(
          icon: Icons.lightbulb_outline, title: title, message: text),
    );

    return suggestion.when(
      loading: () => Scaffold(
        appBar: AppBar(leading: const _CloseButton()),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => message(
          "Couldn't load the form", 'Check your connection and try again.'),
      data: (existing) {
        if (existing == null) {
          return message('Suggestion not found', 'It may have been deleted.');
        }
        if (!existing.canEdit) {
          return message('Already reviewed',
              "This suggestion has been reviewed, so it can't be edited.");
        }
        return _SuggestionForm(existing: existing);
      },
    );
  }
}

class _SuggestionForm extends ConsumerStatefulWidget {
  const _SuggestionForm({required this.existing});

  final Suggestion? existing; // null = new

  @override
  ConsumerState<_SuggestionForm> createState() => _SuggestionFormState();
}

class _SuggestionFormState extends ConsumerState<_SuggestionForm> {
  final _formKey = GlobalKey<FormState>();
  late final _place = TextEditingController(text: widget.existing?.placeName);
  late final _description =
  TextEditingController(text: widget.existing?.description);
  late final _why = TextEditingController(text: widget.existing?.whySpecial);
  late final _photo = TextEditingController(text: widget.existing?.photoLink);
  late String? _country = widget.existing?.country;
  late String? _category = widget.existing?.category;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _place.dispose();
    _description.dispose();
    _why.dispose();
    _photo.dispose();
    super.dispose();
  }

  void _send() {
    ref.read(formSubmittedProvider('suggestion').notifier).mark();
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;

    final suggestion = Suggestion(
      id: widget.existing?.id ?? '',
      placeName: _place.text,
      country: _country!,
      category: _category!,
      description: _description.text,
      whySpecial: _why.text,
      photoLink: _photo.text,
    );

    final repository = ref.read(suggestionRepositoryProvider);
    if (_editing) {
      repository.updateSuggestion(uid, suggestion);
    } else {
      repository.addSuggestion(uid, suggestion);
    }

    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger.showSnackBar(SnackBar(
      content: Text(_editing ? 'Suggestion updated' : 'Suggestion sent'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final submitted = ref.watch(formSubmittedProvider('suggestion'));
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const _CloseButton(),
        title: Text(_editing ? 'Edit suggestion' : 'Suggest a gem'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: _send,
            icon: Icon(_editing ? Icons.check : Icons.send_outlined),
            label: Text(_editing ? 'Save changes' : 'Send suggestion'),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            const _FieldLabel('Place name', required: true),
            TextFormField(
              controller: _place,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Ella Rock trail',
                counterText: '',
              ),
              validator: Validators.suggestionPlace,
            ),
            const SizedBox(height: 16),

            const _FieldLabel('Country', required: true),
            // A searchable list: type a few letters to filter it.
            FormField<String>(
              initialValue: _country,
              validator: Validators.suggestionCountry,
              builder: (field) => DropdownMenu<String>(
                initialSelection: field.value,
                expandedInsets: EdgeInsets.zero, // full width
                enableFilter: true,
                requestFocusOnTap: true,
                menuHeight: 320,
                hintText: 'Choose a country',
                errorText: field.errorText,
                onSelected: (value) {
                  field.didChange(value);
                  _country = value;
                },
                dropdownMenuEntries: [
                  for (final country in countries)
                    DropdownMenuEntry(value: country, label: country),
                ],
              ),
            ),
            const SizedBox(height: 16),

            const _FieldLabel('Category', required: true),
            FormField<String>(
              initialValue: _category,
              validator: Validators.suggestionCategory,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in Suggestion.categories.entries)
                        CategoryPickChip(
                          category: entry.key,
                          label: entry.value,
                          selected: field.value == entry.key,
                          onTap: () {
                            field.didChange(entry.key);
                            _category = entry.key;
                          },
                        ),
                    ],
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, left: 12),
                      child: Text(
                        field.errorText!,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.error),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            const _FieldLabel("What's there", required: true),
            TextFormField(
              controller: _description,
              minLines: 2,
              maxLines: 5,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'A quiet trail through tea fields to a cliff-top view.',
              ),
              validator: Validators.suggestionDescription,
            ),
            const SizedBox(height: 8),

            const _FieldLabel("Why it's a hidden gem", required: true),
            TextFormField(
              controller: _why,
              minLines: 2,
              maxLines: 5,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Most visitors stop at the viewpoint below.',
              ),
              validator: Validators.suggestionWhy,
            ),
            const SizedBox(height: 8),

            const _FieldLabel('Photo link'),
            TextFormField(
              controller: _photo,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.link),
                hintText: 'https://…',
              ),
              validator: Validators.suggestionPhotoLink,
            ),
          ],
        ),
      ),
    );
  }
}

/// Field label with a pink * for required fields, or "(optional)".
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: label,
          style: text.titleSmall,
          children: [
            if (required)
              TextSpan(text: ' *', style: TextStyle(color: scheme.error))
            else
              TextSpan(
                text: ' (optional)',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}

/// Grey round close button, as in mockup 19.
class _CloseButton extends StatelessWidget {
  const _CloseButton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton.filled(
        tooltip: 'Close',
        style: IconButton.styleFrom(
          backgroundColor: scheme.surfaceContainerHighest,
          foregroundColor: scheme.onSurface,
        ),
        icon: const Icon(Icons.close),
        onPressed: () => context.pop(),
      ),
    );
  }
}