import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'store.dart';
import 'extras.dart';

const navy = Color(0xFF1B2D45), sky = Color(0xFF4A90E2), orange = Color(0xFFF4A261);
const tints = [Color(0xFFFCE8F0), Color(0xFFE4F1FE), Color(0xFFE7F6EC),
  Color(0xFFFFF3E0), Color(0xFFEEE8FB), Color(0xFFE0F7FA)];
const gradient = BoxDecoration(
    gradient: LinearGradient(
      colors: [Color(0xFF182940), Color(0xFF284B70), Color(0xFF4A90E2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)));
const bold = TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: navy);

String dt(num v) => '$v DT';

Widget title(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
      child: Row(children: [
        Container(width: 4, height: 18, decoration: BoxDecoration(color: orange, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 8),
        Expanded(child: Text(t, style: bold)),
      ]),
    );

Widget panel(Widget child, {Color color = Colors.white, EdgeInsets? padding}) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: padding ?? const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0x101B2D45)),
      boxShadow: const [BoxShadow(color: Color(0x101B2D45), blurRadius: 16, offset: Offset(0, 6))],
    ),
    child: child);

Widget empty(IconData icon, String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: sky.withValues(alpha: 0.12), shape: BoxShape.circle),
          child: Icon(icon, size: 54, color: sky),
        ),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Colors.black54)),
      ]),
    ));

Widget info(IconData icon, String t, String sub, {Color? tint}) => panel(Row(children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: tint ?? tints[1], borderRadius: BorderRadius.circular(14)),
        child: Icon(icon, color: navy, size: 22),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t, style: const TextStyle(fontWeight: FontWeight.w700, color: navy)),
        const SizedBox(height: 2),
        Text(sub, style: const TextStyle(color: Colors.black54, fontSize: 13)),
      ])),
    ]));

void toast(BuildContext c, String text) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

Widget field(TextEditingController c, String label,
        {bool hidden = false, bool number = false, void Function(String)? onSubmitted}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        obscureText: hidden,
        keyboardType: number ? TextInputType.number : null,
        textInputAction: onSubmitted != null ? TextInputAction.done : TextInputAction.next,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool register = false;
  String role = 'Acheteur';

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    final error = store.auth(email.text.trim().toLowerCase(), password.text, register, role);
    if (error != null) toast(context, error);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              decoration: gradient.copyWith(borderRadius: BorderRadius.circular(24)),
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.autorenew, size: 32, color: orange),
                ),
                const SizedBox(height: 8),
                const Text('RentIt', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                const Text('Louez plus. Possédez moins.', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: orange.withValues(alpha: 0.45)),
                  ),
                  child: const Text('Location circulaire • Tunisie',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            panel(
              padding: const EdgeInsets.all(16),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(register ? 'Nouveau compte' : 'Connexion', style: bold.copyWith(fontSize: 19)),
                const SizedBox(height: 2),
                Text(
                  register ? 'Choisissez votre profil pour commencer.' : 'Accédez à vos locations et annonces.',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 12),
                field(email, 'E-mail'),
                field(password, 'Mot de passe', hidden: true, onSubmitted: (_) => submit()),
                if (register)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'Acheteur', icon: Icon(Icons.shopping_bag_outlined), label: Text('Acheteur')),
                        ButtonSegment(value: 'Vendeur', icon: Icon(Icons.storefront_outlined), label: Text('Vendeur')),
                      ],
                      selected: {role},
                      onSelectionChanged: (v) => setState(() => role = v.first),
                    ),
                  ),
                FilledButton(
                  onPressed: submit,
                  child: Text(register ? "S'inscrire" : 'Se connecter'),
                ),
                TextButton(
                  onPressed: () => setState(() => register = !register),
                  child: Text(register ? "J'ai déjà un compte" : 'Créer un compte'),
                ),
              ]),
            ),
            if (!register)
              Center(
                child: ActionChip(
                  avatar: const Icon(Icons.bolt, size: 16, color: navy),
                  label: const Text('Démo vendeur : vendeur@rentit.tn', style: TextStyle(fontSize: 12)),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0x1F1B2D45)),
                  onPressed: () {
                    email.text = 'vendeur@rentit.tn';
                    password.text = '1234';
                  },
                ),
              ),
          ]),
        ),
      );
}

// Photo réduite, enregistrée en texte (base64) avec le produit.
Future<String?> pickPhoto() async {
  final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 600, maxHeight: 600, imageQuality: 70);
  return file == null ? null : base64Encode(await file.readAsBytes());
}

