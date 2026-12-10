import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import 'card_parts.dart';
import 'price_text.dart';

/// Disposition d'une carte : carrousel (verticale) ou liste de résultats (horizontale).
enum CardLayout { vertical, horizontal }

/// Carte événement.
///
/// Ex. `EventCard(title: e.title, dateLabel: 'Sam. 14 déc. · 20 h', priceAmount: e.isFree ? 0 : e.priceFrom, …)`
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.title,
    required this.dateLabel,
    this.imageUrl,
    this.placeLabel,
    this.distanceLabel,
    this.categoryLabel,
    this.categoryColor,
    this.dayBadge,
    this.monthBadge,
    this.priceAmount,
    this.priceFrom = true,
    this.badge,
    this.isFavorite,
    this.onFavorite,
    this.onTap,
    this.layout = CardLayout.vertical,
    this.width = 260,
  });

  final String title;
  final String dateLabel;
  final String? imageUrl;
  final String? placeLabel;
  final String? distanceLabel;
  final String? categoryLabel;
  final Color? categoryColor;

  /// Pastille de date sur l'image (« 14 », « déc. »).
  final String? dayBadge;
  final String? monthBadge;

  /// 0 = gratuit ; null = pas de prix affiché.
  final int? priceAmount;
  final bool priceFrom;

  /// Ex. StatusBadge(label: 'Complet', tone: BadgeTone.error, dense: true).
  final Widget? badge;

  /// null = pas de bouton favori (visiteur non connecté, dashboard).
  final bool? isFavorite;
  final VoidCallback? onFavorite;
  final VoidCallback? onTap;
  final CardLayout layout;

  /// Largeur en disposition verticale (carrousel).
  final double width;

  @override
  Widget build(BuildContext context) {
    final compact = layout == CardLayout.horizontal;
    final dateBadge = (dayBadge != null && monthBadge != null && !compact)
        ? CardDateBadge(day: dayBadge!, month: monthBadge!)
        : null;

    return _CardShell(
      layout: layout,
      width: width,
      onTap: onTap,
      cover: CardCover(
        imageUrl: imageUrl,
        compact: compact,
        topLeft: dateBadge ?? badge,
        bottomLeft: dateBadge != null ? badge : null,
        topRight: _favorite(isFavorite, onFavorite, compact),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (categoryLabel != null) ...[
            Text(
              categoryLabel!.toUpperCase(),
              style: AppTypography.overline.copyWith(color: categoryColor ?? AppColors.primary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xxs),
          ],
          Text(title, style: AppTypography.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.xs + 2),
          MetaLine(icon: Icons.calendar_today_outlined, text: dateLabel),
          if (placeLabel != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            MetaLine(icon: Icons.place_outlined, text: _join(placeLabel!, distanceLabel)),
          ],
          if (priceAmount != null) ...[
            const SizedBox(height: AppSpacing.sm),
            PriceText(priceAmount, from: priceFrom),
          ],
        ],
      ),
    );
  }
}

/// Carte lieu (maquis, hôtel, plage…).
class SpaceCard extends StatelessWidget {
  const SpaceCard({
    super.key,
    required this.name,
    this.imageUrl,
    this.typeLabel,
    this.locationLabel,
    this.distanceLabel,
    this.ratingAverage,
    this.ratingCount,
    this.openingLabel,
    this.isOpen,
    this.badge,
    this.isFavorite,
    this.onFavorite,
    this.onTap,
    this.layout = CardLayout.vertical,
    this.width = 260,
  });

  final String name;
  final String? imageUrl;

  /// « Maquis », « Hôtel »…
  final String? typeLabel;

  /// « Cocody, Abidjan ».
  final String? locationLabel;
  final String? distanceLabel;
  final double? ratingAverage;
  final int? ratingCount;

  /// « Ouvert · ferme à 23 h » / « Fermé · ouvre à 18 h » (calculé côté backend/app).
  final String? openingLabel;
  final bool? isOpen;
  final Widget? badge;
  final bool? isFavorite;
  final VoidCallback? onFavorite;
  final VoidCallback? onTap;
  final CardLayout layout;
  final double width;

