import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_filters.freezed.dart';

// ======================================================================
// Enums de filtres (valeurs exactes du backend dans `wire`, libellés FR dans `label`)
// ======================================================================

/// core/filters.DatePreset. Les périodes sont calculées par le backend (heure d'Abidjan).
@JsonEnum(valueField: 'wire')
enum DatePreset {
  today('today', "Aujourd'hui"),
  tonight('tonight', 'Ce soir'),
  tomorrow('tomorrow', 'Demain'),
  thisWeek('this_week', 'Cette semaine'),
  weekend('weekend', 'Ce week-end'),
  nextWeek('next_week', 'Semaine prochaine'),
  custom('custom', 'Choisir des dates');

  const DatePreset(this.wire, this.label);
  final String wire;
  final String label;
}

/// core/filters.PriceFilter.
@JsonEnum(valueField: 'wire')
enum PriceFilter {
  free('free', 'Gratuit'),
  paid('paid', 'Payant');

  const PriceFilter(this.wire, this.label);
  final String wire;
  final String label;
}

/// core/enums.PriceLevel (budget d'un lieu).
@JsonEnum(valueField: 'wire')
enum PriceLevel {
  free('free', 'Gratuit'),
  budget('budget', 'Économique'),
  moderate('moderate', 'Moyen'),
  premium('premium', 'Premium');

  const PriceLevel(this.wire, this.label);
  final String wire;
  final String label;
}

/// core/enums.AnnouncementType. `new` est réservé en Dart → novelty.
@JsonEnum(valueField: 'wire')
enum AnnouncementType {
  promotion('promotion', 'Promotion'),
  happyHour('happy_hour', 'Happy hour'),
  party('party', 'Soirée'),
  information('information', 'Information'),
  novelty('new', 'Nouveauté'),
  specialOffer('special_offer', 'Offre spéciale'),
  entertainment('entertainment', 'Animation'),
  unknown('unknown', 'Autre');

  const AnnouncementType(this.wire, this.label);
  final String wire;
  final String label;
}

/// feed/schemas.FeedKind.
@JsonEnum(valueField: 'wire')
enum FeedKind {
  all('all', 'Tout'),
  events('events', 'Événements'),
  announcements('announcements', 'Annonces');

  const FeedKind(this.wire, this.label);
  final String wire;
  final String label;
}

/// Tris (EventSort, SpaceSort, AnnouncementSort, FeedSort réunis) ;
/// chaque cible déclare ceux qu'elle accepte.
/// Tris (EventSort, SpaceSort, AnnouncementSort, FeedSort réunis) ;
/// chaque cible déclare ceux qu'elle accepte.
@JsonEnum(valueField: 'wire')
enum SearchSort {
  relevance('relevance', 'Pertinence'),
  date('date', 'Date'),
  price('price', 'Prix'),
  distance('distance', 'Distance'),
  popular('popular', 'Popularité'),
  rating('rating', 'Mieux notés');

  const SearchSort(this.wire, this.label);
  final String wire;
  final String label;
}

/// Endpoint de recherche visé : décide quels paramètres sont envoyés.
/// Endpoint de recherche visé : décide quels paramètres sont envoyés.
enum SearchTarget {
  // EventSort
  events(
    path: '/events',
    sorts: {
      SearchSort.relevance,
      SearchSort.date,
      SearchSort.price,
      SearchSort.distance,
      SearchSort.popular,
    },
  ),
  // AnnouncementSort
  announcements(
    path: '/announcements',
    sorts: {
      SearchSort.relevance,
      SearchSort.date,
      SearchSort.price,
      SearchSort.distance,
      SearchSort.popular,
    },
  ),
  // SpaceSort : pas de date ni de prix, mais « Mieux notés »
  spaces(
    path: '/spaces',
    sorts: {
      SearchSort.relevance,
      SearchSort.distance,
      SearchSort.rating,
      SearchSort.popular,
    },
  ),
  // FeedSort
  feed(
    path: '/feed',
    sorts: {
      SearchSort.relevance,
      SearchSort.date,
      SearchSort.price,
      SearchSort.distance,
      SearchSort.popular,
    },
  );

  const SearchTarget({required this.path, required this.sorts});

  final String path;
  final Set<SearchSort> sorts;

  /// Les lieux n'ont ni dates ni prix FCFA (budget par price_levels).
  bool get isSpaces => this == SearchTarget.spaces;
}

/// Date au format attendu par FastAPI (`date`) : AAAA-MM-JJ.
String formatApiDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

// ======================================================================
// SearchFilters
// ======================================================================

/// Filtres de recherche communs à tous les écrans (miroir des Query des routers).
///
/// Une seule source de vérité ; `toQuery(target)` n'envoie que ce que l'endpoint accepte.
@freezed
abstract class SearchFilters with _$SearchFilters {
  const SearchFilters._();