// Photo en ligne, sinon assets/images/<id>.jpg, sinon l'icône de la catégorie.
Widget photo(Json p, double iconSize) {
  Widget icon(BuildContext c, Object e, StackTrace? t) =>
      Center(child: Icon(icons[p['cat']], size: iconSize, color: navy));
  return ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: p['data'] != null
        ? Image.memory(base64Decode(p['data']), fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: icon)
        : p['img'] != null
        ? Image.network(p['img'], fit: BoxFit.contain, width: double.infinity, height: double.infinity, errorBuilder: icon)
        : Image.asset('assets/images/${p['id']}.jpg',
            fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: icon),
  );
}

Widget productTile(BuildContext context, Json p) {
  final fav = store.favorites.contains(p['id']);
  final disc = (p['discount'] ?? 0) as num;
  return GestureDetector(
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(p))),
    child: panel(
      padding: const EdgeInsets.all(10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(color: tints[p['cat']], borderRadius: BorderRadius.circular(14)),
            child: Stack(children: [
              Positioned.fill(child: photo(p, 52)),
              if (disc > 0)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.deepOrange, borderRadius: BorderRadius.circular(20)),
                    child: Text('-$disc%',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ),
              if (!store.isSeller)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.88),
                    shape: const CircleBorder(),
                    child: IconButton(
                      constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      tooltip: 'Favori',
                      icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.red : navy),
                      onPressed: () {
                        fav ? store.favorites.remove(p['id']) : store.favorites.add(p['id']);
                        store.save();
                      },
                    ),
                  ),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Text(p['name'], maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, color: navy, fontSize: 14)),
        const SizedBox(height: 2),
        Row(children: [
          const Icon(Icons.location_on_outlined, size: 13, color: Colors.black45),
          const SizedBox(width: 2),
          Expanded(
            child: Text('${p['city']}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ),
          const SizedBox(width: 4),
          Icon(Icons.star_rounded, size: 14, color: p['rating'] != null ? Colors.amber[700] : sky),
          const SizedBox(width: 2),
          Text('${p['rating'] ?? 'New'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87)),
        ]),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: dt(p['day']), style: bold.copyWith(fontSize: 15)),
            const TextSpan(text: ' / jour', style: TextStyle(color: Colors.black54, fontSize: 12)),
          ]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ]),
    ),
  );
}

Widget grid(BuildContext context, Iterable<Json> list) => GridView.count(
    crossAxisCount: 2, childAspectRatio: .66, crossAxisSpacing: 10,
    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
    children: [for (final p in list) productTile(context, p)]);

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeState();
}

class _HomeState extends State<HomeTab> {
  String query = '';
  int? cat;
  bool cheapFirst = true;

  @override
  Widget build(BuildContext context) {
    final list = store.products
        .where((p) => (cat == null || p['cat'] == cat) &&
            '${p['name']} ${p['city']}'.toLowerCase().contains(query.toLowerCase()))
        .toList()
      ..sort((a, b) => (cheapFirst ? 1 : -1) * (a['day'] as num).compareTo(b['day']));
    final discounted = store.products.where((p) => (p['discount'] ?? 0) > 0).toList()
      ..sort((a, b) => (b['discount'] as num).compareTo(a['discount']));
    final topRated = (store.products.where((p) => p['rating'] != null).toList()
      ..sort((a, b) => (b['rating'] as num).compareTo(a['rating']))).take(4).toList();
    return ListView(children: [
      Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
        decoration: gradient,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Particuliers & Pros • Tunisie',
                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 10),
          const Text('Louez plus.\nPossédez moins.',
              style: TextStyle(color: Colors.white, fontSize: 30, height: 1.12, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('Équipez-vous sans acheter, près de chez vous.',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: navy),
              hintText: 'Produit ou ville',
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => query = ''),
                    ),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Catégories', style: bold),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (var i = 0; i < categories.length; i++)
                GestureDetector(
                  onTap: () => setState(() => cat = cat == i ? null : i),
                  child: SizedBox(width: 74, child: Column(children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: cat == i ? navy : Colors.transparent, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 25,
                        backgroundColor: cat == i ? orange : tints[i],
                        child: Icon(icons[i], color: navy),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(categories[i], maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, fontWeight: cat == i ? FontWeight.bold : FontWeight.w500)),
                  ])),
                ),
            ]),
          ),
          if (cat == null && query.isEmpty) ...[
            panel(
              color: const Color(0xFFFFEDE0),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: orange.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.savings_outlined, color: navy),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Plus vous louez longtemps, moins vous payez : tarifs semaine et mois.',
                      style: bold.copyWith(fontSize: 14)),
                ),
              ]),
            ),
            if (discounted.isNotEmpty) ...[
              title('Remises du moment'),
              strip(context, discounted),
            ],
            if (topRated.isNotEmpty) ...[
              title('Les mieux notés'),
              strip(context, topRated),
            ],
          ],
          Row(children: [
            Expanded(child: Text(cat == null ? 'Produits à louer' : '${categories[cat!]} (${list.length})', style: bold)),
            if (cat != null)
              TextButton(onPressed: () => setState(() => cat = null), child: const Text('Tout')),
            TextButton.icon(
              icon: const Icon(Icons.swap_vert),
              label: Text(cheapFirst ? 'Prix ↑' : 'Prix ↓'),
              onPressed: () => setState(() => cheapFirst = !cheapFirst),
            ),
          ]),
          if (list.isEmpty) const Text('Aucun produit. Essayez une autre recherche.'),
          grid(context, list),
          title('Comment fonctionne RentIt ?'),
          info(Icons.search, '1. Choisissez', 'Trouvez le produit près de chez vous.', tint: tints[1]),
          info(Icons.calendar_month, '2. Réservez', 'Sélectionnez vos dates et payez (simulation).', tint: tints[3]),
          info(Icons.assignment_return, '3. Rendez', 'Retournez le produit et récupérez la caution.', tint: tints[2]),
        ]),
      ),
    ]);
  }
}

