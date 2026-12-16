import 'package:flutter/material.dart';
import 'store.dart';
import 'screens.dart';

const allSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

Widget strip(BuildContext context, Iterable<Json> list) => SizedBox(
    height: 250,
    child: ListView(scrollDirection: Axis.horizontal, children: [
      for (final p in list)
        Container(width: 170, margin: const EdgeInsets.only(right: 10), child: productTile(context, p)),
    ]));

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final mine = store.products.where((p) => p['owner'] == store.user).toList();
    final ids = mine.map((p) => p['id']).toSet();
    final all = store.bookings.where((b) => ids.contains(b['product'])).toList();
    num sum(Iterable<Json> l) => l.fold<num>(0, (s, b) => s + (b['rent'] ?? 0));
    final done = all.where((b) => b['status'] == 'Terminée');
    final coming = all.where((b) => ['Confirmée', 'En cours'].contains(b['status']));
    final total = sum(done) + sum(coming);
    Widget kpi(IconData icon, String value, String label, Color tint) => Expanded(
          child: panel(
            padding: const EdgeInsets.all(12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: navy, size: 20),
              ),
              const SizedBox(height: 10),
              Text(value, style: bold.copyWith(fontSize: 20)),
              Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
            ]),
          ),
        );
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: gradient.copyWith(borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: orange.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Chiffre d’affaires',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(dt(total), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('Locations confirmées et terminées, hors caution et livraison',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
      Row(children: [
        kpi(Icons.payments_outlined, dt(sum(done)), 'Réalisé', tints[2]),
        const SizedBox(width: 10),
        kpi(Icons.schedule, dt(sum(coming)), 'À venir', tints[1]),
      ]),
      Row(children: [
        kpi(Icons.pending_actions, '${all.where((b) => b['status'] == 'En attente').length}',
            'Demandes en attente', tints[3]),
        const SizedBox(width: 10),
        kpi(Icons.inventory_2_outlined, '${mine.length}', 'Produits en ligne', tints[4]),
      ]),
      title('Chiffre d’affaires par produit'),
      if (mine.isEmpty) const Text('Ajoutez un produit depuis l’onglet Gestion.'),
      for (final p in mine)
        () {
          final v = sum([...done, ...coming].where((b) => b['product'] == p['id']));
          final ratio = total == 0 ? 0.0 : (v / total).toDouble();
          return panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(p['name'], style: const TextStyle(fontWeight: FontWeight.w600, color: navy))),
              Text(dt(v), style: bold.copyWith(fontSize: 15)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                color: orange,
                backgroundColor: const Color(0xFFEDF1F7),
                minHeight: 8,
              ),
            ),
          ]));
        }(),
    ]);
  }
}

// Estimation simple à partir de la taille et du poids.
String sizeFor(int height, int weight, bool woman) {
  final limits = woman ? [48, 55, 68, 80, 100] : [55, 62, 75, 88, 105];
  var i = limits.indexWhere((l) => weight < l);
  if (i < 0) i = 5;
  if (height >= (woman ? 175 : 185) && i < 5) i++;
  return allSizes[i];
}

String fitText(String size, String mine) {
  final gap = allSizes.indexOf(size) - allSizes.indexOf(mine);
  if (gap == 0) return 'Devrait bien vous aller';
  return gap < 0 ? 'Risque d’être serré pour vous' : 'Risque d’être large pour vous';
}

Widget fitCard(Json p) {
  final mine = store.sizes[store.user];
  return info(Icons.accessibility_new, 'Vêtement taille ${p['size']}', mine == null
      ? 'Renseignez vos mesures dans l’onglet Assistant.'
      : '${fitText(p['size'], mine)} (votre taille estimée : $mine)');
}

const outfits = {
  'Femme': {
    'Soirée': 'Robe longue satinée, sandales à talons, pochette dorée et boucles d’oreilles fines.',
    'Travail': 'Blazer structuré, pantalon droit taille haute, top uni et mocassins.',
    'Quotidien': 'Jean large, t-shirt ajusté, veste en jean et baskets blanches.',
  },
  'Homme': {
    'Soirée': 'Costume bleu nuit, chemise blanche et chaussures en cuir noir.',
    'Travail': 'Chino beige, chemise bleu ciel, veste décontractée et derbies.',
    'Quotidien': 'Jean droit, t-shirt blanc, surchemise et baskets.',
  },
};

