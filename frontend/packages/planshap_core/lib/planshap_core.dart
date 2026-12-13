/// Socle partagé PLAN SHAP : configuration, réseau, erreurs, authentification,
/// pagination, filtres, modèles et repositories. Aucun widget.
///
/// Les apps importent uniquement ce fichier :
/// `import 'package:planshap_core/planshap_core.dart';`
library;

// Réexporté pour que les apps n'aient pas à dépendre de dio
export 'package:dio/dio.dart' show CancelToken;

export 'src/config/app_config.dart';
export 'src/errors/api_exception.dart';
export 'src/network/api_client.dart';

export 'src/auth/auth_models.dart';
export 'src/auth/token_storage.dart';
export 'src/modules/users/models.dart';

export 'src/auth/auth_repository.dart';
export 'src/auth/session.dart';
export 'src/auth/token_manager.dart' show SessionEvent, TokenManager;
export 'src/providers.dart';

export 'src/filters/search_filters.dart';
export 'src/pagination/paged_notifier.dart';
export 'src/pagination/paginated.dart';

export 'src/modules/catalog/models.dart';
export 'src/modules/feed/feed_repository.dart';
export 'src/modules/feed/models.dart';
export 'src/modules/geo/geo_repository.dart';
export 'src/modules/geo/models.dart';
export 'src/modules/spaces/models.dart';

export 'src/modules/catalog/catalog_repository.dart';
export 'src/modules/spaces/spaces_repository.dart';
export 'src/modules/spaces/business_spaces_repository.dart';
export 'src/modules/media/models.dart';
export 'src/modules/media/media_repository.dart';
export 'src/modules/media/video.dart';

export 'src/modules/announcements/announcements_repository.dart';
export 'src/modules/announcements/models.dart';
export 'src/modules/announcements/business_announcements_repository.dart';
export 'src/modules/events/events_repository.dart';
export 'src/modules/events/models.dart';
export 'src/modules/events/business_events_repository.dart';
export 'src/modules/ticketing/models.dart';
export 'src/modules/ticketing/ticketing_repository.dart';
export 'src/modules/ticketing/business_ticketing_repository.dart';
export 'src/modules/finance/models.dart';
export 'src/modules/finance/business_finance_repository.dart';
export 'src/modules/stats/models.dart';
export 'src/modules/stats/business_stats_repository.dart';
export 'src/modules/favorites/models.dart';
export 'src/modules/favorites/favorites_repository.dart';
export 'src/modules/reviews/models.dart';
export 'src/modules/reviews/reviews_repository.dart';
export 'src/modules/users/users_repository.dart';
export 'src/modules/scanning/models.dart';
export 'src/modules/scanning/qr_verifier.dart';
export 'src/modules/scanning/scanning_repository.dart';
export 'src/modules/notifications/models.dart';
export 'src/modules/notifications/notifications_repository.dart';
export 'src/modules/organizers/models.dart';
export 'src/modules/organizers/business_organizers_repository.dart';

// Administration
export 'src/modules/admin/models.dart';
export 'src/modules/admin/admin_overview_repository.dart';
export 'src/modules/admin/admin_moderation_repository.dart';
export 'src/modules/admin/admin_organizers_repository.dart';
export 'src/modules/admin/admin_finance_repository.dart';
export 'src/modules/admin/admin_content_repository.dart';
export 'src/modules/admin/admin_users_repository.dart';
export 'src/modules/admin/referential_models.dart';
export 'src/modules/admin/admin_referentials_repository.dart';
export 'src/modules/admin/supervision_models.dart';
export 'src/modules/admin/admin_supervision_repository.dart';
