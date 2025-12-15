import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/foundation.dart';


class FirebaseTest {
  static Future<void> testFirebaseConnection() async {
    try {
      debugPrint('Test de connexion Firebase...');

      // Vérifier si Firebase est initialisé
      if (Firebase.apps.isEmpty) {
        debugPrint('Firebase non initialisé, initialisation...');
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }

      debugPrint('Firebase initialisé avec succès');

      // Vérifier l'état de l'authentification
      final auth = FirebaseAuth.instance;
      debugPrint('Instance Firebase Auth créée');

      // Vérifier si l'authentification par email/mot de passe est disponible
      debugPrint('Vérification des méthodes d\'authentification...');

      // Test simple de création d'utilisateur (sera annulé immédiatement)
      try {
        debugPrint('Test de création d\'utilisateur...');
        final userCredential = await auth.createUserWithEmailAndPassword(
          email: 'test@test.com',
          password: 'test123456',
        );

        // Supprimer immédiatement l'utilisateur de test
        await userCredential.user?.delete();
        debugPrint(
          'Test de création d\'utilisateur réussi - authentification par email/mot de passe activée',
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          debugPrint(
            'Email de test déjà utilisé, mais l\'authentification fonctionne',
          );
        } else if (e.code == 'operation-not-allowed') {
          debugPrint(
            'ERREUR: L\'authentification par email/mot de passe n\'est pas activée dans Firebase Console',
          );
          debugPrint(
            'Allez dans Firebase Console > Authentication > Sign-in method > Email/Password > Enable',
          );
        } else {
          debugPrint('Erreur Firebase Auth: ${e.code} - ${e.message}');
        }
      }
    } catch (e) {
      debugPrint('Erreur lors du test Firebase: $e');
    }
  }
}
