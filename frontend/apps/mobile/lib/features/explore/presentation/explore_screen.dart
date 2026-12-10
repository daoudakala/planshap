import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../router/router.dart';
import '../application/explore_filters.dart';
import 'explore_tab_view.dart';

/// Demande de focus sur la recherche d'un onglet (paramètre `focus=search` de l'Accueil).
/// Consommée par l'onglet visé, même s'il n'était pas encore construit.
class SearchFocusRequest extends Notifier<ExploreTab?> {
  @override
  ExploreTab? build() => null;

  void request(ExploreTab tab) => state = tab;

  void consume() => state = null;
}

final searchFocusRequestProvider = NotifierProvider<SearchFocusRequest, ExploreTab?>(SearchFocusRequest.new);

/// /explore : Lieux · Événements · Annonces (flux unifié).
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  String? _handledEntry;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: ExploreTab.values.length,
      vsync: this,
      initialIndex: ref.read(exploreTabProvider).index,
    )..addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabs.indexIsChanging) return;
    ref.read(exploreTabProvider.notifier).select(ExploreTab.values[_tabs.index]);
  }

  /// Paramètres de l'Accueil : appliqués une fois, puis retirés de l'URL
  /// (le même raccourci fonctionnera la fois suivante).
  void _handleEntry(Uri uri) {
    if (uri.queryParameters.isEmpty) {
      _handledEntry = null;
      return;
    }
    final key = uri.toString();
    if (key == _handledEntry) return;
    _handledEntry = key;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final entry = ExploreEntry.fromQuery(uri.queryParameters);
      ref.read(exploreTabProvider.notifier).openEntry(entry);
      if (entry.focusSearch) {
        ref.read(searchFocusRequestProvider.notifier).request(ref.read(exploreTabProvider));
      }
      context.go(Routes.explore);
    });
  }

  @override
  Widget build(BuildContext context) {
    _handleEntry(GoRouterState.of(context).uri);

    ref.listen<ExploreTab>(exploreTabProvider, (_, tab) {
      if (_tabs.index != tab.index) _tabs.animateTo(tab.index);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorer'),
        bottom: TabBar(
          controller: _tabs,
          tabs: [for (final tab in ExploreTab.values) Tab(text: tab.label)],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [for (final tab in ExploreTab.values) ExploreTabView(tab: tab)],
      ),
    );
  }
}