  @override
  Widget build(BuildContext context) {
    final compact = layout == CardLayout.horizontal;
    final rating = ratingAverage;

    return _CardShell(
      layout: layout,
      width: width,
      onTap: onTap,
      cover: CardCover(
        imageUrl: imageUrl,
        compact: compact,
        topLeft: badge,
        topRight: _favorite(isFavorite, onFavorite, compact),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(name, style: AppTypography.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              if (rating != null && (ratingCount ?? 0) > 0) ...[
                const SizedBox(width: AppSpacing.sm),
                const Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  _formatRating(rating),
                  style: AppTypography.label.copyWith(fontSize: 13),
                ),
                Text(' (${ratingCount!})', style: AppTypography.caption),
              ],
            ],
          ),
          if (typeLabel != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(typeLabel!, style: AppTypography.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
          if (locationLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            MetaLine(icon: Icons.place_outlined, text: _join(locationLabel!, distanceLabel)),
          ],
          if (openingLabel != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            MetaLine(
              icon: Icons.schedule,
              text: openingLabel!,
              color: switch (isOpen) {
                true => AppColors.success,
                false => AppColors.error,
                null => null,
              },
            ),
          ],
        ],
      ),
    );
  }

  /// 4.6 → « 4,6 » (format français).
  static String _formatRating(double value) => value.toStringAsFixed(1).replaceAll('.', ',');
}

/// Carte annonce (promotion, soirée à thème, menu du jour… publiée par un lieu).
class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({
    super.key,
    required this.title,
    required this.spaceName,
    this.imageUrl,
    this.periodLabel,
    this.locationLabel,
    this.distanceLabel,
    this.priceAmount,
    this.badge,
    this.isFavorite,
    this.onFavorite,
    this.onTap,
    this.layout = CardLayout.vertical,
    this.width = 260,
  });

  final String title;

  /// Lieu qui publie l'annonce.
  final String spaceName;
  final String? imageUrl;

  /// « Jusqu'au 31 déc. ».
  final String? periodLabel;
  final String? locationLabel;
  final String? distanceLabel;
  final int? priceAmount;
  final Widget? badge;
  final bool? isFavorite;
  final VoidCallback? onFavorite;
  final VoidCallback? onTap;
  final CardLayout layout;
  final double width;

  @override
  Widget build(BuildContext context) {
    final compact = layout == CardLayout.horizontal;

    return _CardShell(
      layout: layout,
      width: width,
      onTap: onTap,
      cover: CardCover(
        imageUrl: imageUrl,
        compact: compact,
        topLeft: badge,
        topRight: _favorite(isFavorite, onFavorite, compact),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            spaceName,
            style: AppTypography.overline.copyWith(color: AppColors.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(title, style: AppTypography.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (periodLabel != null) ...[
            const SizedBox(height: AppSpacing.xs + 2),
            MetaLine(icon: Icons.event_available_outlined, text: periodLabel!),
          ],
          if (locationLabel != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            MetaLine(icon: Icons.place_outlined, text: _join(locationLabel!, distanceLabel)),
          ],
          if (priceAmount != null) ...[
            const SizedBox(height: AppSpacing.sm),
            PriceText(priceAmount),
          ],
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------
// Éléments communs
// ----------------------------------------------------------------------

String _join(String main, String? extra) => extra == null ? main : '$main · $extra';

Widget? _favorite(bool? isFavorite, VoidCallback? onFavorite, bool compact) => isFavorite == null
    ? null
    : FavoriteButton(isFavorite: isFavorite, onPressed: onFavorite, size: compact ? 30 : 36);

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.layout,
    required this.width,
    required this.cover,
    required this.body,
    this.onTap,
  });

  final CardLayout layout;
  final double width;
  final Widget cover;
  final Widget body;
  final VoidCallback? onTap;

  static const double _thumbnail = 104;

  @override
  Widget build(BuildContext context) {
    final content = layout == CardLayout.vertical
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(aspectRatio: AppSizes.coverAspectRatio, child: cover),
              Padding(padding: const EdgeInsets.all(AppSpacing.md), child: body),
            ],
          )
        : Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: AppRadius.mdAll,
                  child: SizedBox.square(dimension: _thumbnail, child: cover),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: body,
                  ),
                ),
              ],
            ),
          );

    return SizedBox(
      width: layout == CardLayout.vertical ? width : null,
      child: DecoratedBox(
        decoration: const BoxDecoration(borderRadius: AppRadius.lgAll, boxShadow: AppShadows.card),
        child: Material(
          color: AppColors.surface,
          borderRadius: AppRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}