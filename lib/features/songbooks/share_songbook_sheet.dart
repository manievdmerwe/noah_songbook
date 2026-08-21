import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// The scopes a songbook can be shared at, widest last.
///
/// Sharing is scoped rather than per-community so "share with the whole
/// Eldership" is one action, and newly added communities under that node get
/// access automatically instead of needing a fresh share.
const _scopes = <({String code, String label, String hint})>[
  (
    code: 'community',
    label: 'One community',
    hint: 'Only the community you choose',
  ),
  (
    code: 'eldership',
    label: 'An eldership',
    hint: 'Every community in that eldership',
  ),
  (
    code: 'overseership',
    label: 'An overseership',
    hint: 'Every community in that overseership',
  ),
  (
    code: 'apostleship',
    label: 'An apostleship',
    hint: 'Every community in that apostleship',
  ),
];

Future<void> showShareSongbookSheet(
  BuildContext context, {
  required String songbookId,
  required String songbookName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ShareSongbookSheet(
      songbookId: songbookId,
      songbookName: songbookName,
    ),
  );
}

class _ShareSongbookSheet extends ConsumerStatefulWidget {
  const _ShareSongbookSheet({
    required this.songbookId,
    required this.songbookName,
  });

  final String songbookId;
  final String songbookName;

  @override
  ConsumerState<_ShareSongbookSheet> createState() =>
      _ShareSongbookSheetState();
}

class _ShareSongbookSheetState extends ConsumerState<_ShareSongbookSheet> {
  String _scope = 'community';
  String? _targetId;
  bool _busy = false;
  String? _error;
  List<Map<String, dynamic>> _targets = const [];
  bool _loadingTargets = false;

  @override
  void initState() {
    super.initState();
    _loadTargets();
  }

  Future<void> _loadTargets() async {
    setState(() {
      _loadingTargets = true;
      _targetId = null;
      _error = null;
    });
    try {
      final targets =
          await ref.read(catalogApiProvider).shareTargets(_scope);
      if (!mounted) return;
      setState(() => _targets = targets);
    } catch (e) {
      if (!mounted) return;
      // Sharing is online-only, so an offline attempt says so plainly.
      setState(() => _error = 'Could not load share targets. $e');
    } finally {
      if (mounted) setState(() => _loadingTargets = false);
    }
  }

  Future<void> _confirmAndShare() async {
    final targetId = _targetId;
    if (targetId == null) return;

    final label = _targets.firstWhere(
      (t) => t['id'] == targetId,
      orElse: () => const {'friendly_name': 'the selected group'},
    );
    final targetName =
        (label['friendly_name'] ?? label['name'] ?? 'the selected group')
            as String;

    // Explicit confirmation, per the requirement that sharing is confirmed.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share songbook?'),
        content: Text(
          '"${widget.songbookName}" will become readable by everyone in '
          '$targetName. You can revoke this later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Share'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await ref.read(catalogApiProvider).shareSongbook(
            songbookId: widget.songbookId,
            scope: _scope,
            targetId: targetId,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Shared with $targetName.')),
      );
    } catch (e) {
      if (!mounted) return;
      // RLS refuses this for anyone below super_user, so surface it rather than
      // failing silently.
      setState(() => _error = 'Could not share. $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentRoleProvider);

    // Belt and braces: the entry point is already hidden for other roles, and
    // RLS would refuse the insert regardless.
    if (!role.canShareSongbooks) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Text('Only super users and system administrators can share '
            'songbooks.'),
      );
    }

    final scopeMeta = _scopes.firstWhere((s) => s.code == _scope);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.share_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Share "${widget.songbookName}"',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Share with', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: _scopes
                  .map(
                    (s) => ButtonSegment<String>(
                      value: s.code,
                      label: Text(s.label),
                    ),
                  )
                  .toList(),
              selected: {_scope},
              showSelectedIcon: false,
              onSelectionChanged: _busy
                  ? null
                  : (selection) {
                      setState(() => _scope = selection.first);
                      _loadTargets();
                    },
            ),
            const SizedBox(height: 6),
            Text(
              scopeMeta.hint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            if (_loadingTargets)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _targetId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Choose group'),
                items: _targets
                    .map(
                      (t) => DropdownMenuItem<String>(
                        value: t['id'] as String,
                        child: Text(
                          (t['friendly_name'] ?? t['name'] ?? '—') as String,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged:
                    _busy ? null : (v) => setState(() => _targetId = v),
              ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: (_busy || _targetId == null) ? null : _confirmAndShare,
              icon: _busy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share),
              label: const Text('Share songbook'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
