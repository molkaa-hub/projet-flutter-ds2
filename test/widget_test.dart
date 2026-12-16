import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rentit/extras.dart';
import 'package:rentit/main.dart';
import 'package:rentit/store.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store.user = null;
    store.users = {'vendeur@rentit.tn': '1234'};
    store.roles = {'vendeur@rentit.tn': 'Vendeur'};
    store.sizes = {};
    store.favoritesByUser = {};
    store.bookings = [];
    store.products = [
      product(1, 'Appareil photo professionnel', 1, 20, 120, 400, 50, 'Tunis'),
      product(2, 'Robe de soirée', 0, 15, 80, 250, 40, 'Ben Arous'),
      product(7, 'Costume homme', 0, 25, 140, 420, 80, 'Tunis'),
    ];
    await store.load();
  });

  test('rentalCost calculates month, week, day and discount accurately', () {
    final p = product(99, 'Test', 1, 10, 60, 200, 50, 'Tunis');
    expect(rentalCost(p, 3), 30);
    expect(rentalCost(p, 7), 60);
    expect(rentalCost(p, 38), 200 + 60 + 10);

    p['discount'] = 20;
    expect(rentalCost(p, 10), ((60 + 30) * 0.8).round());
  });

  test('isFree detects overlapping active bookings and ignores cancelled ones', () {
    final r1 = DateTimeRange(start: DateTime(2026, 5, 10), end: DateTime(2026, 5, 15));
    final rOverlap = DateTimeRange(start: DateTime(2026, 5, 14), end: DateTime(2026, 5, 18));
    final rAfter = DateTimeRange(start: DateTime(2026, 5, 15), end: DateTime(2026, 5, 18));

    store.bookings.add({
      'product': 1,
      'client': 'a@b.tn',
      'status': 'Confirmée',
      'start': r1.start.toIso8601String(),
      'end': r1.end.toIso8601String(),
    });

    expect(store.isFree(1, rOverlap), isFalse);
    expect(store.isFree(1, rAfter), isTrue);

    store.bookings.first['status'] = 'Annulée';
    expect(store.isFree(1, rOverlap), isTrue);
  });

  test('auth, per-user favorites, and removeProduct work properly', () {
    expect(store.auth('invalid', '1234', false), isNotNull);
    expect(store.auth('client@rentit.tn', '1234', true, 'Acheteur'), isNull);
    expect(store.isSeller, isFalse);

    store.favorites.add(1);
    expect(store.favorites, [1]);

    // Switching user isolates favorites
    expect(store.auth('vendeur@rentit.tn', '1234', false), isNull);
    expect(store.isSeller, isTrue);
    expect(store.favorites, isEmpty);

    // Removing product with no active bookings succeeds
    expect(store.removeProduct(1), isTrue);
    expect(store.tryById(1), isNull);
  });

  test('sizeFor and fitText estimate clothing sizes', () {
    expect(sizeFor(165, 52, true), 'S');
    expect(sizeFor(180, 70, false), 'M');
    expect(fitText('M', 'M'), 'Devrait bien vous aller');
    expect(fitText('S', 'M'), 'Risque d’être serré pour vous');
    expect(fitText('L', 'M'), 'Risque d’être large pour vous');
  });

  testWidgets('Seller login, dashboard/management navigation, and logout', (tester) async {
    await tester.pumpWidget(const RentItApp());
    await tester.pumpAndSettle();

    expect(find.text('RentIt'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'vendeur@rentit.tn');
    await tester.enterText(find.byType(TextField).at(1), '1234');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Tableau de bord'), findsOneWidget);
    expect(find.text('Chiffre d’affaires'), findsOneWidget);

    await tester.tap(find.text('Gestion'));
    await tester.pumpAndSettle();
    expect(find.text('Ajouter un produit'), findsOneWidget);

    await tester.tap(find.byTooltip('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('Buyer registration, search, favorites, assistant, and booking cancel flow', (tester) async {
    await tester.pumpWidget(const RentItApp());
    await tester.pumpAndSettle();

    // Switch to register as Acheteur
    await tester.tap(find.text('Créer un compte'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'acheteur@rentit.tn');
    await tester.enterText(find.byType(TextField).at(1), '1234');
    await tester.tap(find.text("S'inscrire"));
    await tester.pumpAndSettle();

    // Buyer home tab
    expect(find.text('Catégories'), findsOneWidget);
    expect(find.text('Appareil photo professionnel'), findsNWidgets(3));

    // Search filters the main product grid and hides highlight strips
    await tester.enterText(find.byType(TextField).first, 'Robe');
    await tester.pumpAndSettle();
    expect(find.text('Robe de soirée'), findsOneWidget);
    expect(find.text('Appareil photo professionnel'), findsNothing);

    // Favorite the product
    final favBtn = find.byTooltip('Favori').first;
    await tester.ensureVisible(favBtn);
    await tester.pumpAndSettle();
    await tester.tap(favBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Robe de soirée'), findsOneWidget);

    // Assistant tab calculates and persists size
    await tester.tap(find.text('Assistant'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '168');
    await tester.enterText(find.byType(TextField).at(1), '60');
    final proposeBtn = find.text('Proposer une tenue');
    await tester.ensureVisible(proposeBtn);
    await tester.pumpAndSettle();
    await tester.tap(proposeBtn);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Taille estimée : M'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Robe de soirée'), findsOneWidget);
    expect(find.text('Costume homme'), findsNothing);

    // Add a booking and cancel it from Locations tab
    store.bookings.add({
      'product': 1,
      'client': 'acheteur@rentit.tn',
      'total': 70,
      'rent': 20,
      'status': 'En attente',
      'deposit': 'en attente',
      'start': DateTime(2026, 12, 20).toIso8601String(),
      'end': DateTime(2026, 12, 21).toIso8601String(),
    });
    store.save();

    await tester.tap(find.text('Locations'));
    await tester.pumpAndSettle();
    expect(find.text('Appareil photo professionnel'), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Annulée'), findsOneWidget);
    expect(store.bookings.first['status'], 'Annulée');
    expect(store.bookings.first['deposit'], 'remboursée');

    // Verify immediate refresh on SellerTab when accepting a pending request
    store.bookings.add({
      'product': 2,
      'client': 'acheteur@rentit.tn',
      'total': 40,
      'rent': 24,
      'status': 'En attente',
      'deposit': 'en attente',
      'start': DateTime(2026, 12, 22).toIso8601String(),
      'end': DateTime(2026, 12, 24).toIso8601String(),
    });
    await tester.tap(find.byTooltip('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'vendeur@rentit.tn');
    await tester.enterText(find.byType(TextField).at(1), '1234');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gestion'));
    await tester.pumpAndSettle();

    expect(find.text('Accepter'), findsOneWidget);
    await tester.tap(find.text('Accepter'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmée'), findsOneWidget);
    expect(find.text('Démarrer'), findsOneWidget);
  });
}
