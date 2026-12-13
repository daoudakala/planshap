import 'package:intl/intl.dart';

/// Contenu CSV pour Excel en français (fonctions pures, testées ; téléchargement : csv_download.dart).

/// Séparateur reconnu par Excel en français.
const csvSeparator = ';';

String _cell(String? value) {
  final text = value ?? '';
  final needsQuotes =
      text.contains(csvSeparator) || text.contains('"') || text.contains('\n') || text.contains('\r');
  return needsQuotes ? '"${text.replaceAll('"', '""')}"' : text;
}

/// Lignes (en-tête compris) → texte CSV, fin de ligne CRLF ; cellule null → vide.
String toCsv(List<List<String?>> rows) => rows.map((row) => row.map(_cell).join(csvSeparator)).join('\r\n');

/// « 20/12/2026 21:10 » en heure d'Abidjan (UTC) : triable et reconnu comme date par Excel.
String csvDate(DateTime value) => DateFormat('dd/MM/yyyy HH:mm').format(value.toUtc());