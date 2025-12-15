import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesService {
  static final List<Map<String, dynamic>> _favorites = [];
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  static List<Map<String, dynamic>> get favorites => _favorites;

  /// Charger les favoris depuis Firestore
  static Future<void> loadFavorites() async {
    if (_userId == null) return;
    final snapshot = await _db
        .collection("users")
        .doc(_userId)
        .collection("favorites")
        .get();

    _favorites.clear();
    for (var doc in snapshot.docs) {
      _favorites.add(doc.data());
    }
  }

  /// Vérifier si un produit est favori (local)
  static bool isFavorite(String productId) {
    return _favorites.any((p) => p["id"] == productId);
  }

  /// Vérifier si un produit est favori (temps réel)
  static Stream<bool> isFavoriteStream(String productId) {
    if (_userId == null) return const Stream.empty();
    return _db
        .collection("users")
        .doc(_userId)
        .collection("favorites")
        .doc(productId)
        .snapshots()
        .map((doc) => doc.exists);
  }

  /// Ajouter / supprimer un produit
  static Future<void> toggleFavorite(Map<String, dynamic> product) async {
    if (_userId == null) return;

    final favRef = _db
        .collection("users")
        .doc(_userId)
        .collection("favorites")
        .doc(product["id"]);

    if (isFavorite(product["id"])) {
      _favorites.removeWhere((p) => p["id"] == product["id"]);
      await favRef.delete();
    } else {
      _favorites.add(product);
      await favRef.set(product);
    }
  }

  /// Supprimer directement depuis HomePage
  static Future<void> removeFavorite(String productId) async {
    if (_userId == null) return;

    _favorites.removeWhere((p) => p["id"] == productId);

    await _db
        .collection("users")
        .doc(_userId)
        .collection("favorites")
        .doc(productId)
        .delete();
  }
}
