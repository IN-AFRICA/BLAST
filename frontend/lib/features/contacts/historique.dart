import '../campagnes/campagne.dart';

enum TypeEvenement {
  envoye,
  ouvert,
  clique,
  consulte,
  rebond,
  plainte,
  desabonne,
}

typedef Evenement = ({
  TypeEvenement type,
  DateTime date,
  String campagneId,
  String campagne,

  /// Lien ouvert, document consulté ou raison du rebond.
  String detail,
});

typedef Historique = ({List<Evenement> evenements, int total, Bilan bilan});
