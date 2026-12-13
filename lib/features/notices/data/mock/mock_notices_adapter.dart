import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Delays of the fake server. The brief asks for a 5 second load so the
/// skeletons are easy to see, and a short save so optimistic updates are
/// visibly ahead of the server.
abstract final class MockApiDelays {
  static const load = Duration(seconds: 5);
  static const save = Duration(milliseconds: 600);
}

typedef JsonLoader = Future<String> Function();
typedef OneShotSwitch = bool Function();

/// A fake notices backend that plugs into Dio as its [HttpClientAdapter].
///
/// The repository and data source talk plain HTTP to it, so swapping in a
/// real server later means removing this adapter and nothing else.
///
/// | Call                          | Returns                          |
/// |-------------------------------|----------------------------------|
/// | GET  /notices                 | 200 { server_time, notices }     |
/// | GET  /notices?filter=unread   | 200 same shape, unread only      |
/// | POST /notices/{id}/read       | 200 { id, is_read: true }        |
/// | POST /notices/{id}/unread     | 200 { id, is_read: false } (*)   |
/// | POST /notices/read-all        | 200 { updated: count }           |
///
/// (*) Not in the brief's table; added for the "swipe to mark unread" bonus.
///
/// Read flags live in memory here, so after a successful save the next GET
/// returns the new state. It never fails at random: the debug switches
/// make the next load or save fail exactly once.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required JsonLoader loadSeed,
    OneShotSwitch? failNextLoad,
    OneShotSwitch? failNextSave,
    OneShotSwitch? emptyNextLoad,
    this.loadDelay = MockApiDelays.load,
    this.saveDelay = MockApiDelays.save,
    DateTime Function()? clock,
  }) : _loadSeed = loadSeed,
       _failNextLoad = failNextLoad ?? _never,
       _failNextSave = failNextSave ?? _never,
       _emptyNextLoad = emptyNextLoad ?? _never,
       _clock = clock ?? DateTime.now;

  static bool _never() => false;

  final JsonLoader _loadSeed;
  final OneShotSwitch _failNextLoad;
  final OneShotSwitch _failNextSave;
  final OneShotSwitch _emptyNextLoad;
  final DateTime Function() _clock;
  final Duration loadDelay;
  final Duration saveDelay;

  /// In-memory "database", keyed by id, newest first.
  Map<String, Map<String, dynamic>>? _db;

  static final _readPath = RegExp(r'^/notices/([^/]+)/read$');
  static final _unreadPath = RegExp(r'^/notices/([^/]+)/unread$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final db = await _database();
    final path = options.uri.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == '/notices') {
      await Future<void>.delayed(loadDelay);
      if (_failNextLoad()) {
        // Behaves like a dropped connection, the most common real failure.
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'Simulated connection drop (debug switch)',
        );
      }

      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      final notices = _emptyNextLoad()
          ? const <Map<String, dynamic>>[]
          : [
              for (final n in db.values)
                if (!unreadOnly || n['is_read'] == false) n,
            ];

      return _json(200, {
        'server_time': _clock().toUtc().toIso8601String(),
        // EMPTY STATE: comment out the next line to preview "No notices yet".
        'notices': notices,
      });
    }

    if (method == 'POST') {
      await Future<void>.delayed(saveDelay);
      if (_failNextSave()) return _error(500);

      if (path == '/notices/read-all') {
        var updated = 0;
        for (final n in db.values) {
          if (n['is_read'] == false) {
            n['is_read'] = true;
            updated++;
          }
        }
        return _json(200, {'updated': updated});
      }

      final read = _readPath.firstMatch(path);
      final unread = _unreadPath.firstMatch(path);
      final id = read?.group(1) ?? unread?.group(1);
      if (id != null) {
        final notice = db[id];
        if (notice == null) return _error(404);
        notice['is_read'] = read != null;
        return _json(200, {'id': id, 'is_read': notice['is_read']});
      }
    }

    return _error(404);
  }

  /// Loads the seed JSON once. Its dates are shifted so the newest notice
  /// keeps the same distance from "now" ("2 h ago", "Yesterday"...) on any
  /// day the app is run.
  Future<Map<String, Map<String, dynamic>>> _database() async {
    final existing = _db;
    if (existing != null) return existing;

    final seed = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final seedNow = DateTime.parse(seed['server_time'] as String);
    final shift = _clock().difference(seedNow);

    final rows = [
      for (final raw in seed['notices'] as List<dynamic>)
        Map<String, dynamic>.of(raw as Map<String, dynamic>),
    ];
    for (final row in rows) {
      final published = DateTime.parse(row['published_at'] as String);
      row['published_at'] = published.add(shift).toUtc().toIso8601String();
    }
    rows.sort(
      (a, b) =>
          (b['published_at'] as String).compareTo(a['published_at'] as String),
    );
    return _db = {for (final row in rows) row['id'] as String: row};
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  ResponseBody _error(int status) =>
      _json(status, {'error': 'mock_error', 'status': status});

  @override
  void close({bool force = false}) {}
}
