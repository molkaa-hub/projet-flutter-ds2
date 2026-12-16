import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const categories = ['Mode', 'Électronique', 'Sport', 'Événements', 'Maison', 'Voyage'];
const icons = [Icons.checkroom, Icons.camera_alt, Icons.pedal_bike, Icons.celebration, Icons.kitchen, Icons.luggage];
const delivery = 10;

// Les données sont des Map pour être enregistrées directement en JSON.
typedef Json = Map<String, dynamic>;

Json product(int id, String name, int cat, num day, num week, num month, num deposit, String city) => {
      'id': id, 'name': name, 'cat': cat, 'day': day, 'week': week, 'month': month,
      'deposit': deposit, 'city': city, 'owner': 'vendeur@rentit.tn',
    };

class Store extends ChangeNotifier {
  late SharedPreferences prefs;
  String? user;
  Json users = {'vendeur@rentit.tn': '1234'};
  Json roles = {'vendeur@rentit.tn': 'Vendeur'};
  Json sizes = {};
  Map<String, List<int>> favoritesByUser = {};
  bool get isSeller => roles[user] == 'Vendeur';
  List<int> get favorites => user == null ? <int>[] : (favoritesByUser[user!] ??= <int>[]);
  List<Json> products = [
    product(1, 'Appareil photo professionnel', 1, 20, 120, 400, 50, 'Tunis'),
    product(2, 'Robe de soirée', 0, 15, 80, 250, 40, 'Ben Arous'),
    product(3, 'VTT', 2, 8, 45, 150, 60, 'Ariana'),
    product(4, 'Vidéoprojecteur', 3, 12, 70, 220, 80, 'Tunis'),
    product(5, 'Aspirateur nettoyeur', 4, 7, 40, 130, 30, 'Sousse'),
    product(6, 'Grande valise', 5, 5, 25, 80, 20, 'Nabeul'),
    product(7, 'Costume homme', 0, 25, 140, 420, 80, 'Tunis'),
    product(8, 'Chemise à carreaux homme', 0, 10, 55, 170, 30, 'Sfax'),
    product(9, 'MacBook Pro 14 pouces', 1, 35, 200, 650, 300, 'Tunis'),
    product(10, 'Dell XPS 13', 1, 25, 140, 450, 200, 'Sousse'),
    product(11, 'Escarpins Calvin Klein', 0, 9, 50, 160, 40, 'Ben Arous'),
    product(12, 'Ensemble corset et jupe', 0, 18, 100, 300, 50, 'Ariana'),
  ];
  List<Json> bookings = [];

  Future<void> load() async {
    prefs = await SharedPreferences.getInstance();
    // Notes, remises (%) et tailles d'exemple.
    const demo = [(1, 4.9, 15, null, null), (2, 4.8, 20, 'M', 'Femme'), (3, 4.5, 0, null, null),
      (4, 4.2, 10, null, null), (5, 4.0, 0, null, null), (6, 4.6, 25, null, null),
      (7, 4.7, 10, 'L', 'Homme'), (8, 4.3, 0, 'S', 'Homme')];
    for (final d in demo) {
      byId(d.$1).addAll({'rating': d.$2, 'discount': d.$3, 'size': d.$4, if (d.$5 != null) 'gender': d.$5});
    }
    // Photos de démonstration du service DummyJSON (connexion Internet requise).
    const shots = {
      2: "womens-dresses/black-women's-gown", 8: 'mens-shirts/man-plaid-shirt',
      9: 'laptops/apple-macbook-pro-14-inch-space-grey', 10: 'laptops/new-dell-xps-13-9300-laptop',
      11: 'womens-shoes/calvin-klein-heel-shoes', 12: 'womens-dresses/corset-leather-with-skirt',
    };
    for (final e in shots.entries) {
      byId(e.key)['img'] = 'https://cdn.dummyjson.com/product-images/${e.value}/thumbnail.webp';
    }
    byId(12).addAll({'size': 'S', 'gender': 'Femme'});
    final raw = prefs.getString('data_v3');
    if (raw == null) return;
    final d = jsonDecode(raw) as Json;
    user = d['user'];
    roles = Json.from(d['roles'] ?? roles);
    sizes = Json.from(d['sizes'] ?? {});
    users = Json.from(d['users'] ?? users);
    products = List<Json>.from(d['products'] ?? products);
    const defaultGenders = {2: 'Femme', 7: 'Homme', 8: 'Homme', 12: 'Femme'};
    for (final e in defaultGenders.entries) {
      final p = tryById(e.key);
      if (p != null && p['gender'] == null) p['gender'] = e.value;
    }
    bookings = List<Json>.from(d['bookings'] ?? []);
    if (d['favoritesByUser'] is Map) {
      favoritesByUser = {
        for (final e in (d['favoritesByUser'] as Map).entries)
          e.key.toString(): List<int>.from(e.value as List),
      };
    } else if (d['favorites'] is List && user != null) {
      favoritesByUser[user!] = List<int>.from(d['favorites']);
    }
  }

  void save() {
    prefs.setString('data_v3', jsonEncode({
      'roles': roles, 'sizes': sizes, 'user': user, 'users': users,
      'products': products, 'bookings': bookings, 'favoritesByUser': favoritesByUser,
    }));
    notifyListeners();
  }

  // Authentification locale de démonstration (mots de passe non chiffrés).
  String? auth(String email, String password, bool register, [String role = 'Acheteur']) {
    if (!email.contains('@') || password.length < 4) return 'E-mail invalide ou mot de passe trop court';
    if (register) {
      if (users.containsKey(email)) return 'Ce compte existe déjà';
      users[email] = password;
      roles[email] = role;
    } else if (users[email] != password) {
      return 'E-mail ou mot de passe incorrect';
    }
    user = email;
    save();
    return null;
  }

  Json? tryById(int id) {
    for (final p in products) {
      if (p['id'] == id) return p;
    }
    return null;
  }

  Json byId(int id) => tryById(id) ?? product(id, 'Produit supprimé', 0, 0, 0, 0, 0, '');

  bool hasActiveBookings(int id) => bookings.any((b) =>
      b['product'] == id &&
      ['En attente', 'Confirmée', 'En cours'].contains(b['status']));

  bool removeProduct(int id) {
    if (hasActiveBookings(id)) return false;
    products.removeWhere((p) => p['id'] == id);
    for (final list in favoritesByUser.values) {
      list.remove(id);
    }
    save();
    return true;
  }

  bool isFree(int id, DateTimeRange r) => !bookings.any((b) =>
      b['product'] == id &&
      ['En attente', 'Confirmée', 'En cours'].contains(b['status']) &&
      r.start.isBefore(DateTime.parse(b['end'])) &&
      DateTime.parse(b['start']).isBefore(r.end));
}

final store = Store();

int daysOf(DateTimeRange r) =>
    DateTime.utc(r.end.year, r.end.month, r.end.day)
        .difference(DateTime.utc(r.start.year, r.start.month, r.start.day))
        .inDays;

// Tarif : mois (30 j), puis semaines, puis jours restants.
num rentalCost(Json p, int days) {
  final rest = days % 30;
  final full = (days ~/ 30) * p['month'] + (rest ~/ 7) * p['week'] + (rest % 7) * p['day'];
  return (full * (100 - (p['discount'] ?? 0)) / 100).round();
}

String date(String iso) {
  final d = DateTime.parse(iso);
  return '${d.day}/${d.month}/${d.year}';
}
