import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../features/favorites/application/favorites_controller.dart';
import '../router/router.dart';
import 'favorite_action.dart';
import 'formatting.dart';

/// Conversion modèle (planshap_core) → carte (planshap_ui), navigation et favori compris.
/// Réutilisé par l'Accueil, Explorer, les fiches et Favoris.
/// Chaque carte est enveloppée dans un Consumer : le cœur suit le FavoritesController
/// sans changer la signature des fonctions.

const _pastBadge = StatusBadge(label: 'Terminé', dense: true);

Widget spaceCardFor(
  BuildContext context,
  SpaceSummary space, {
  CardLayout layout = CardLayout.vertical,
  double width = 240,
}) => Consumer(
  builder: (context, ref, _) {
    final favorite = watchIsFavorite(ref, FavoriteKind.space, space.id, server: space.isFavorite);
    final openNow = space.isOpenNow;
    return SpaceCard(
      name: space.name,
      imageUrl: space.coverUrl,
      typeLabel: space.typeName ?? space.category.name,
      locationLabel: space.communeName == null ? space.cityName : '${space.communeName}, ${space.cityName}',
      distanceLabel: formatDistance(space.distanceM),
      ratingAverage: space.ratingAvg,
      ratingCount: space.ratingCount,
      openingLabel: openNow == null ? null : (openNow ? 'Ouvert' : 'Fermé'),
      isOpen: openNow,
      badge: space.isFeatured ? const StatusBadge(label: 'À la une', tone: BadgeTone.brand, dense: true) : null,
      isFavorite: favorite,
      onFavorite: () => toggleFavorite(context, ref, kind: FavoriteKind.space, id: space.id, current: favorite),
      layout: layout,
      width: width,
      onTap: () => context.push(Routes.space(space.slug)),
    );
  },
);

/// Résultat de recherche d'événements.
Widget eventCardFor(
  BuildContext context,
  EventSummary event, {
  CardLayout layout = CardLayout.vertical,
  double width = 260,
}) => Consumer(
  builder: (context, ref, _) {
    final favorite = watchIsFavorite(ref, FavoriteKind.event, event.id, server: event.isFavorite);
    final category = event.categories.isEmpty ? null : event.categories.first;
    return EventCard(
      title: event.title,
      dateLabel: formatEventWhen(event.startsAt, event.endsAt),
      imageUrl: event.coverUrl,
      placeLabel: event.venue.name,
      distanceLabel: formatDistance(event.distanceM),
      categoryLabel: category?.name,
      categoryColor: category == null ? null : AppColors.fromHex(category.color),
      dayBadge: dayBadge(event.startsAt),
      monthBadge: monthBadge(event.startsAt),
      priceAmount: event.displayPrice,
      badge: event.isPast ? _pastBadge : null,
      isFavorite: favorite,
      onFavorite: () => toggleFavorite(context, ref, kind: FavoriteKind.event, id: event.id, current: favorite),
      layout: layout,
      width: width,
      onTap: () => context.push(Routes.event(event.slug)),
    );
  },
);

/// Résultat de recherche d'annonces (badge = type : Happy hour, Promotion…).
Widget announcementCardFor(
  BuildContext context,
  AnnouncementSummary announcement, {
  CardLayout layout = CardLayout.vertical,
  double width = 260,
}) => Consumer(
  builder: (context, ref, _) {
    final favorite = watchIsFavorite(ref, FavoriteKind.announcement, announcement.id, server: announcement.isFavorite);
    return AnnouncementCard(
      title: announcement.title,
      spaceName: announcement.space.name,
      imageUrl: announcement.imageUrl,
      periodLabel: formatAnnouncementPeriod(announcement.startsAt, announcement.endsAt),
      locationLabel: announcement.locationLabel,
      distanceLabel: formatDistance(announcement.distanceM),
      priceAmount: announcement.displayPrice,
      badge: announcement.isPast
          ? _pastBadge
          : StatusBadge(label: announcement.type.label, tone: BadgeTone.brand, dense: true),
      isFavorite: favorite,
      onFavorite: () =>
          toggleFavorite(context, ref, kind: FavoriteKind.announcement, id: announcement.id, current: favorite),
      layout: layout,
      width: width,
      onTap: () => context.push(Routes.announcement(announcement.slug)),
    );
  },
);

/// Carte du flux unifié (Accueil « À la une », Explorer › Annonces).
Widget feedCardFor(
  BuildContext context,
  FeedCard card, {
  CardLayout layout = CardLayout.vertical,
  double width = 260,
}) => Consumer(
  builder: (context, ref, _) {
    final Widget? badge = card.isPast
        ? _pastBadge
        : card.hasTicketing
        ? const StatusBadge(
            label: 'Billets',
            tone: BadgeTone.brand,
            icon: Icons.confirmation_number_outlined,
            dense: true,
          )
        : null;

    final category = card.categories.isEmpty ? null : card.categories.first;

    // Type inconnu : pas de cœur (isFavorite null), pas de navigation.
    final kind = switch (card.kind) {
      FeedCardKind.event => FavoriteKind.event,
      FeedCardKind.announcement => FavoriteKind.announcement,
      FeedCardKind.unknown => null,
    };
    final favorite = kind == null ? null : watchIsFavorite(ref, kind, card.id, server: card.isFavorite);
    final VoidCallback? onFavorite = (kind == null || favorite == null)
        ? null
        : () => toggleFavorite(context, ref, kind: kind, id: card.id, current: favorite);

    return switch (card.kind) {
      FeedCardKind.announcement => AnnouncementCard(
        title: card.title,
        spaceName: card.placeName,
        imageUrl: card.imageUrl,
        periodLabel: formatAnnouncementPeriod(card.startsAt, card.endsAt),
        locationLabel: card.locationLabel,
        distanceLabel: formatDistance(card.distanceM),
        priceAmount: card.displayPrice,
        badge: badge,
        isFavorite: favorite,
        onFavorite: onFavorite,
        layout: layout,
        width: width,
        onTap: () => context.push(Routes.announcement(card.slug)),
      ),
      _ => EventCard(
        title: card.title,
        dateLabel: formatEventWhen(card.startsAt, card.endsAt),
        imageUrl: card.imageUrl,
        placeLabel: card.placeName,
        distanceLabel: formatDistance(card.distanceM),
        categoryLabel: category?.name,
        categoryColor: category == null ? null : AppColors.fromHex(category.color),
        dayBadge: dayBadge(card.startsAt),
        monthBadge: monthBadge(card.startsAt),
        priceAmount: card.displayPrice,
        badge: badge,
        isFavorite: favorite,
        onFavorite: onFavorite,
        layout: layout,
        width: width,
        onTap: card.isEvent ? () => context.push(Routes.event(card.slug)) : null,
      ),
    };
  },
);
