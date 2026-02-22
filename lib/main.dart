import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/country_repository.dart';
import 'data/local_storage.dart';
import 'ui/main_screen.dart';
import 'ui/setup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Dependency Injection (Simple Manual DI)
  final localStorage = LocalStorage();
  await localStorage.init();

  final countryRepository = CountryRepository();
  await countryRepository.load();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: localStorage),
        Provider.value(value: countryRepository),
      ],
      child: const LifeCalendarApp(),
    ),
  );
}

class LifeCalendarApp extends StatelessWidget {
  const LifeCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Basic Theme based on "Electric Blue" and "Charcoal"
    return MaterialApp(
      title: 'Life Calendar',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF2979FF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2979FF),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2979FF),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system, // simplified, can be read from prefs
      home: _DeciderScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class _DeciderScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final storage = context.read<LocalStorage>();
    if (storage.isOnboardingCompleted) {
      return const MainScreen();
    } else {
      return const SetupScreen();
    }
  }
}
