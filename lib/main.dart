import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'store.dart';
import 'screens.dart';
import 'extras.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load();
  runApp(const RentItApp());
}

class RentItApp extends StatelessWidget {
  const RentItApp({super.key});

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c));
    return MaterialApp(
      title: 'RentIt',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, secondary: sky),
        scaffoldBackgroundColor: const Color(0xFFF3F6FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          elevation: 8,
          shadowColor: const Color(0x22243B53),
          indicatorColor: orange.withValues(alpha: 0.25),
          labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
                fontSize: 12,
                fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
                color: s.contains(WidgetState.selected) ? navy : Colors.black54,
              )),
          iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
                color: s.contains(WidgetState.selected) ? navy : Colors.black54,
              )),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: border(const Color(0x1F243B53)),
          enabledBorder: border(const Color(0x1F243B53)),
          focusedBorder: border(sky),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: orange,
            foregroundColor: navy,
            minimumSize: const Size(0, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      // Largeur de téléphone, même quand on teste dans Chrome.
      builder: (_, child) => ColoredBox(
        color: const Color(0xFFDDE4EE),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: child)),
      ),
      home: ListenableBuilder(
        listenable: store,
        builder: (_, __) => store.user == null ? const LoginScreen() : const Shell(),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final seller = store.isSeller;
    final pages = seller
        ? [('Tableau de bord', Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
           ('Gestion', Icons.storefront_outlined, Icons.storefront, 'Gestion')]
        : [('RentIt', Icons.home_outlined, Icons.home, 'Accueil'),
           ('Mes favoris', Icons.favorite_border, Icons.favorite, 'Favoris'),
           ('Assistant tenue', Icons.auto_awesome_outlined, Icons.auto_awesome, 'Assistant'),
           ('Mes locations', Icons.event_outlined, Icons.event, 'Locations')];
    final safeIndex = index < pages.length ? index : 0;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: orange.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.autorenew, size: 18, color: orange),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(pages[safeIndex].$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ]),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(seller ? 'Vendeur' : 'Acheteur',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(Icons.logout),
            onPressed: () {
              store.user = null;
              store.save();
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (_, __) => seller
            ? [DashboardTab(), SellerTab()][safeIndex]
            : [HomeTab(), FavoritesTab(), AssistantTab(), BookingsTab()][safeIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: [
          for (final p in pages)
            NavigationDestination(icon: Icon(p.$2), selectedIcon: Icon(p.$3), label: p.$4),
        ],
      ),
    );
  }
}
