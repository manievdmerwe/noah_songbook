import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/env.dart';

/// Thin wrapper over the Supabase REST endpoints the catalogue needs.
///
/// There is no permission logic here on purpose. RLS decides what these queries
/// return, so the same call yields the public hymnal for a guest and every book
/// in the church for a super user. Duplicating those rules client-side would
/// only create a second, drifting source of truth.
class CatalogApi {
  CatalogApi(this._client);

  final SupabaseClient _client;

  /// One page of rows changed since [since], oldest change first.
  ///
  /// Paging is by OFFSET rather than by advancing [since] to the newest row
  /// received. That matters because `now()` is constant within a statement, so
  /// a bulk import writes thousands of rows sharing one `updated_at`. A
  /// timestamp cursor using `>` would skip the rest of such a tie group, while
  /// `>=` would return it forever. Offset paging over a stable filter handles
  /// ties correctly and always terminates.
  /// [since] is the raw timestamp string the server previously returned, passed
  /// straight back. Round-tripping it through DateTime would truncate it —
  /// drift stores DateTime as whole seconds — and a cursor a fraction of a
  /// second early re-matches everything written in that second, forever.
  Future<List<Map<String, dynamic>>> fetchDelta(
    String table, {
    String? since,
    int offset = 0,
    int limit = 1000,
  }) async {
    final base = _client.from(table).select();
    final filtered = since == null ? base : base.gt('updated_at', since);

    final data = await filtered
        .order('updated_at', ascending: true)
        .range(offset, offset + limit - 1);
    return List<Map<String, dynamic>>.from(data);
  }

  /// A short-lived signed URL for a private Storage object.
  ///
  /// The `song-media` bucket is private, so playback and PDF rendering both go
  /// through this. Returns null when the object is missing or the caller is not
  /// permitted to read it, letting the UI show "not available" instead of
  /// surfacing a storage exception.
  Future<String?> signedMediaUrl(String objectPath) async {
    if (objectPath.isEmpty) return null;
    try {
      return await _client.storage.from(Env.mediaBucket).createSignedUrl(
            objectPath,
            Env.signedUrlTtl.inSeconds,
          );
    } on StorageException {
      return null;
    }
  }

  // -------------------------------------------------------------------------
  // Writes. Every one of these is additionally gated by RLS, so a failure here
  // surfaces as a PostgrestException rather than silently doing nothing.
  // -------------------------------------------------------------------------

  /// Shares a songbook with a node in the hierarchy. Only super users and
  /// system users may do this; RLS enforces it.
  Future<void> shareSongbook({
    required String songbookId,
    required String scope,
    required String targetId,
  }) async {
    await _client.from('songbook_share').insert({
      'songbook_id': songbookId,
      'scope': scope,
      'target_id': targetId,
    });
  }

  Future<void> revokeShare(String shareId) async {
    await _client
        .from('songbook_share')
        .update({'revoked_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', shareId);
  }

  Future<List<Map<String, dynamic>>> sharesFor(String songbookId) async {
    final data = await _client
        .from('songbook_share')
        .select()
        .eq('songbook_id', songbookId)
        .isFilter('revoked_at', null);
    return List<Map<String, dynamic>>.from(data);
  }

  /// Candidate share targets: the communities, elderships and overseerships
  /// visible to the caller. Read directly rather than cached, because sharing
  /// is a rare, online-only action performed by a small number of users.
  Future<List<Map<String, dynamic>>> shareTargets(String scope) async {
    final table = switch (scope) {
      'community' => 'community',
      'eldership' => 'eldership',
      'overseership' => 'overseership',
      'apostleship' => 'apostleship',
      _ => 'church',
    };
    final column = table == 'church' ? 'name' : 'friendly_name';
    final data = await _client.from(table).select('id, $column').order(column);
    return List<Map<String, dynamic>>.from(data);
  }

  Future<String> createEvent({
    required String churchId,
    required String name,
    required String eventType,
    String? recurrenceRule,
    DateTime? startsAt,
    DateTime? endsAt,
    String? location,
  }) async {
    final inserted = await _client
        .from('event')
        .insert({
          'church_id': churchId,
          'name': name,
          'event_type': eventType,
          'recurrence_rule': recurrenceRule,
          'starts_at': startsAt?.toUtc().toIso8601String(),
          'ends_at': endsAt?.toUtc().toIso8601String(),
          'location': location,
        })
        .select('id')
        .single();
    return inserted['id'] as String;
  }

  Future<void> attachSongbookToEvent({
    required String eventId,
    required String songbookId,
    int? position,
  }) async {
    await _client.from('event_songbook').upsert({
      'event_id': eventId,
      'songbook_id': songbookId,
      'position': position,
    });
  }

  Future<void> detachSongbookFromEvent({
    required String eventId,
    required String songbookId,
  }) async {
    await _client
        .from('event_songbook')
        .delete()
        .eq('event_id', eventId)
        .eq('songbook_id', songbookId);
  }
}