class DetailScreen extends StatefulWidget {
  const DetailScreen(this.p, {super.key});
  final Json p;
  @override
  State<DetailScreen> createState() => _DetailState();
}

class _DetailState extends State<DetailScreen> {
  DateTimeRange? range;
  bool deliver = true;

  Future<void> pick() async {
    final r = await showDateRangePicker(
        context: context,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        helpText: 'Choisir les dates',
        cancelText: 'Annuler',
        confirmText: 'Valider',
        saveText: 'Valider');
    if (r == null || !mounted) return;
    if (daysOf(r) < 1) {
      toast(context, 'Choisissez au moins une journée');
    } else if (!store.isFree(widget.p['id'], r)) {
      toast(context, 'Ces dates sont déjà réservées');
    } else {
      setState(() => range = r);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final days = range == null ? 0 : daysOf(range!);
    final cost = rentalCost(p, days);
    final total = cost + p['deposit'] + (deliver ? delivery : 0);
    final booked = store.bookings.where((b) =>
        b['product'] == p['id'] && ['En attente', 'Confirmée', 'En cours'].contains(b['status']));
    final isOwner = p['owner'] == store.user;
    final fav = store.favorites.contains(p['id']);
    return Scaffold(
      appBar: AppBar(
        title: Text(p['name']),
        actions: [
          if (!store.isSeller)
            IconButton(
              tooltip: 'Favori',
              icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.redAccent : Colors.white),
              onPressed: () {
                fav ? store.favorites.remove(p['id']) : store.favorites.add(p['id']);
                store.save();
                setState(() {});
              },
            ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: tints[p['cat']],
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x101B2D45)),
          ),
          child: Stack(children: [
            Positioned.fill(child: photo(p, 110)),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(20)),
                child: Text(categories[p['cat']],
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: navy)),
              ),
            ),
            if ((p['discount'] ?? 0) > 0)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.deepOrange, borderRadius: BorderRadius.circular(20)),
                  child: Text('-${p['discount']}%',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        if (isOwner) ...[
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Photo'),
                onPressed: () async {
                  final data = await pickPhoto();
                  if (data == null || !mounted) return;
                  p['data'] = data;
                  store.save();
                  setState(() {});
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                onPressed: () {
                  if (!store.removeProduct(p['id'])) {
                    toast(context, 'Impossible : des locations sont actives sur ce produit');
                    return;
                  }
                  toast(context, 'Produit supprimé');
                  Navigator.pop(context);
                },
              ),
            ),
          ]),
          const SizedBox(height: 10),
        ],
        if ((p['discount'] ?? 0) > 0)
          info(Icons.local_offer, 'Remise -${p['discount']} %',
              'Réduction appliquée automatiquement sur le tarif de location.'),
        if (p['size'] != null) fitCard(p),
        title('Tarifs'),
        Row(children: [
          for (final t in [('Jour', p['day'], false), ('Semaine', p['week'], true), ('Mois', p['month'], true)])
            Expanded(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: panel(
                color: t.$3 ? const Color(0xFFFFF8F2) : Colors.white,
                Column(children: [
                  Text(t.$1, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(dt(t.$2), style: bold.copyWith(fontSize: 16)),
                ]),
              ),
            )),
        ]),
        info(Icons.location_on, p['city'], 'Propriétaire : ${p['owner']}'),
        info(Icons.shield, 'Caution : ${dt(p['deposit'])}', 'Remboursée au retour du produit.'),
        for (final b in booked)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('Déjà réservé du ${date(b['start'])} au ${date(b['end'])}',
                style: const TextStyle(color: Colors.black54)),
          ),
        const SizedBox(height: 12),
        if (isOwner)
          info(Icons.storefront, 'Votre produit', 'Vous ne pouvez pas louer votre propre article.')
        else ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month),
            label: Text(range == null
                ? 'Choisir les dates'
                : 'Du ${date(range!.start.toIso8601String())} au ${date(range!.end.toIso8601String())}'),
            onPressed: pick,
          ),
          SwitchListTile(
            title: Text('Livraison (${dt(delivery)})'),
            subtitle: Text(deliver ? 'Livraison à domicile incluse' : 'Retrait sur place gratuit'),
            value: deliver,
            onChanged: (v) => setState(() => deliver = v),
          ),
          if (range != null) ...[
            panel(Column(children: [
              for (final line in [
                ('Durée', '$days ${days > 1 ? 'jours' : 'jour'}'), ('Location', dt(cost)), ('Caution', dt(p['deposit'])),
                ('Livraison', dt(deliver ? delivery : 0)),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(line.$1, style: const TextStyle(color: Colors.black54)),
                    Text(line.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                ),
              const Divider(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Total', style: bold.copyWith(fontSize: 17)),
                Text(dt(total), style: bold.copyWith(fontSize: 18)),
              ]),
            ])),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                if (!store.isFree(p['id'], range!)) {
                  toast(context, 'Ces dates ne sont plus disponibles');
                  return;
                }
                store.bookings.add({
                  'product': p['id'], 'client': store.user, 'total': total, 'status': 'En attente',
                  'deposit': 'en attente', 'rent': cost,
                  'start': range!.start.toIso8601String(), 'end': range!.end.toIso8601String(),
                });
                store.save();
                toast(context, 'Paiement simulé, demande envoyée');
                Navigator.pop(context);
              },
              child: const Text('Payer (simulation) et réserver'),
            ),
          ],
        ],
      ]),
    );
  }
}

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});
  @override
  Widget build(BuildContext context) {
    final items = store.favorites.map(store.tryById).whereType<Json>().toList();
    return items.isEmpty
        ? empty(Icons.favorite_border, 'Touchez le cœur d’un produit pour l’ajouter ici.')
        : ListView(padding: const EdgeInsets.all(16), children: [grid(context, items)]);
  }
}

