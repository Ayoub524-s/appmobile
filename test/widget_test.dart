import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:appmobile_new_v2/main.dart';
import 'package:appmobile_new_v2/login_page.dart';

void main() {
  testWidgets('LoginPage displays phone and password fields', (WidgetTester tester) async {
    // On lance l'app avec isDark false pour le test
    await tester.pumpWidget(const MyApp(isDark: false));

    // On attend le rendu complet
    await tester.pumpAndSettle();

    // Vérifie que le champ téléphone existe
    expect(find.byType(TextField), findsWidgets); // Tous les TextField
    expect(find.text('Numéro de téléphone'), findsOneWidget);

    // Vérifie que le champ mot de passe existe
    expect(find.text('Mot de passe'), findsOneWidget);

    // Vérifie que le bouton login existe
    expect(find.text('Se connecter'), findsOneWidget);

    // Simule la saisie d'un numéro et mot de passe
    await tester.enterText(find.byType(TextField).first, '+33612345678');
    await tester.enterText(find.byType(TextField).at(1), 'password123');

    // Simule le tap sur le bouton login
    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    // Comme on n'est pas connecté à Firebase, on peut juste vérifier
    // que l'app ne crash pas et que le bouton existe toujours
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
