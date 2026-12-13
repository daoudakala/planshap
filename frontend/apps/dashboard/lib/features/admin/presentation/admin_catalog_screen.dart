import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/system_screens.dart';
import '../../../shared/tab_link_bar.dart';
import '../application/admin_referentials.dart';
import 'admin_referential_widgets.dart';

/// /admin/catalog?tab=… : catégories de lieux (et leurs types), services, catégories d'événements,
/// centres d'intérêt.
class AdminCatalogScreen extends ConsumerWidget {
  const AdminCatalogScreen({super.key, required this.selection});

  final CatalogSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = <TabLink>[
      for (final tab in CatalogTab.values)
        (label: tab.label, icon: tab.icon, location: adminCatalogLocation((tab: tab, categoryId: null))),
    ];
    final body = switch (selection.tab) {
      CatalogTab.categories => _CategoriesTab(categoryId: selection.categoryId),
      CatalogTab.services => const _ServicesTab(),
      CatalogTab.eventCategories => const _EventCategoriesTab(),
      CatalogTab.interests => const _InterestsTab(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Catalogue',
          subtitle: 'Catégories, types, services et centres d’intérêt proposés dans l’app et les formulaires.',
        ),
        TabLinkBar(tabs: tabs, current: selection.tab.index),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.lg),
            child: body,
          ),
        ),
      ],
    );
  }
}

Future<void> _toggle(BuildContext context, WidgetRef ref, ReferentialKind kind, String id, String name, bool active) =>
    toggleReferentialActive(context, ref, kind: kind, id: id, name: name, active: active);

/// Liste seule, largeur limitée.
class _Single extends StatelessWidget {
  const _Single({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child),
  );
}

// ---------------------------------------------------------------------------
// Catégories de lieux + types
// ---------------------------------------------------------------------------

class _CategoriesTab extends ConsumerWidget {
  const _CategoriesTab({required this.categoryId});

  final String? categoryId;

  void _open(BuildContext context, String? id) =>
      context.go(adminCatalogLocation((tab: CatalogTab.categories, categoryId: id)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(adminCategoriesProvider);
    final openId = categoryId;
    final typesAsync = openId == null ? null : ref.watch(adminSpaceTypesProvider(openId));
    final openName = categoriesAsync.value?.where((c) => c.id == openId).firstOrNull?.name;

    Future<void> editCategory(CategoryAdmin? category) => showReferentialEditor(
      context,
      ref,
      title: category == null ? 'Nouvelle catégorie de lieux' : 'Modifier la catégorie',
      icon: IconMode.required,
      color: true,
      description: true,
      showOnHome: true,
      initial: ReferentialValues(
        name: category?.name ?? '',
        sortOrder: category?.sortOrder ?? 0,
        icon: category?.icon,
        color: category?.color,
        description: category?.description,
        showOnHome: category?.showOnHome ?? true,
      ),
      save: (v) {
        final input = CategoryInput(
          name: v.name,
          icon: v.icon!,
          color: v.color!,
          description: v.description,
          showOnHome: v.showOnHome,
          sortOrder: v.sortOrder,
        );
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return category == null ? repository.createCategory(input) : repository.updateCategory(category.id, input);
      },
    );

    Future<void> editType(SpaceTypeAdmin? type, String categoryId) => showReferentialEditor(
      context,
      ref,
      title: type == null ? 'Nouveau type de lieu' : 'Modifier le type',
      initial: ReferentialValues(name: type?.name ?? '', sortOrder: type?.sortOrder ?? 0),
      save: (v) {
        final input = SpaceTypeInput(name: v.name, sortOrder: v.sortOrder);
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return type == null ? repository.createSpaceType(categoryId, input) : repository.updateSpaceType(type.id, input);
      },
    );

    final categories = ReferentialColumn<CategoryAdmin>(
      title: 'Catégories',
      async: categoriesAsync,
      onAdd: () => editCategory(null),
      onRetry: () => ref.invalidate(adminCategoriesProvider),
      tileBuilder: (category) => ReferentialTile(
        name: category.name,
        subtitle: category.description,
        leading: CatalogIconChip(icon: category.icon, color: category.color),
        badges: [if (category.showOnHome) const StatusBadge(label: 'Accueil', tone: BadgeTone.brand, dense: true)],
        active: category.isActive,
        selected: category.id == openId,
        onTap: () => _open(context, category.id),
        onEdit: () => editCategory(category),
        onToggleActive: () =>
            _toggle(context, ref, ReferentialKind.category, category.id, category.name, category.isActive),
      ),
    );

    final types = ReferentialColumn<SpaceTypeAdmin>(
      title: openName == null ? 'Types' : 'Types · $openName',
      async: typesAsync,
      placeholder: 'Choisissez une catégorie pour voir ses types.',
      onAdd: openId == null ? null : () => editType(null, openId),
      onRetry: () => ref.invalidate(adminSpaceTypesProvider),
      emptyMessage: 'Aucun type dans cette catégorie.',
      tileBuilder: (type) => ReferentialTile(
        name: type.name,
        active: type.isActive,
        onEdit: () => editType(type, type.categoryId),
        onToggleActive: () => _toggle(context, ref, ReferentialKind.spaceType, type.id, type.name, type.isActive),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: categories),
              const VerticalDivider(width: AppSpacing.lg, color: AppColors.divider),
              Expanded(child: types),
            ],
          );
        }
        if (openId == null) return categories;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _open(context, null),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Toutes les catégories'),
              ),
            ),
            Expanded(child: types),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Services
