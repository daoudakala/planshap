import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

/// Taille des pages lues pour un export (sous la limite de la pagination du backend).
const _exportPageSize = 50;

/// Plafond d'un export (au-delà, filtrer).
const exportMaxRows = 10000;

/// Lit toutes les pages d'une liste (plafond [exportMaxRows]).
Future<List<T>> fetchAllPages<T>(Future<Paginated<T>> Function(PageRequest page) load) async {
  final all = <T>[];
  var offset = 0;
  while (all.length < exportMaxRows) {
    final page = await load(PageRequest(limit: _exportPageSize, offset: offset));
    all.addAll(page.items);
    offset += page.items.length;
    if (page.items.isEmpty || offset >= page.total) break;
  }
  return all;
}

/// Numéro de page (1, 2…) d'un décalage.
int pageNumber(int offset, int pageSize) => offset ~/ pageSize + 1;

/// Décalage d'un numéro de page lu dans l'URL (page 1 pour une valeur absente ou invalide).
int offsetOfPage(String? page, int pageSize) {
  final number = int.tryParse(page ?? '') ?? 1;
  return (number < 1 ? 0 : number - 1) * pageSize;
}

/// Liste paginée d'un tableau business : chargement, erreur, état vide, lignes séparées
/// et pied « 21–40 sur 57 » avec page précédente / suivante. La page est dans l'URL (`onPage`).
class PagedList<T> extends StatelessWidget {
  const PagedList({
    super.key,
    required this.async,
    required this.offset,
    required this.pageSize,
    required this.rowBuilder,
    required this.empty,
    required this.onPage,
    required this.onRetry,
  });

  final AsyncValue<Paginated<T>> async;
  final int offset;
  final int pageSize;
  final Widget Function(BuildContext context, T item) rowBuilder;

  /// Affiché quand la page est vide (aucun élément, ou aucun ne correspond aux filtres).
  final Widget empty;
  final ValueChanged<int> onPage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final page = async.value;
    if (page != null) {
      if (page.items.isEmpty) return empty;
      return Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              itemCount: page.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
              itemBuilder: (context, index) => rowBuilder(context, page.items[index]),
            ),
          ),
          _Pagination(
            offset: offset,
            count: page.items.length,
            total: page.total,
            current: pageNumber(offset, pageSize),
            onPage: onPage,
          ),
        ],
      );
    }
    if (async.hasError) {
      final error = async.error;
      return ErrorState(message: error is ApiException ? error.userMessage : null, onRetry: onRetry);
    }
    return const Center(child: CircularProgressIndicator());
  }
}

class _Pagination extends StatelessWidget {
  const _Pagination({
    required this.offset,
    required this.count,
    required this.total,
    required this.current,
    required this.onPage,
  });

  final int offset;
  final int count;
  final int total;
  final int current;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final hasNext = offset + count < total;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1, color: AppColors.divider),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Text('${offset + 1}–${offset + count} sur $total', style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              IconButton(
                tooltip: 'Page précédente',
                onPressed: current > 1 ? () => onPage(current - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text('Page $current'),
              IconButton(
                tooltip: 'Page suivante',
                onPressed: hasNext ? () => onPage(current + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ],
    );
  }
}