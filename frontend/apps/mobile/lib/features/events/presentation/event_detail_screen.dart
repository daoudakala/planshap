import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/contact_actions.dart';
import '../../../shared/detail_scaffold.dart';
import '../../../shared/external_actions.dart';
import '../../../shared/formatting.dart';
import '../../../shared/presentation_video.dart';
import '../../../shared/favorite_action.dart';
import '../../../shared/account_prompt.dart';

/// Fiche événement (GET /events/{slug}), publique. Billets chargés à part.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = eventDetailProvider(slug);
    return DetailView<EventDetail>(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      notFoundTitle: 'Événement introuvable',
      builder: (context, event) => _EventDetailBody(
        event: event,
        onRefresh: () {
          ref.invalidate(ticketTypesProvider(event.summary.id));
          return ref.refresh(provider.future);
        },
      ),
    );
  }
}

String _priceLabel(int amount) => amount == 0 ? 'Gratuit' : formatFcfa(amount);

class _EventDetailBody extends ConsumerWidget {
  const _EventDetailBody({required this.event, required this.onRefresh});

  final EventDetail event;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = event.summary;
    final actions = ref.read(externalActionsProvider);
    final tickets = ref.watch(ticketTypesProvider(s.id));
    final coordinates = event.coordinates;
    final venueSlug = s.venue.spaceSlug;

    final place = [?event.neighborhoodName, s.locationLabel].join(', ');

    return DetailPage(
      images: [?s.coverUrl],
      shareUrl: event.shareUrl,
      shareTitle: s.title,
      favorite: FavoriteOverlayButton(kind: FavoriteKind.event, id: s.id, serverValue: s.isFavorite),
      onRefresh: onRefresh,
      bottomBar: _bottomBar(context, ref, tickets.value),
      children: [
        DetailHeading(
          overline: s.categories.isEmpty ? null : s.categories.map((c) => c.name).join(' · '),
          title: s.title,
          badges: [
            if (s.isPast) const StatusBadge(label: 'Terminé', dense: true),
            if (s.isFeatured) const StatusBadge(label: 'À la une', tone: BadgeTone.brand, dense: true),
            if (event.minAge case final age?) StatusBadge(label: 'Dès $age ans', dense: true),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        DetailInfoRow(icon: Icons.event_outlined, title: formatEventWhen(s.startsAt, s.endsAt)),
        DetailInfoRow(
          icon: Icons.place_outlined,
          title: s.venue.name,
          subtitle: event.address == null ? place : '${event.address} · $place',
          onTap: venueSlug != null
              ? () => context.push(Routes.space(venueSlug))
              : coordinates == null
              ? null
              : () => actions.directions(coordinates, label: s.venue.name),
        ),
        DetailInfoRow(
          icon: Icons.storefront_outlined,
          title: s.organizer.name,
          subtitle: 'Organisateur',
          trailing: s.organizer.isVerified
              ? const Icon(Icons.verified, size: AppSizes.iconMd, color: AppColors.primary)
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        ContactActions(
          phone: event.contactPhone,
          whatsapp: event.contactWhatsapp,
          coordinates: coordinates,
          placeLabel: s.venue.name,
        ),
        if (event.video case final video?)
          PresentationVideoSection(video: video, posterUrl: s.coverUrl, title: s.title),
        if (event.description case final description? when description.trim().isNotEmpty)
          DetailSection(title: 'À propos', child: ExpandableText(description)),
        if (tickets.value case final types? when types.isNotEmpty)
          DetailSection(
            title: 'Billets',
            child: Column(children: [for (final t in types) _TicketTypeTile(type: t)]),
          ),
      ],
    );
  }

  Widget? _bottomBar(BuildContext context, WidgetRef ref, List<TicketTypeSummary>? types) {
    final s = event.summary;
    if (s.isPast) return null;

    final lowest = types == null ? null : lowestOnSalePrice(types);
    final price = lowest ?? s.displayPrice;
    final text = Theme.of(context).textTheme;

    final leading = price == null
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (price > 0) Text('À partir de', style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
              Text(
                price == 0 ? 'Entrée libre' : formatFcfa(price),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          );

    final hasOnlineTickets = types != null && types.any((t) => t.availability.isOnSale);
    if (!hasOnlineTickets) {
      return leading == null ? null : DetailActionBar(leading: leading, actions: const []);
    }

    return DetailActionBar(
      leading: leading,
      actions: [
        FilledButton(
          onPressed: () async {
            if (await ensureSignedIn(
                  context,
                  ref,
                  message: 'Connectez-vous pour réserver vos billets.',
                  icon: Icons.confirmation_number_outlined,
                ) &&
                context.mounted) {
              context.push(Routes.eventTickets(s.slug));
            }
          },
          child: const Text('Réserver'),
        ),
      ],
    );
  }
}

class _TicketTypeTile extends StatelessWidget {
  const _TicketTypeTile({required this.type});

  final TicketTypeSummary type;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final onSale = type.availability.isOnSale;
    final remaining = type.remaining;

    final status = switch (type.availability) {
      TicketAvailability.low when remaining != null => 'Plus que $remaining',
      TicketAvailability.available => null,
      _ => type.availability.label,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.name,
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: onSale ? AppColors.textPrimary : AppColors.textTertiary,
                  ),
                ),
                if (type.description case final description? when description.isNotEmpty)
                  Text(description, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                if (status != null)
                  Text(
                    status,
                    style: text.labelSmall?.copyWith(
                      color: type.availability == TicketAvailability.low ? AppColors.warning : AppColors.textTertiary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            _priceLabel(type.price),
            style: text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: onSale ? AppColors.textPrimary : AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
