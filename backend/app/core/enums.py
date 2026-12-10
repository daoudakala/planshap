"""
Énumérations partagées.

Stockées en enums PostgreSQL natifs (voir pg_enum() ci-dessous).
La valeur stockée en base est la valeur en minuscules (ex. "space_manager").

Ce fichier est complété au fil des modules.
"""

import enum

from sqlalchemy import Enum as SAEnum


def pg_enum(enum_cls: type[enum.Enum], name: str) -> SAEnum:
    """Type SQLAlchemy pour un enum PostgreSQL natif, stockant les .value."""
    return SAEnum(
        enum_cls,
        name=name,
        values_callable=lambda members: [m.value for m in members],
        validate_strings=True,
    )


# ----------------------------------------------------------------------
# Utilisateurs
# ----------------------------------------------------------------------

class UserRole(str, enum.Enum):
    USER = "user"
    SPACE_MANAGER = "space_manager"
    ORGANIZER = "organizer"
    ADMIN = "admin"
    SUPER_ADMIN = "super_admin"


class UserStatus(str, enum.Enum):
    ACTIVE = "active"
    SUSPENDED = "suspended"
    DEACTIVATED = "deactivated"   # supprimé à la demande de l'utilisateur (données anonymisées)


class AccountType(str, enum.Enum):
    """Choix à l'inscription (écran « Quel type de compte ? »). Non stocké tel quel."""
    VISITOR = "visitor"
    ESTABLISHMENT = "establishment"
    ORGANIZER = "organizer"


class Language(str, enum.Enum):
    FR = "fr"
    EN = "en"


# Rôles attribués à l'inscription selon le type de compte
ACCOUNT_TYPE_ROLES: dict[AccountType, list[UserRole]] = {
    AccountType.VISITOR: [UserRole.USER],
    AccountType.ESTABLISHMENT: [UserRole.USER, UserRole.SPACE_MANAGER],
    AccountType.ORGANIZER: [UserRole.USER, UserRole.ORGANIZER],
}


# ----------------------------------------------------------------------
# Espaces
# ----------------------------------------------------------------------

class SpaceStatus(str, enum.Enum):
    DRAFT = "draft"                     # en cours de saisie par l'établissement
    PENDING_REVIEW = "pending_review"   # soumis, en attente de validation admin
    PUBLISHED = "published"             # visible du public
    REJECTED = "rejected"               # refusé par l'admin (motif fourni), modifiable puis re-soumis
    SUSPENDED = "suspended"             # retiré par l'admin
    ARCHIVED = "archived"               # fermé définitivement (conservé pour l'historique)


class PriceLevel(str, enum.Enum):
    """Filtre Budget (cahier des charges §11)."""
    FREE = "free"           # Gratuit
    BUDGET = "budget"       # Économique
    MODERATE = "moderate"   # Moyen
    PREMIUM = "premium"     # Premium


class SpaceManagerRole(str, enum.Enum):
    OWNER = "owner"     # gère la fiche et son équipe
    EDITOR = "editor"   # modifie la fiche, sans gérer l'équipe


# ----------------------------------------------------------------------
# Avis
# ----------------------------------------------------------------------

class ReviewStatus(str, enum.Enum):
    PUBLISHED = "published"   # visible et compté dans la note
    HIDDEN = "hidden"         # masqué (modération ou seuil de signalements), non compté


class ReportReason(str, enum.Enum):
    SPAM = "spam"               # publicité, contenu sans rapport
    OFFENSIVE = "offensive"     # propos insultants, haineux
    FAKE = "fake"               # faux avis
    OTHER = "other"


class ReportStatus(str, enum.Enum):
    OPEN = "open"               # à traiter
    RESOLVED = "resolved"       # signalement fondé, avis masqué
    DISMISSED = "dismissed"     # signalement rejeté, avis maintenu


# ----------------------------------------------------------------------
# Annonces
# ----------------------------------------------------------------------

class AnnouncementType(str, enum.Enum):
    """Types du cahier des charges §17."""
    PROMOTION = "promotion"
    HAPPY_HOUR = "happy_hour"
    PARTY = "party"                     # soirée
    INFORMATION = "information"
    NEW = "new"                         # nouveauté
    SPECIAL_OFFER = "special_offer"
    ENTERTAINMENT = "entertainment"     # animation


class AnnouncementStatus(str, enum.Enum):
    DRAFT = "draft"             # en préparation
    PUBLISHED = "published"     # visible tant que sa date de fin n'est pas passée
    WITHDRAWN = "withdrawn"     # retirée par l'établissement
    REMOVED = "removed"         # retirée par l'admin (motif fourni)


# ----------------------------------------------------------------------
# Organisateurs
# ----------------------------------------------------------------------

class OrganizerStatus(str, enum.Enum):
    ACTIVE = "active"
    SUSPENDED = "suspended"     # par l'admin : plus de création d'événements ni de ventes


class VerificationLevel(enum.IntEnum):
    """
    Niveaux de vérification (cahier des charges §39). Stocké en entier (1 à 4).
    """
    ACCOUNT_CREATED = 1     # compte organisateur créé
    CONTACT_VERIFIED = 2    # téléphone / e-mail vérifiés
    IDENTITY_VERIFIED = 3   # informations personnelles / professionnelles vérifiées
    SALES_ENABLED = 4       # validé pour vendre des billets


class OrganizerMemberRole(str, enum.Enum):
    OWNER = "owner"             # tout, y compris l'équipe et (plus tard) les retraits
    MANAGER = "manager"         # événements, billets, statistiques
    CONTROLLER = "controller"   # scan des billets uniquement


# ----------------------------------------------------------------------
# Événements
# ----------------------------------------------------------------------

