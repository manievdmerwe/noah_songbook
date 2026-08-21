import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../data/models/app_profile.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';

/// Creates an event and attaches the songbooks that will be sung at it.
///
/// Two kinds exist, per the requirements: *standard* events recurring at regular
/// intervals, and *special* ad-hoc ones. The only structural difference is the
/// recurrence rule, so the form asks for a weekday when the type is standard and
/// a date when it is special.
///
/// Restricted to super users and system users. The entry point is already hidden
/// for everyone else and RLS refuses the insert regardless, but the screen checks
/// too — a deep link should not present a form that is guaranteed to fail.
class EventEditorScreen extends ConsumerStatefulWidget {
  const EventEditorScreen({super.key});

  @override
  ConsumerState<EventEditorScreen> createState() => _EventEditorScreenState();
}

/// Weekday codes as iCalendar spells them, which is what `recurrence_rule`
/// stores and what the event list renders back into words.
const _weekdays = <({String code, String label})>[
  (code: 'SU', label: 'Sunday'),
  (code: 'MO', label: 'Monday'),
  (code: 'TU', label: 'Tuesday'),
  (code: 'WE', label: 'Wednesday'),
  (code: 'TH', label: 'Thursday'),
  (code: 'FR', label: 'Friday'),
  (code: 'SA', label: 'Saturday'),
];

class _EventEditorScreenState extends ConsumerState<EventEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _location = TextEditingController();

  String _eventType = 'special';
  String _weekday = 'SU';
  DateTime? _startsAt;
  final _songbookIds = <String>{};

  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  bool get _isStandard => _eventType == 'standard';

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _startsAt ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startsAt ?? now),
    );
    if (!mounted) return;

    setState(() {
      _startsAt = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? 9,
        time?.minute ?? 0,
      );
    });
  }

  Future<void> _submit(String churchId) async {
    if (!_formKey.currentState!.validate()) return;

    // A special event is a specific occasion, so it needs a date. A standard one
    // is defined by its recurrence, and a first date is optional.
    if (!_isStandard && _startsAt == null) {
      setState(() => _error = 'Choose the date this event takes place.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final api = ref.read(catalogApiProvider);
      final eventId = await api.createEvent(
        churchId: churchId,
        name: _name.text.trim(),
        eventType: _eventType,
        recurrenceRule: _isStandard ? 'FREQ=WEEKLY;BYDAY=$_weekday' : null,
        startsAt: _startsAt,
        location:
            _location.text.trim().isEmpty ? null : _location.text.trim(),
      );

      // Position is the order the books are worked through during the service,
      // so the selection order is preserved rather than re-sorted by name.
      var position = 0;
      for (final songbookId in _songbookIds) {
        await api.attachSongbookToEvent(
          eventId: eventId,
          songbookId: songbookId,
          position: position++,
        );
      }

      // The list reads the local mirror, so the new event only appears after a
      // pull. Incremental is enough: nothing about visibility changed.
      await ref.read(syncControllerProvider.notifier).refresh();

      if (!mounted) return;
      context.go(Routes.events);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Created "${_name.text.trim()}".')),
      );
    } catch (e) {
      if (!mounted) return;
      // Creating an event is online-only and RLS-gated, so both an offline
      // attempt and an insufficient role land here. Say so rather than
      // appearing to have saved.
      setState(() => _error = 'Could not create the event. $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider).value ?? AppProfile.guest;
    final songbooks = ref.watch(songbookListProvider);

    if (!profile.role.canManageEvents) {
      return Scaffold(
        appBar: AppBar(title: const Text('New event')),
        body: const EmptyState(
          icon: Icons.lock_outline,
          title: 'Not available',
          message: 'Only super users and system administrators can create '
              'events.',
        ),
      );
    }

    // An event belongs to a church — that is the tenant. A system administrator
    // whose own profile carries no church has nothing to file it under, so the
    // form is withheld instead of failing on submit.
    final churchId = profile.churchId;
    if (churchId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('New event')),
        body: const EmptyState(
          icon: Icons.church_outlined,
          title: 'No church on your account',
          message: 'Events are created within a church. Ask a system '
              'administrator to assign your account to one.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('New event'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _busy ? null : () => context.go(Routes.events),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'special',
                        icon: Icon(Icons.star_outline),
                        label: Text('Special'),
                      ),
                      ButtonSegment(
                        value: 'standard',
                        icon: Icon(Icons.repeat),
                        label: Text('Standard'),
                      ),
                    ],
                    selected: {_eventType},
                    showSelectedIcon: false,
                    onSelectionChanged: _busy
                        ? null
                        : (s) => setState(() => _eventType = s.first),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isStandard
                        ? 'Recurs weekly — a regular service.'
                        : 'A one-off gathering, such as an Apostle service.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _name,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Event name',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                    validator: (v) => (v?.trim().isEmpty ?? true)
                        ? 'Give the event a name'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  if (_isStandard) ...[
                    DropdownButtonFormField<String>(
                      initialValue: _weekday,
                      decoration: const InputDecoration(
                        labelText: 'Repeats every',
                        prefixIcon: Icon(Icons.repeat),
                      ),
                      items: _weekdays
                          .map(
                            (d) => DropdownMenuItem(
                              value: d.code,
                              child: Text(d.label),
                            ),
                          )
                          .toList(),
                      onChanged: _busy
                          ? null
                          : (v) => setState(() => _weekday = v ?? 'SU'),
                    ),
                    const SizedBox(height: 14),
                  ],
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: Text(
                      _startsAt == null
                          ? _isStandard
                              ? 'First occurrence (optional)'
                              : 'Date and time'
                          : _formatDateTime(_startsAt!),
                    ),
                    trailing: _startsAt == null
                        ? const Icon(Icons.chevron_right)
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed:
                                _busy ? null : () => setState(() => _startsAt = null),
                          ),
                    onTap: _busy ? null : _pickStart,
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _location,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Location (optional)',
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Songbooks for this event',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Attach the books that will be sung from. An event can '
                    'carry several, and they can be added later.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  songbooks.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Text('Could not load songbooks. $e'),
                    data: (books) {
                      if (books.isEmpty) {
                        return Text(
                          'No songbooks are available on this device yet.',
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }
                      return Column(
                        children: books
                            .map(
                              (book) => CheckboxListTile(
                                value: _songbookIds.contains(book.id),
                                title: Text(book.friendlyName),
                                subtitle: Text('${book.songCount} songs'),
                                contentPadding: EdgeInsets.zero,
                                onChanged: _busy
                                    ? null
                                    : (checked) => setState(() {
                                          if (checked ?? false) {
                                            _songbookIds.add(book.id);
                                          } else {
                                            _songbookIds.remove(book.id);
                                          }
                                        }),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    _ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _busy ? null : () => _submit(churchId),
                    icon: _busy
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: const Text('Create event'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year} at $hh:$mm';
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
