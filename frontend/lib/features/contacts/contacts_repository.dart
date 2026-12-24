import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api.dart';
import 'contact.dart';
import 'contacts_api.dart';
import 'historique.dart';
import 'import/import_contacts.dart';

/// Accès aux contacts. La recherche et la pagination se font côté serveur :
/// l’application ne charge jamais toute la base.
abstract interface class ContactsRepository {
  static const parPage = 25;

  Future<PageContacts> chercher(FiltreContacts filtre);

  /// Null si le contact n’existe pas.
  Future<Contact?> trouver(String id);

  Future<ChoixFiltres> choixFiltres();

  /// Ajoute le contact si son id est vide, le modifie sinon, et rend la version
  /// enregistrée. Le statut reste décidé par le serveur : une adresse de la
  /// liste de suppression reste bloquée même ajoutée de nouveau.
  ///
  /// Lève [AdresseDejaUtilisee] si un autre contact a cette adresse.
  Future<Contact> enregistrer(Contact contact);

  /// Supprime la fiche. Une adresse bloquée reste dans la liste de suppression.
  Future<void> supprimer(String id);

  /// Ce que ce contact a reçu et ce qu’il en a fait, le plus récent en tête.
  Future<Historique> historique(String id, int page);

  /// Enregistre une demande reçue par téléphone ou par courrier. Définitif.
  Future<void> desabonner(String id);

  /// Renvoie l’e-mail qui demande de confirmer l’inscription.
  Future<void> demanderConfirmation(String id);

  /// Rend joignable un contact qui n’a pas confirmé, sur la seule preuve de son
  /// consentement.
  Future<void> dispenserDeConfirmation(String id);

  Future<({List<AdresseBloquee> adresses, int total})> adressesBloquees(
    int page,
  );

  /// Ajoute une adresse à la liste de suppression, avec ou sans fiche.
  Future<void> bloquer(String email);

  /// Fichier CSV des contacts trouvés par ce filtre, toutes pages comprises.
  Future<Uint8List> exporter(FiltreContacts filtre);

  /// Importe un fichier. Avec `simulation`, rend le rapport sans rien écrire.
  /// Un contact déjà présent n’est jamais modifié : son désabonnement reste.
  Future<RapportImport> importer(
    DemandeImport demande, {
    required bool simulation,
  });
}

final contactsRepositoryProvider = Provider<ContactsRepository>(
  (ref) => ContactsApi(ref.watch(apiProvider)),
);

/// Augmente à chaque ajout, modification ou suppression de contacts. Tout ce
/// qui en dépend, listes et audiences, l’observe pour se recharger.
final revisionContactsProvider = NotifierProvider<RevisionContacts, int>(
  RevisionContacts.new,
);

class RevisionContacts extends Notifier<int> {
  @override
  int build() => 0;

  void augmenter() => state++;
}

// autoDispose : rien ne reste en mémoire après la déconnexion.

final filtreContactsProvider =
    NotifierProvider.autoDispose<FiltreController, FiltreContacts>(
      FiltreController.new,
    );

class FiltreController extends Notifier<FiltreContacts> {
  @override
  FiltreContacts build() => const FiltreContacts();

  void appliquer(FiltreContacts filtre) => state = filtre;
}

final contactsProvider = FutureProvider.autoDispose<PageContacts>((ref) {
  ref.watch(revisionContactsProvider);
  return ref
      .watch(contactsRepositoryProvider)
      .chercher(ref.watch(filtreContactsProvider));
});

final choixFiltresProvider = FutureProvider.autoDispose<ChoixFiltres>((ref) {
  ref.watch(revisionContactsProvider);
  return ref.watch(contactsRepositoryProvider).choixFiltres();
});

final contactProvider = FutureProvider.autoDispose.family<Contact?, String>(
  (ref, id) => ref.watch(contactsRepositoryProvider).trouver(id),
);

final historiqueProvider = FutureProvider.autoDispose
    .family<Historique, ({String id, int page})>((ref, demande) {
      ref.watch(revisionContactsProvider);
      return ref
          .watch(contactsRepositoryProvider)
          .historique(demande.id, demande.page);
    });

final adressesBloqueesProvider = FutureProvider.autoDispose
    .family<({List<AdresseBloquee> adresses, int total}), int>((ref, page) {
      ref.watch(revisionContactsProvider);
      return ref.watch(contactsRepositoryProvider).adressesBloquees(page);
    });