  const factory SearchFilters({
    /// Recherche texte (sans accents, tolérante aux fautes côté backend).
    String? q,

    // --- Catégories ---
    /// Chips d'événements (concerts, soirees…) : combinées en OU.
    @Default(<String>{}) Set<String> categorySlugs,

    /// Lieux : une seule catégorie (restaurants, hotels…).
    String? spaceCategorySlug,
    String? spaceTypeId,

    // --- Portée (page d'un organisateur, d'un lieu) ---
    String? organizerId,
    String? spaceId,

    // --- Localisation ---
    String? cityId,
    String? communeId,
    String? neighborhoodId,
    double? lat,
    double? lng,
    double? radiusKm,

    // --- Prix (événements, annonces, flux) ---
    PriceFilter? price,
    int? priceMin,
    int? priceMax,

    // --- Dates (événements, annonces, flux) ---
    DatePreset? datePreset,
    DateTime? dateFrom,
    DateTime? dateTo,

    // --- Lieux ---
    @Default(<PriceLevel>{}) Set<PriceLevel> priceLevels,
    double? minRating,
    @Default(false) bool openNow,

    /// Services requis : TOUS doivent être présents.
    @Default(<String>{}) Set<String> serviceIds,

    // --- Annonces ---
    @Default(<AnnouncementType>{}) Set<AnnouncementType> announcementTypes,

    // --- Flux ---
    @Default(FeedKind.all) FeedKind feedKind,

    // --- Commun ---
    @Default(false) bool featuredOnly,
    SearchSort? sort,
  }) = _SearchFilters;

  bool get hasPosition => lat != null && lng != null;

  /// Paramètres de requête pour [target] (valeurs vides retirées ensuite par ApiClient).
  Map<String, Object?> toQuery(SearchTarget target) {
    final position = hasPosition;
    final sortValue = sort;
    final sendSort =
        sortValue != null &&
        target.sorts.contains(sortValue) &&
        (sortValue != SearchSort.distance || position);

    final query = <String, Object?>{
      'q': q?.trim(),
      'city_id': cityId,
      'commune_id': communeId,
      'neighborhood_id': neighborhoodId,
      // lat et lng toujours ensemble ; rayon seulement avec une position
      if (position) 'lat': lat,
      if (position) 'lng': lng,
      // Rayon : ]0 ; 200] km côté backend
      if (position && (radiusKm ?? 0) > 0)
        'radius_km': radiusKm!.clamp(0, 200).toDouble(),
      if (featuredOnly) 'featured_only': true,
      if (sendSort) 'sort': sortValue.wire,
    };

    switch (target) {
      case SearchTarget.spaces:
        query.addAll({
          'category_slug': spaceCategorySlug,
          'space_type_id': spaceTypeId,
          'price_levels': [for (final level in priceLevels) level.wire],
          'min_rating': minRating,
          if (openNow) 'open_now': true,
          'service_ids': serviceIds.toList(),
        });
      case SearchTarget.events:
        query.addAll({
          ..._eventLikeQuery(),
          'organizer_id': organizerId,
          'space_id': spaceId,
        });
      case SearchTarget.announcements:
        query.addAll({
          ..._eventLikeQuery(),
          'types': [
            for (final type in announcementTypes)
              if (type != AnnouncementType.unknown) type.wire,
          ],
          'space_id': spaceId,
        });
      case SearchTarget.feed:
        query.addAll({
          ..._eventLikeQuery(),
          if (feedKind != FeedKind.all) 'kind': feedKind.wire,
        });
    }
    return query;
  }

  /// Chips de catégories, prix et dates (événements, annonces, flux).
  /// Chips de catégories, prix et dates (événements, annonces, flux).
  /// Combinaisons refusées par le backend (422) jamais envoyées.
  Map<String, Object?> _eventLikeQuery() {
    final preset = datePreset;
    final from = dateFrom;
    final to = dateTo;
    final isFree = price == PriceFilter.free;
    final hasCustomDates =
        preset == DatePreset.custom && (from != null || to != null);
    // « Choisir des dates » sans date : ignoré
    final sendPreset =
        preset != null && (preset != DatePreset.custom || hasCustomDates);

    // Bornes inversées : remises dans l'ordre
    var min = priceMin;
    var max = priceMax;
    if (min != null && max != null && min > max) (min, max) = (max, min);

    return {
      'event_category_slugs': categorySlugs.toList(),
      'price': price?.wire,
      // « Gratuit » ne peut pas avoir de fourchette de prix
      if (!isFree) 'price_min': min,
      if (!isFree) 'price_max': max,
      if (sendPreset) 'date_preset': preset.wire,
      if (hasCustomDates && from != null) 'date_from': formatApiDate(from),
      if (hasCustomDates && to != null) 'date_to': formatApiDate(to),
    };
  }

  /// Pastille du bouton « Filtres » : groupes réglés dans la feuille
  /// (hors texte, chips de catégories et tri, visibles ailleurs).
  /// Pastille du bouton « Filtres » : groupes réglés dans la feuille
  /// (hors texte, chips de catégories et tri, visibles ailleurs).
  int activeCount(SearchTarget target) {
    var count = 0;
    if (cityId != null || communeId != null || neighborhoodId != null) count++;
    if (radiusKm != null && hasPosition) count++;
    if (featuredOnly) count++;

    if (target.isSpaces) {
      if (spaceTypeId != null) count++;
      if (priceLevels.isNotEmpty) count++;
      if (minRating != null) count++;
      if (openNow) count++;
      if (serviceIds.isNotEmpty) count++;
    } else {
      final hasDates =
          datePreset != null &&
          (datePreset != DatePreset.custom ||
              dateFrom != null ||
              dateTo != null);
      if (hasDates) count++;
      if (price != null || priceMin != null || priceMax != null) count++;
      if (target == SearchTarget.announcements && announcementTypes.isNotEmpty) {
        count++;
      }
    }
    return count;
  }

  /// « Réinitialiser » : tout est effacé sauf la position, la portée et le type de flux.
  SearchFilters reset() => SearchFilters(
    lat: lat,
    lng: lng,
    organizerId: organizerId,
    spaceId: spaceId,
    feedKind: feedKind,
  );
}
