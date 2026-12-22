import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contact.dart';
import 'contacts_fictifs.dart';
import 'import/import_contacts.dart';

/// Accès aux contacts. La recherche et la pagination se font côté serveur :
/// l’application ne charge jamais toute la base.
abstract interface class ContactsRepository {
  static const parPage = 25;

  Future<PageContacts> chercher(FiltreContacts filtre);

  /// Null si le contact n’existe pas.
  Future<Contact?> trouver(String id);

  Future<ChoixFiltres> choixFiltres();

  /// Importe un fichier. Avec `simulation`, rend le rapport sans rien écrire.
  /// Un contact déjà présent n’est jamais modifié : son désabonnement reste.
  Future<RapportImport> importer(
    DemandeImport demande, {
    required bool simulation,
  });
}

/// PROVISOIRE : données fictives, à remplacer par l’API Django.
final contactsRepositoryProvider = Provider<ContactsRepository>(
  (ref) => ContactsFictifs(),
);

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

final contactsProvider = FutureProvider.autoDispose<PageContacts>(
  (ref) => ref
      .watch(contactsRepositoryProvider)
      .chercher(ref.watch(filtreContactsProvider)),
);

final choixFiltresProvider = FutureProvider.autoDispose<ChoixFiltres>(
  (ref) => ref.watch(contactsRepositoryProvider).choixFiltres(),
);

final contactProvider = FutureProvider.autoDispose.family<Contact?, String>(
  (ref, id) => ref.watch(contactsRepositoryProvider).trouver(id),
);
