import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cardcapture/viewmodels/card_scanner_viewmodel.dart';
import 'package:cardcapture/viewmodels/saved_cards_viewmodel.dart';
import 'package:cardcapture/views/home_view.dart';
import 'package:cardcapture/services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  await DatabaseService.instance.database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CardScannerViewModel()),
        ChangeNotifierProvider(create: (_) => SavedCardsViewModel()),
      ],
      child: MaterialApp(
        title: 'Visiting Card Scanner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ),
        home: const HomeView(),
      ),
    );
  }
}
