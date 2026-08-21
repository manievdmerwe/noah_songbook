import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../data/local/app_database.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';

/// Events and the songbooks attached to them.
///
/// Standard events recur at regular intervals; special events are ad-hoc. Both
/// can carry several songbooks, which is how songs are shared for a specific
/// gathering — an Overseership gathering or an Apostle service.
class EventListScreen extends ConsumerWidget {
  const EventListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventListProvider);
    final role = ref.watch(currentRoleProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Events')),
      // Creating events is restricted to super users and system users, so the
      // button simply is not there for anyone else. RLS refuses it regardless.
      floatingActionButton: role.canManageEvents
          ? FloatingActionButton.extended(
              onPressed: () => context.go(Routes.newEvent),
              icon: const Icon(Icons.add),
              label: const Text('New event'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncControllerProvider.notifier).refresh(),
        child: eventsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorState(error: error),
          data: (events) {
            if (events.isEmpty) {
              return EmptyState(
                icon: Icons.event_outlined,
                title: 'No events yet',
                message: role.canManageEvents
                    ? 'Create an event and attach the songbooks that will be '
                        'sung at it.'
                    : 'Events created for your church will appear here.',
              );
            }

            final standard =
                events.where((e) => e.eventType == 'standard').toList();
            final special =
                events.where((e) => e.eventType != 'standard').toList();

            return ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                if (special.isNotEmpty) ...[
                  const _SectionHeader(
                    label: 'Special events',
                    hint: 'One-off gatherings',
                  ),
                  ...special.map((e) => _EventTile(event: e)),
                ],
                if (standard.isNotEmpty) ...[
                  const _SectionHeader(
                    label: 'Standard events',
                    hint: 'Recurring services',
                  ),
                  ...standard.map((e) => _EventTile(event: e)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.hint});

  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(width: 8),
          Text(
            hint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _EventTile extends ConsumerWidget {
  const _EventTile({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final books = ref.watch(eventSongbooksProvider(event.id));

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  event.eventType == 'standard'
                      ? Icons.repeat
                      : Icons.star_outline,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    event.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            if (_subtitle(event) != null) ...[
              const SizedBox(height: 4),
              Text(
                _subtitle(event)!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            books.when(
              loading: () => const SizedBox(
                height: 24,
                child: Center(
                  child: SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              error: (e, _) => Text('$e'),
              data: (list) {
                if (list.isEmpty) {
                  return Text(
                    'No songbooks attached yet',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  );
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: list
                      .map(
                        (book) => ActionChip(
                          avatar: const Icon(Icons.menu_book_outlined, size: 16),
                          label: Text(book.friendlyName),
                          onPressed: () =>
                              context.go(Routes.songbook(book.songbookId)),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static String? _subtitle(Event event) {
    final parts = <String>[
      if (event.startsAt != null) _formatDate(event.startsAt!),
      if (event.recurrenceRule != null) _describeRule(event.recurrenceRule!),
      if (event.location != null && event.location!.isNotEmpty) event.location!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
  }

  /// Renders the common weekly RRULE shapes in plain language, and otherwise
  /// falls back to the raw rule rather than pretending to parse iCalendar fully.
  static String _describeRule(String rule) {
    final upper = rule.toUpperCase();
    if (!upper.contains('FREQ=WEEKLY')) return rule;

    const days = {
      'MO': 'Mondays',
      'TU': 'Tuesdays',
      'WE': 'Wednesdays',
      'TH': 'Thursdays',
      'FR': 'Fridays',
      'SA': 'Saturdays',
      'SU': 'Sundays',
    };
    for (final entry in days.entries) {
      if (upper.contains('BYDAY=${entry.key}')) return entry.value;
    }
    return 'Weekly';
  }
}
