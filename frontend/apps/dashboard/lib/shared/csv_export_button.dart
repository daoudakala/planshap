import 'package:flutter/material.dart';
import 'package:planshap_core/planshap_core.dart';

import 'csv_download.dart';
import 'paged_list.dart';

/// Contenu d'un export : texte CSV et nombre de lignes de données.
typedef CsvExport = ({String content, int rows});

/// « Exporter en CSV » : lit les données (toutes les pages du filtre en cours), puis télécharge.
class CsvExportButton extends StatefulWidget {
  const CsvExportButton({super.key, required this.fileName, required this.build, this.unit = 'ligne'});

  final String fileName;
  final Future<CsvExport> Function() build;

  /// Mot du message de confirmation : « 12 billets exportés ».
  final String unit;

  @override
  State<CsvExportButton> createState() => _CsvExportButtonState();
}

class _CsvExportButtonState extends State<CsvExportButton> {
  bool _busy = false;

  Future<void> _export() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final export = await widget.build();
      if (export.rows == 0) {
        messenger.showSnackBar(const SnackBar(content: Text('Rien à exporter pour ce filtre.')));
        return;
      }
      downloadCsv(widget.fileName, export.content);
      final plural = export.rows > 1 ? 's' : '';
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            export.rows >= exportMaxRows
                ? 'Export limité à $exportMaxRows ${widget.unit}s : affinez le filtre pour le reste.'
                : '${export.rows} ${widget.unit}$plural exporté$plural.',
          ),
        ),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.userMessage)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _busy ? null : _export,
    icon: _busy
        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
        : const Icon(Icons.download_outlined),
    label: const Text('Exporter en CSV'),
  );
}