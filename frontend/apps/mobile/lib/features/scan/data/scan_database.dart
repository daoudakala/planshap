import 'package:path/path.dart' as p;
import 'package:planshap_core/planshap_core.dart';
import 'package:sqflite/sqflite.dart';

int _ms(DateTime value) => value.toUtc().millisecondsSinceEpoch;
DateTime _date(Object? value) => DateTime.fromMillisecondsSinceEpoch(value! as int, isUtc: true);
DateTime? _dateOrNull(Object? value) => value == null ? null : _date(value);

/// Événement dont le manifeste est enregistré sur l'appareil.
class StoredManifestEvent {
  const StoredManifestEvent({
    required this.eventId,
    required this.eventTitle,
    required this.publicKey,
    required this.scanOpensAt,
    required this.scanClosesAt,
    required this.generatedAt,
    required this.downloadedAt,
  });

  factory StoredManifestEvent.fromRow(Map<String, Object?> row) => StoredManifestEvent(
    eventId: row['event_id']! as String,
    eventTitle: row['event_title']! as String,
    publicKey: row['public_key']! as String,
    scanOpensAt: _date(row['scan_opens_at']),
    scanClosesAt: _date(row['scan_closes_at']),
    generatedAt: _date(row['generated_at']),
    downloadedAt: _date(row['downloaded_at']),
  );

  final String eventId;
  final String eventTitle;
  final String publicKey;
  final DateTime scanOpensAt;
  final DateTime scanClosesAt;
  final DateTime generatedAt;
  final DateTime downloadedAt;
}

/// Billet du manifeste (+ passage accepté sur cet appareil, pas encore confirmé par un nouveau manifeste).
class StoredTicket {
  const StoredTicket({
    required this.eventId,
    required this.ticketId,
    required this.version,
    required this.code,
    required this.status,
    required this.ticketTypeName,
    this.attendeeName,
    this.usedLocallyAt,
  });

  factory StoredTicket.fromRow(Map<String, Object?> row) => StoredTicket(
    eventId: row['event_id']! as String,
    ticketId: row['ticket_id']! as String,
    version: row['version']! as int,
    code: row['code']! as String,
    status: row['status']! as String,
    ticketTypeName: row['ticket_type_name']! as String,
    attendeeName: row['attendee_name'] as String?,
    usedLocallyAt: _dateOrNull(row['used_locally_at']),
  );

  final String eventId;
  final String ticketId;
  final int version;
  final String code;
  final String status;
  final String ticketTypeName;
  final String? attendeeName;
  final DateTime? usedLocallyAt;

  TicketStatus get ticketStatus =>
      TicketStatus.values.firstWhere((s) => s.wire == status, orElse: () => TicketStatus.unknown);

  ManifestTicket toManifestTicket() => ManifestTicket(
    id: ticketId,
    v: version,
    code: code,
    status: ticketStatus,
    ticketTypeName: ticketTypeName,
    attendeeName: attendeeName,
  );
}

/// Scan décidé hors-ligne, à synchroniser.
class StoredPendingScan {
  const StoredPendingScan({
    required this.clientScanId,
    required this.eventId,
    required this.token,
    required this.scannedAt,
    required this.localResult,
    this.ticketId,
    this.deviceId,
    this.gate,
  });

  factory StoredPendingScan.fromRow(Map<String, Object?> row) => StoredPendingScan(
    clientScanId: row['client_scan_id']! as String,
    eventId: row['event_id']! as String,
    token: row['token']! as String,
    scannedAt: _date(row['scanned_at']),
    localResult: row['local_result']! as String,
    ticketId: row['ticket_id'] as String?,
    deviceId: row['device_id'] as String?,
    gate: row['gate'] as String?,
  );

  final String clientScanId;
  final String eventId;
  final String token;
  final DateTime scannedAt;
  final String localResult;
  final String? ticketId;
  final String? deviceId;
  final String? gate;

  Map<String, Object?> toRow() => {
    'client_scan_id': clientScanId,
    'event_id': eventId,
    'token': token,
    'scanned_at': _ms(scannedAt),
    'local_result': localResult,
    'ticket_id': ticketId,
    'device_id': deviceId,
    'gate': gate,
  };
}

/// Stockage local du mode scan (SQLite via sqflite, sans génération de code).
class ScanDatabase {
  ScanDatabase({this._fileName = 'planshap_scan.db'});

  final String _fileName;
  Future<Database>? _opening;