class EventStatus(str, enum.Enum):
    DRAFT = "draft"                     # en préparation
    PENDING_REVIEW = "pending_review"   # soumis à la validation PLAN SHAP
    PUBLISHED = "published"             # visible, billets en vente si configurés
    REJECTED = "rejected"               # refusé (motif fourni), modifiable puis re-soumis
    SUSPENDED = "suspended"             # suspendu par l'admin ou l'organisateur (ventes stoppées)
    CLOSED = "closed"                   # clôturé après l'événement
    CANCELLED = "cancelled"             # annulé (déclenchera les remboursements)


# ----------------------------------------------------------------------
# Billetterie
# ----------------------------------------------------------------------

class OrderStatus(str, enum.Enum):
    PENDING = "pending"         # places réservées, en attente de paiement (expire)
    PAID = "paid"               # payée, billets émis
    EXPIRED = "expired"         # délai de paiement dépassé, places libérées
    FAILED = "failed"           # paiement refusé, places libérées
    CANCELLED = "cancelled"     # annulée avant paiement par l'acheteur
    REFUNDED = "refunded"       # remboursée (billets annulés)


class TicketStatus(str, enum.Enum):
    """Statuts du cahier des charges §20."""
    VALID = "valid"             # Valide
    USED = "used"               # Utilisé (scanné à l'entrée)
    CANCELLED = "cancelled"     # Annulé
    REFUNDED = "refunded"       # Remboursé
    EXPIRED = "expired"         # Expiré (événement passé sans utilisation)


# ----------------------------------------------------------------------
# Paiements
# ----------------------------------------------------------------------

class PaymentStatus(str, enum.Enum):
    INITIATED = "initiated"     # créé chez le prestataire, l'acheteur n'a pas encore payé
    SUCCEEDED = "succeeded"     # confirmé par le prestataire (webhook)
    FAILED = "failed"           # refusé / abandonné
    REFUNDED = "refunded"       # remboursé

# ----------------------------------------------------------------------
# Contrôle des billets
# ----------------------------------------------------------------------

class ScanResult(str, enum.Enum):
    GRANTED = "granted"                     # accès autorisé
    ALREADY_USED = "already_used"           # billet déjà scanné
    INVALID = "invalid"                     # QR illisible ou falsifié, billet inconnu, QR obsolète
    WRONG_EVENT = "wrong_event"             # billet d'un autre événement
    CANCELLED = "cancelled"                 # billet annulé
    REFUNDED = "refunded"                   # billet remboursé
    EVENT_NOT_STARTED = "event_not_started" # contrôle pas encore ouvert
    EVENT_ENDED = "event_ended"             # événement terminé


# ----------------------------------------------------------------------
# Finance
# ----------------------------------------------------------------------

class LedgerEntryType(str, enum.Enum):
    """Montants signés du point de vue de l'organisateur."""
    SALE = "sale"                                   # + prix payé
    COMMISSION = "commission"                       # − commission PLAN SHAP
    PAYMENT_FEE = "payment_fee"                     # − frais du prestataire
    REFUND = "refund"                               # − prix remboursé à l'acheteur
    COMMISSION_REFUND = "commission_refund"         # + commission rendue (vente remboursée)
    WITHDRAWAL = "withdrawal"                       # − montant demandé (bloqué)
    WITHDRAWAL_REVERSAL = "withdrawal_reversal"     # + retrait échoué / annulé
    ADJUSTMENT = "adjustment"                       # ± correction admin (motif obligatoire)


class PayoutMethodType(str, enum.Enum):
    MOBILE_MONEY = "mobile_money"
    BANK_TRANSFER = "bank_transfer"


class PayoutMethodStatus(str, enum.Enum):
    PENDING_VERIFICATION = "pending_verification"
    VERIFIED = "verified"
    DISABLED = "disabled"


class WithdrawalStatus(str, enum.Enum):
    """Statuts du cahier des charges §26."""
    PENDING = "pending"           # En attente
    PROCESSING = "processing"     # En traitement
    COMPLETED = "completed"       # Effectué
    FAILED = "failed"             # Échoué
    CANCELLED = "cancelled"       # Annulé


# ----------------------------------------------------------------------
# Notifications
# ----------------------------------------------------------------------

class NotificationType(str, enum.Enum):
    # --- Découverte (réglables par l'utilisateur) ---
    NEW_EVENT = "new_event"                     # nouvel événement correspondant à mes intérêts
    NEARBY_EVENT = "nearby_event"               # événement à proximité
    EVENT_REMINDER = "event_reminder"           # rappel la veille d'un événement (billet ou favori)
    EVENT_UPDATED = "event_updated"             # modification d'un événement suivi
    PROMOTION = "promotion"                     # annonce / promotion d'un lieu suivi
    NEW_SPACE = "new_space"                     # nouveau lieu correspondant à mes intérêts

    # --- Transactionnelles (toujours envoyées) ---
    TICKET_PURCHASED = "ticket_purchased"       # billets émis (gratuit ou payé)
    PAYMENT_FAILED = "payment_failed"
    EVENT_CANCELLED = "event_cancelled"         # événement annulé (j'ai un billet)
    ORDER_REFUNDED = "order_refunded"

    # --- Professionnelles (toujours envoyées) ---
    SPACE_PUBLISHED = "space_published"
    SPACE_REJECTED = "space_rejected"
    EVENT_PUBLISHED = "event_published"
    EVENT_REJECTED = "event_rejected"
    ORGANIZER_VERIFIED = "organizer_verified"
    WITHDRAWAL_COMPLETED = "withdrawal_completed"
    WITHDRAWAL_FAILED = "withdrawal_failed"


class DevicePlatform(str, enum.Enum):
    ANDROID = "android"
    IOS = "ios"
    WEB = "web"