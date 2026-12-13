import 'package:flutter/material.dart';

/// Clés d'icônes du catalogue (backend/scripts/seed_catalog.py) → icônes Material.
/// Partagé par l'app mobile et le dashboard ; une clé inconnue reçoit l'icône de repli.
const Map<String, IconData> catalogIcons = {
  // Catégories de lieux
  'restaurant': Icons.restaurant_rounded,
  'hotel': Icons.hotel_rounded,
  'beach': Icons.beach_access_rounded,
  'museum': Icons.museum_rounded,
  'place': Icons.place_rounded,
  'leisure': Icons.attractions_rounded,
  'bar': Icons.local_bar_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'apartment': Icons.apartment_rounded,

  // Catégories d'événements
  'concert': Icons.mic_rounded,
  'party': Icons.celebration_rounded,
  'nightlife': Icons.nightlife_rounded,
  'brunch': Icons.brunch_dining_rounded,
  'exhibition': Icons.palette_rounded,
  'festival': Icons.festival_rounded,
  'show': Icons.theater_comedy_rounded,
  'conference': Icons.co_present_rounded,
  'sport': Icons.sports_soccer_rounded,
  'culture': Icons.account_balance_rounded,

  // Services (équipements)
  'wifi': Icons.wifi_rounded,
  'parking': Icons.local_parking_rounded,
  'ac': Icons.ac_unit_rounded,
  'terrace': Icons.deck_rounded,
  'pool': Icons.pool_rounded,
  'sea_view': Icons.water_rounded,
  'live_music': Icons.music_note_rounded,
  'kids': Icons.child_care_rounded,
  'accessible': Icons.accessible_rounded,
  'booking': Icons.event_available_rounded,
  'delivery': Icons.delivery_dining_rounded,
  'mobile_money': Icons.phone_android_rounded,
  'card': Icons.credit_card_rounded,

  // Centres d'intérêt
  'wellness': Icons.spa_rounded,
  'heritage': Icons.account_balance_rounded,
  'other': Icons.interests_rounded,
};

/// Icône de repli d'une clé inconnue ou absente.
const IconData catalogFallbackIcon = Icons.category_rounded;

/// Icône d'une catégorie, d'un service ou d'un centre d'intérêt.
IconData catalogIcon(String? name) => catalogIcons[name] ?? catalogFallbackIcon;

/// La clé a-t-elle une icône dédiée ?
bool isKnownCatalogIcon(String? name) => catalogIcons.containsKey(name);