class AssistantTab extends StatefulWidget {
  const AssistantTab({super.key});
  @override
  State<AssistantTab> createState() => _AssistantState();
}

class _AssistantState extends State<AssistantTab> {
  final height = TextEditingController(), weight = TextEditingController();
  String gender = 'Femme', occasion = 'Soirée';

  @override
  void dispose() {
    height.dispose();
    weight.dispose();
    super.dispose();
  }

  Widget choice(List<String> values, String current, void Function(String) pick) =>
      Wrap(spacing: 8, children: [
        for (final v in values)
          ChoiceChip(label: Text(v), selected: v == current, onSelected: (_) => setState(() => pick(v))),
      ]);

  @override
  Widget build(BuildContext context) {
    final mine = store.sizes[store.user];
    return ListView(padding: const EdgeInsets.all(14), children: [
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: gradient.copyWith(borderRadius: BorderRadius.circular(20)),
        child: const Row(children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Color(0x33FFFFFF),
            child: Icon(Icons.auto_awesome, color: orange, size: 22),
          ),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Trouvez votre tenue',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Estimation de taille et idées selon votre morphologie.',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ])),
        ]),
      ),
      panel(
        padding: const EdgeInsets.all(12),
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: field(height, 'Taille (cm)', number: true)),
            const SizedBox(width: 10),
            Expanded(child: field(weight, 'Poids (kg)', number: true)),
          ]),
          const Text('Profil', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54)),
          const SizedBox(height: 4),
          choice(['Femme', 'Homme'], gender, (v) => gender = v),
          const SizedBox(height: 6),
          const Text('Occasion', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54)),
          const SizedBox(height: 4),
          choice(['Soirée', 'Travail', 'Quotidien'], occasion, (v) => occasion = v),
          const SizedBox(height: 10),
          FilledButton.icon(
            icon: const Icon(Icons.checkroom),
            label: const Text('Proposer une tenue'),
            onPressed: () {
              final h = int.tryParse(height.text), w = int.tryParse(weight.text);
              if (h == null || w == null || h < 120 || h > 220 || w < 35 || w > 200) {
                toast(context, 'Entrez une taille entre 120 et 220 cm et un poids entre 35 et 200 kg');
                return;
              }
              store.sizes[store.user!] = sizeFor(h, w, gender == 'Femme');
              store.save();
              setState(() {});
            },
          ),
        ]),
      ),
      if (mine != null) ...[
        title('Votre tenue'),
        panel(
          color: const Color(0xFFFFF8F2),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: orange, borderRadius: BorderRadius.circular(14)),
              child: Text(mine, style: bold.copyWith(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Taille estimée : $mine', style: bold.copyWith(fontSize: 16)),
              const SizedBox(height: 4),
              Text(outfits[gender]![occasion]!, style: const TextStyle(color: Colors.black87)),
            ])),
          ]),
        ),
        const Text('Estimation indicative : vérifiez les mesures du vêtement avant de louer.',
            style: TextStyle(color: Colors.black54, fontSize: 12)),
        title('Vêtements disponibles'),
        ...() {
          final matching = store.products
              .where((p) => p['size'] != null && (p['gender'] == null || p['gender'] == gender))
              .toList();
          return [
            for (final p in matching)
              () {
                final fit = fitText(p['size'], mine);
                final ok = fit == 'Devrait bien vous aller';
                return panel(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  Row(children: [
                    Expanded(child: Text('${p['name']} (taille ${p['size']})',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: navy))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (ok ? Colors.green : Colors.deepOrange).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(fit,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: ok ? Colors.green[700] : Colors.deepOrange)),
                    ),
                  ]),
                );
              }(),
            const SizedBox(height: 8),
            if (matching.isEmpty)
              const Text('Aucun vêtement disponible pour ce profil.')
            else
              grid(context, matching),
          ];
        }(),
      ],
    ]);
  }
}