  Future<Database> get _db => _opening ??= _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE manifest_events (
            event_id TEXT PRIMARY KEY,
            event_title TEXT NOT NULL,
            public_key TEXT NOT NULL,
            scan_opens_at INTEGER NOT NULL,
            scan_closes_at INTEGER NOT NULL,
            generated_at INTEGER NOT NULL,
            downloaded_at INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE manifest_tickets (
            event_id TEXT NOT NULL,
            ticket_id TEXT NOT NULL,
            version INTEGER NOT NULL,
            code TEXT NOT NULL,
            status TEXT NOT NULL,
            ticket_type_name TEXT NOT NULL,
            attendee_name TEXT,
            used_locally_at INTEGER,
            PRIMARY KEY (event_id, ticket_id)
          )''');
        await db.execute('''
          CREATE TABLE pending_scans (
            client_scan_id TEXT PRIMARY KEY,
            event_id TEXT NOT NULL,
            token TEXT NOT NULL,
            scanned_at INTEGER NOT NULL,
            local_result TEXT NOT NULL,
            ticket_id TEXT,
            device_id TEXT,
            gate TEXT
          )''');
        await db.execute('CREATE INDEX ix_pending_event ON pending_scans (event_id, scanned_at)');
      },
    );
  }

  // --- Manifeste ---

  /// Remplace le manifeste d'un événement ; les passages locaux non synchronisés sont réappliqués.
  Future<void> replaceManifest(ScanManifest manifest, DateTime downloadedAt) async {
    final db = await _db;
    await db.transaction((txn) async {
      final eventId = manifest.eventId;
      await txn.delete('manifest_tickets', where: 'event_id = ?', whereArgs: [eventId]);
      await txn.insert('manifest_events', {
        'event_id': eventId,
        'event_title': manifest.eventTitle,
        'public_key': manifest.publicKey,
        'scan_opens_at': _ms(manifest.scanOpensAt),
        'scan_closes_at': _ms(manifest.scanClosesAt),
        'generated_at': _ms(manifest.generatedAt),
        'downloaded_at': _ms(downloadedAt),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      final batch = txn.batch();
      for (final t in manifest.tickets) {
        batch.insert('manifest_tickets', {
          'event_id': eventId,
          'ticket_id': t.id,
          'version': t.v,
          'code': t.code,
          'status': t.status.wire,
          'ticket_type_name': t.ticketTypeName,
          'attendee_name': t.attendeeName,
        });
      }
      await batch.commit(noResult: true);

      await txn.rawUpdate(
        '''
        UPDATE manifest_tickets SET used_locally_at = (
          SELECT MIN(s.scanned_at) FROM pending_scans s
          WHERE s.event_id = manifest_tickets.event_id AND s.ticket_id = manifest_tickets.ticket_id
            AND s.local_result = ?
        )
        WHERE event_id = ? AND ticket_id IN (
          SELECT ticket_id FROM pending_scans WHERE event_id = ? AND local_result = ? AND ticket_id IS NOT NULL
        )''',
        [ScanResult.granted.wire, eventId, eventId, ScanResult.granted.wire],
      );
    });
  }

  Future<StoredManifestEvent?> manifestEvent(String eventId) async {
    final rows = await (await _db).query('manifest_events', where: 'event_id = ?', whereArgs: [eventId], limit: 1);
    return rows.isEmpty ? null : StoredManifestEvent.fromRow(rows.first);
  }

  Future<StoredTicket?> ticket(String eventId, String ticketId) async {
    final rows = await (await _db).query(
      'manifest_tickets',
      where: 'event_id = ? AND ticket_id = ?',
      whereArgs: [eventId, ticketId],
      limit: 1,
    );
    return rows.isEmpty ? null : StoredTicket.fromRow(rows.first);
  }

  Future<void> markUsedLocally(String eventId, String ticketId, DateTime at) async {
    await (await _db).update(
      'manifest_tickets',
      {'used_locally_at': _ms(at)},
      where: 'event_id = ? AND ticket_id = ?',
      whereArgs: [eventId, ticketId],
    );
  }

  Future<int> _count(String sql, List<Object?> args) async =>
      Sqflite.firstIntValue(await (await _db).rawQuery(sql, args)) ?? 0;

  Future<int> ticketCount(String eventId) =>
      _count('SELECT COUNT(*) FROM manifest_tickets WHERE event_id = ?', [eventId]);

  /// Billets entrés : utilisés selon le manifeste ou acceptés sur cet appareil.
  Future<int> enteredCount(String eventId) => _count(
    'SELECT COUNT(*) FROM manifest_tickets WHERE event_id = ? AND (status = ? OR used_locally_at IS NOT NULL)',
    [eventId, TicketStatus.used.wire],
  );

  // --- File de synchronisation ---

  Future<void> addPending(StoredPendingScan scan) async {
    await (await _db).insert('pending_scans', scan.toRow());
  }

  Future<List<StoredPendingScan>> pending(String eventId, {int limit = 500}) async {
    final rows = await (await _db).query(
      'pending_scans',
      where: 'event_id = ?',
      whereArgs: [eventId],
      orderBy: 'scanned_at ASC',
      limit: limit,
    );
    return rows.map(StoredPendingScan.fromRow).toList();
  }

  Future<int> pendingCount(String eventId) =>
      _count('SELECT COUNT(*) FROM pending_scans WHERE event_id = ?', [eventId]);

  Future<void> deletePending(Iterable<String> clientScanIds) async {
    final ids = clientScanIds.toList();
    if (ids.isEmpty) return;
    await (await _db).delete(
      'pending_scans',
      where: 'client_scan_id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: ids,
    );
  }

  /// Déconnexion : plus aucune donnée de contrôle sur l'appareil.
  Future<void> clearAll() async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('pending_scans');
      await txn.delete('manifest_tickets');
      await txn.delete('manifest_events');
    });
  }

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening != null) await (await opening).close();
  }
}
