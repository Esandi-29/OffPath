import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/form_submitted.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/network_photo.dart';
import '../../data/models/activity.dart';
import '../../data/models/experience.dart';
import '../../data/models/trip.dart';
import '../auth/auth_providers.dart';
import '../destination/destination_providers.dart';
import 'activity_format.dart';
import 'activity_providers.dart';
import '../../core/widgets/circle_icon_button.dart';

/// New activity (no [activityId]) or Edit activity, for one trip.
/// [experienceId] links a new activity to one of the destination's
/// experiences ("From experiences"); [initialDay] is the selected day.
class ActivityFormScreen extends ConsumerWidget {
  const ActivityFormScreen({
    super.key,
    required this.tripId,
    this.activityId,
    this.initialDay = 1,
    this.experienceId,
  });

  final String tripId;
  final String? activityId;
  final int initialDay;
  final String? experienceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editing = activityId != null;
    final trip = ref.watch(tripProvider(tripId));
    final activities = ref.watch(activitiesProvider(tripId));

    Scaffold message(String title, String text) => Scaffold(
      appBar: AppBar(leading: const _CloseButton()),
      body: MessageView(
        icon: Icons.event_busy_outlined,
        title: title,
        message: text,
      ),
    );
    Scaffold loading() => Scaffold(
      appBar: AppBar(leading: const _CloseButton()),
      body: const Center(child: CircularProgressIndicator()),
    );

    // Wait for the trip (and, when editing, its activities) first.
    if (trip.hasError || (editing && activities.hasError)) {
      return message(
        "Couldn't load the form",
        'Check your connection and try again.',
      );
    }
    if (!trip.hasValue || (editing && !activities.hasValue)) return loading();
    final loadedTrip = trip.requireValue;
    if (loadedTrip == null) {
      return message('Trip not found', 'It may have been deleted.');
    }

    Activity? existing;
    if (editing) {
      final matches = activities.requireValue.where((a) => a.id == activityId);
      if (matches.isEmpty) {
        return message('Activity not found', 'It may have been deleted.');
      }
      existing = matches.first;
    }

    // The linked experience (for the banner and to pre-fill a new activity).
    final linkedId = existing?.experienceId ?? experienceId;
    Experience? experience;
    if (linkedId != null) {
      final experiences = ref.watch(
        experiencesProvider(loadedTrip.destinationId),
      );
      if (experiences.isLoading) return loading();
      for (final e in experiences.value ?? const <Experience>[]) {
        if (e.id == linkedId) experience = e;
      }
    }

    return _ActivityForm(
      trip: loadedTrip,
      existing: existing,
      experience: experience,
      initialDay: initialDay,
    );
  }
}

class _ActivityForm extends ConsumerStatefulWidget {
  const _ActivityForm({
    required this.trip,
    required this.existing,
    required this.experience,
    required this.initialDay,
  });

  final Trip trip;
  final Activity? existing; // null = new activity
  final Experience? experience;
  final int initialDay;

  @override
  ConsumerState<_ActivityForm> createState() => _ActivityFormState();
}

/// The activity's time in minutes after midnight (null = no time).
/// Keyed by the starting time, which is also its first value, so a new
/// activity starts empty and an edited one starts with its saved time.
class _ActivityTime extends Notifier<int?> {
  _ActivityTime(this.initial);

  final int? initial;

  @override
  int? build() => initial;

  void set(int minutes) => state = minutes;

  void clear() => state = null;
}

final _activityTimeProvider = NotifierProvider.autoDispose
    .family<_ActivityTime, int?, int?>(_ActivityTime.new);