Color _statusColor(String status) => switch (status) {
      'Confirmée' => sky,
      'En cours' => navy,
      'Terminée' => Colors.green,
      'Annulée' || 'Refusée' => Colors.red,
      _ => Colors.deepOrange,
    };

Widget bookingCard(Json b, Map<String, String> actions, {bool showClient = false}) {
  final status = b['status'] as String;
  final color = _statusColor(status);
  return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Expanded(child: Text(store.byId(b['product'])['name'], style: const TextStyle(fontWeight: FontWeight.bold))),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
        child: Text(status, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    ]),
    const SizedBox(height: 6),
    Text('${date(b['start'])} au ${date(b['end'])} • ${dt(b['total'])}\n'
        '${showClient ? 'Client : ${b['client']} • ' : ''}Caution : ${b['deposit']}',
        style: const TextStyle(color: Colors.black87)),
    if (actions.isNotEmpty) ...[
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 6, children: [
        for (final a in actions.entries)
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: navy,
              side: BorderSide(color: color.withValues(alpha: 0.45)),
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(a.key),
            onPressed: () {
              b['status'] = a.value;
              if (a.value == 'Confirmée') b['deposit'] = 'retenue';
              if (['Terminée', 'Annulée', 'Refusée'].contains(a.value)) b['deposit'] = 'remboursée';
              store.save();
            },
          ),
      ]),
    ],
  ]));
}