// ---------------------------------------------------------------------------

class _ServicesTab extends ConsumerWidget {
  const _ServicesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> edit(ServiceAdmin? service) => showReferentialEditor(
      context,
      ref,
      title: service == null ? 'Nouveau service' : 'Modifier le service',
      icon: IconMode.required,
      initial: ReferentialValues(name: service?.name ?? '', sortOrder: service?.sortOrder ?? 0, icon: service?.icon),
      save: (v) {
        final input = ServiceInput(name: v.name, icon: v.icon!, sortOrder: v.sortOrder);
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return service == null ? repository.createService(input) : repository.updateService(service.id, input);
      },
    );

    return _Single(
      child: ReferentialColumn<ServiceAdmin>(
        title: 'Services',
        async: ref.watch(adminServicesProvider),
        onAdd: () => edit(null),
        onRetry: () => ref.invalidate(adminServicesProvider),
        tileBuilder: (service) => ReferentialTile(
          name: service.name,
          leading: CatalogIconChip(icon: service.icon),
          active: service.isActive,
          onEdit: () => edit(service),
          onToggleActive: () =>
              _toggle(context, ref, ReferentialKind.service, service.id, service.name, service.isActive),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Catégories d'événements
// ---------------------------------------------------------------------------

class _EventCategoriesTab extends ConsumerWidget {
  const _EventCategoriesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> edit(EventCategoryAdmin? category) => showReferentialEditor(
      context,
      ref,
      title: category == null ? 'Nouvelle catégorie d’événements' : 'Modifier la catégorie',
      icon: IconMode.required,
      color: true,
      initial: ReferentialValues(
        name: category?.name ?? '',
        sortOrder: category?.sortOrder ?? 0,
        icon: category?.icon,
        color: category?.color,
      ),
      save: (v) {
        final input = EventCategoryInput(name: v.name, icon: v.icon!, color: v.color!, sortOrder: v.sortOrder);
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return category == null
            ? repository.createEventCategory(input)
            : repository.updateEventCategory(category.id, input);
      },
    );

    return _Single(
      child: ReferentialColumn<EventCategoryAdmin>(
        title: 'Catégories d’événements',
        async: ref.watch(adminEventCategoriesProvider),
        onAdd: () => edit(null),
        onRetry: () => ref.invalidate(adminEventCategoriesProvider),
        tileBuilder: (category) => ReferentialTile(
          name: category.name,
          leading: CatalogIconChip(icon: category.icon, color: category.color),
          active: category.isActive,
          onEdit: () => edit(category),
          onToggleActive: () =>
              _toggle(context, ref, ReferentialKind.eventCategory, category.id, category.name, category.isActive),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Centres d'intérêt
// ---------------------------------------------------------------------------

class _InterestsTab extends ConsumerWidget {
  const _InterestsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(adminCategoriesProvider).value ?? const <CategoryAdmin>[];
    final eventCategories = ref.watch(adminEventCategoriesProvider).value ?? const <EventCategoryAdmin>[];

    String? linkOf(InterestAdmin interest) {
      final category = categories.where((c) => c.id == interest.categoryId).firstOrNull;
      if (category != null) return 'Lieux · ${category.name}';
      final eventCategory = eventCategories.where((c) => c.id == interest.eventCategoryId).firstOrNull;
      return eventCategory == null ? null : 'Événements · ${eventCategory.name}';
    }

    Future<void> edit(InterestAdmin? interest) => showReferentialEditor(
      context,
      ref,
      title: interest == null ? 'Nouveau centre d’intérêt' : 'Modifier le centre d’intérêt',
      icon: IconMode.optional,
      links: (categories: categories, eventCategories: eventCategories),
      initial: ReferentialValues(
        name: interest?.name ?? '',
        sortOrder: interest?.sortOrder ?? 0,
        icon: interest?.icon,
        categoryId: interest?.categoryId,
        eventCategoryId: interest?.eventCategoryId,
      ),
      save: (v) {
        final input = InterestInput(
          name: v.name,
          icon: v.icon,
          categoryId: v.categoryId,
          eventCategoryId: v.eventCategoryId,
          sortOrder: v.sortOrder,
        );
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return interest == null ? repository.createInterest(input) : repository.updateInterest(interest.id, input);
      },
    );

    return _Single(
      child: ReferentialColumn<InterestAdmin>(
        title: 'Centres d’intérêt',
        async: ref.watch(adminInterestsProvider),
        onAdd: () => edit(null),
        onRetry: () => ref.invalidate(adminInterestsProvider),
        tileBuilder: (interest) => ReferentialTile(
          name: interest.name,
          subtitle: linkOf(interest),
          leading: CatalogIconChip(icon: interest.icon),
          active: interest.isActive,
          onEdit: () => edit(interest),
          onToggleActive: () =>
              _toggle(context, ref, ReferentialKind.interest, interest.id, interest.name, interest.isActive),
        ),
      ),
    );
  }
}