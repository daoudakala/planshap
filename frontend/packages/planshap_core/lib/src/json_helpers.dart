/// Outils de lecture JSON internes à planshap_core (non exportés).
library;

/// Une fiche « …DetailOut » hérite de son « …CardOut » côté Pydantic : tous les
/// champs du résumé sont au même niveau que ceux de la fiche. Ce `readValue`
/// renvoie l'objet JSON entier, pour que le champ `summary` d'un modèle
/// « Detail » soit lu avec le `fromJson` du modèle « Summary ».
Object? readSelf(Map<dynamic, dynamic> json, String _) => json;