class BookingsTab extends StatelessWidget {
  const BookingsTab({super.key});
  @override
  Widget build(BuildContext context) {
    final mine = store.bookings.where((b) => b['client'] == store.user).toList();
    if (mine.isEmpty) return empty(Icons.event_available, 'Réservez un produit depuis l’accueil.');
    return ListView(padding: const EdgeInsets.all(16), children: [
      for (final b in mine.reversed)
        bookingCard(b, ['En attente', 'Confirmée'].contains(b['status']) ? {'Annuler': 'Annulée'} : {}),
    ]);
  }
}

class SellerTab extends StatelessWidget {
  const SellerTab({super.key});

  void addProduct(BuildContext context) {
    final name = TextEditingController(), price = TextEditingController(),
        deposit = TextEditingController(), city = TextEditingController(),
        discount = TextEditingController();
    var cat = 0;
    var size = 'M';
    String? data;
    String? error;
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: const Text('Ajouter un produit'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
                ),
              if (data != null) Image.memory(base64Decode(data!), height: 120),
              OutlinedButton.icon(
                icon: const Icon(Icons.add_a_photo),
                label: Text(data == null ? 'Ajouter une photo' : 'Changer la photo'),
                onPressed: () async {
                  final picked = await pickPhoto();
                  if (picked != null && c.mounted) setState(() => data = picked);
                },
              ),
              const SizedBox(height: 12),
              field(name, 'Nom'),
              field(price, 'Prix par jour (DT)', number: true),
              field(deposit, 'Caution (DT)', number: true),
              field(city, 'Ville'),
              field(discount, 'Remise % (optionnel)', number: true),
              DropdownButton<int>(
                isExpanded: true,
                value: cat,
                items: [for (var i = 0; i < categories.length; i++)
                  DropdownMenuItem(value: i, child: Text(categories[i]))],
                onChanged: (v) => setState(() => cat = v!),
              ),
              if (cat == 0)
                DropdownButton<String>(
                  isExpanded: true,
                  value: size,
                  items: [for (final s in allSizes) DropdownMenuItem(value: s, child: Text('Taille $s'))],
                  onChanged: (v) => setState(() => size = v!),
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Annuler')),
            FilledButton(
              child: const Text('Ajouter'),
              onPressed: () {
                final day = num.tryParse(price.text), dep = num.tryParse(deposit.text);
                final disc = discount.text.trim().isEmpty ? 0 : int.tryParse(discount.text.trim());
                if (name.text.trim().isEmpty || city.text.trim().isEmpty) {
                  setState(() => error = 'Renseignez le nom et la ville');
                  return;
                }
                if (day == null || day <= 0 || dep == null || dep < 0) {
                  setState(() => error = 'Entrez un prix > 0 et une caution >= 0');
                  return;
                }
                if (disc == null || disc < 0 || disc > 90) {
                  setState(() => error = 'La remise doit être entre 0 et 90 %');
                  return;
                }
                final p = product(DateTime.now().millisecondsSinceEpoch, name.text.trim(), cat,
                    day, day * 6, day * 20, dep, city.text.trim());
                p['owner'] = store.user;
                if (data != null) p['data'] = data;
                if (disc > 0) p['discount'] = disc;
                if (cat == 0) p['size'] = size;
                store.products.add(p);
                store.save();
                Navigator.pop(c);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requests = store.bookings
        .where((b) => store.byId(b['product'])['owner'] == store.user)
        .toList();
    final revenue = requests
        .where((b) => b['status'] == 'Terminée')
        .fold<num>(0, (sum, b) {
      final p = store.byId(b['product']);
      return sum + (b['rent'] ?? rentalCost(p, daysOf(DateTimeRange(
          start: DateTime.parse(b['start']), end: DateTime.parse(b['end'])))));
    });
    return ListView(padding: const EdgeInsets.all(16), children: [
      FilledButton(onPressed: () => addProduct(context), child: const Text('Ajouter un produit')),
      const SizedBox(height: 12),
      info(Icons.payments, dt(revenue), 'Revenus des locations terminées'),
      title('Demandes de location'),
      if (requests.isEmpty) const Text('Aucune demande pour le moment.'),
      for (final b in requests.reversed)
        bookingCard(b, switch (b['status']) {
          'En attente' => {'Accepter': 'Confirmée', 'Refuser': 'Refusée'},
          'Confirmée' => {'Démarrer': 'En cours'},
          'En cours' => {'Produit retourné': 'Terminée'},
          _ => <String, String>{},
        }, showClient: true),
      title('Mes produits'),
      grid(context, store.products.where((p) => p['owner'] == store.user)),
    ]);
  }
}
