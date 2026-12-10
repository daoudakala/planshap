import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

const _all = [1, 2, 3, 4, 5];

class _Numbers extends PagedNotifier<int> {
  var failNext = false;

  @override
  int get pageSize => 2;

  @override
  Future<Paginated<int>> fetch(PageRequest request, CancelToken cancelToken) async {
    if (failNext) {
      failNext = false;
      throw const ApiException(code: ApiException.networkError, message: 'Connexion impossible');
    }
    final items = _all.skip(request.offset).take(request.limit).toList();
    return Paginated(
      items: items,
      total: _all.length,
      limit: request.limit,
      offset: request.offset,
      hasMore: request.offset + items.length < _all.length,
    );
  }
}

final _numbers = NotifierProvider<_Numbers, PagedState<int>>(_Numbers.new);

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 1));

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    container.listen(_numbers, (_, _) {});
  });
  tearDown(() => container.dispose());

  test('1re page, puis suite jusqu\'à la fin', () async {
    expect(container.read(_numbers).isFirstLoad, isTrue);
    await _settle();
    expect(container.read(_numbers).items, [1, 2]);

    final notifier = container.read(_numbers.notifier);
    await notifier.loadMore();
    await notifier.loadMore();
    expect(container.read(_numbers).items, _all);
    expect(container.read(_numbers).hasMore, isFalse);

    await notifier.loadMore(); // fin de liste : rien ne se passe
    expect(container.read(_numbers).items, _all);
  });

  test('erreur sur la page suivante : éléments conservés, « Réessayer »', () async {
    await _settle();
    final notifier = container.read(_numbers.notifier)..failNext = true;

    await notifier.loadMore();
    expect(container.read(_numbers).hasMoreError, isTrue);
    expect(container.read(_numbers).items, [1, 2]);

    await notifier.retry();
    expect(container.read(_numbers).items, [1, 2, 3, 4]);
    expect(container.read(_numbers).error, isNull);
  });

  test('mise à jour locale (favori optimiste)', () async {
    await _settle();
    container.read(_numbers.notifier).updateWhere((n) => n == 2, (n) => n * 10);
    expect(container.read(_numbers).items, [1, 20]);
  });
}