class _ActivityFormState extends ConsumerState<_ActivityForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _note;
  late int _day;

  int? get _initialMinutes => widget.existing?.minutes;

  @override
  void initState() {
    super.initState();
    final activity = widget.existing;
    _title = TextEditingController(
      text: activity?.title ?? widget.experience?.title ?? '',
    );
    _note = TextEditingController(text: activity?.note ?? '');
    _day = (activity?.dayNumber ?? widget.initialDay).clamp(
      1,
      widget.trip.dayCount,
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final current = ref.read(_activityTimeProvider(_initialMinutes));
    final picked = await showTimePicker(
      context: context,
      initialTime: current == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay(hour: current ~/ 60, minute: current % 60),
      // Always 12-hour (AM/PM), whatever the phone's setting.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return; // cancelled or screen closed
    ref
        .read(_activityTimeProvider(_initialMinutes).notifier)
        .set(picked.hour * 60 + picked.minute);
  }

  String? get _uid => ref.read(authStateProvider).value?.uid;

  void _save() {
    ref.read(formSubmittedProvider('activity').notifier).mark();
    if (!_formKey.currentState!.validate()) return;
    final uid = _uid;
    if (uid == null) return;

    final existing = widget.existing;
    final experience = widget.experience;
    final activity = Activity(
      id: existing?.id ?? '',
      dayNumber: _day,
      title: _title.text.trim(),
      minutes: ref.read(_activityTimeProvider(_initialMinutes)),
      note: _note.text.trim(),
      experienceId: existing?.experienceId ?? experience?.id,
      photoUrl: existing?.photoUrl ?? experience?.photo.url ?? '',
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final repository = ref.read(activityRepositoryProvider);
    if (existing == null) {
      repository.addActivity(uid, widget.trip.id, activity);
    } else {
      repository.updateActivity(uid, widget.trip.id, activity);
    }

    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(existing == null ? 'Activity added' : 'Activity updated'),
      ),
    );
  }

  Future<void> _delete() async {
    final existing = widget.existing!;
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this activity?'),
        content: Text(
          '"${existing.title}" will be removed from your '
          "itinerary. This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (delete != true || !mounted) return;
    final uid = _uid;
    if (uid == null) return;

    final messenger = ScaffoldMessenger.of(context);
    context.pop(); // leave the form, then delete
    ref
        .read(activityRepositoryProvider)
        .deleteActivity(uid, widget.trip.id, existing.id);
    messenger.showSnackBar(
      SnackBar(content: Text('"${existing.title}" deleted')),
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    final submitted = ref.watch(formSubmittedProvider('activity'));
    final minutes = ref.watch(_activityTimeProvider(_initialMinutes));
    final scheme = Theme.of(context).colorScheme;
    final editing = widget.existing != null;
    final trip = widget.trip;

    return Scaffold(
      appBar: AppBar(
        leading: const _CloseButton(),
        title: Text(editing ? 'Edit activity' : 'New activity'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: _save,
                child: const Text('Save activity'),
              ),
              if (editing) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: scheme.error,
                    side: BorderSide(
                      color: scheme.error.withValues(alpha: 0.4),
                    ),
                  ),
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete activity'),
                ),
              ],
            ],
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
            if (widget.experience != null) ...[
              _LinkedExperienceBanner(experience: widget.experience!),
              const SizedBox(height: 20),
            ],
            const _FieldLabel('Title', required: true),
            TextFormField(
              controller: _title,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Sunrise hike to the summit',
                counterText: '',
              ),
              validator: Validators.activityTitle,
            ),
            const SizedBox(height: 20),
            const _FieldLabel('Day', required: true),
            DropdownButtonFormField<int>(
              initialValue: _day,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.calendar_month_outlined),
              ),
              items: [
                for (var day = 1; day <= trip.dayCount; day++)
                  DropdownMenuItem(
                    value: day,
                    child: Text(formatDayChip(trip.startDate, day)),
                  ),
              ],
              onChanged: (day) => _day = day ?? _day,
            ),
            const SizedBox(height: 20),
            const _FieldLabel('Time'),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickTime,
              child: InputDecorator(
                isEmpty: minutes == null,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.schedule),
                  hintText: 'Add a time',
                  // ✕ clears the time, making it an untimed activity.
                  suffixIcon: minutes == null
                      ? null
                      : IconButton(
                          tooltip: 'Clear time',
                          icon: const Icon(Icons.close),
                          onPressed: () => ref
                              .read(
                                _activityTimeProvider(_initialMinutes).notifier,
                              )
                              .clear(),
                        ),
                ),
                child: Text(formatActivityTime(minutes)),
              ),
            ),
            const SizedBox(height: 20),
            const _FieldLabel('Note'),
            TextFormField(
              controller: _note,
              minLines: 3,
              maxLines: 5,
              maxLength: 200,
              // shows the "0/200" counter
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Anything to remember…',
                alignLabelWithHint: true,
              ),
              validator: Validators.activityNote,
            ),
          ],
        ),
      ),
    );
  }
}

/// Purple-tinted banner showing which experience this activity came from.
class _LinkedExperienceBanner extends StatelessWidget {
  const _LinkedExperienceBanner({required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 48,
              height: 48,
              child: NetworkPhoto(url: experience.photo.url),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.link, size: 14, color: scheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      'LINKED EXPERIENCE',
                      style: text.labelSmall?.copyWith(
                        color: scheme.primary,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(experience.title, style: text.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Field label with a red * when required, or "(optional)".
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
              TextSpan(
                text: ' *',
                style: TextStyle(color: scheme.error),
              )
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

class _CloseButton extends StatelessWidget {
  const _CloseButton();

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: Icons.close,
      tooltip: 'Close',
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      onPressed: () => context.pop(),
    );
  }
}
