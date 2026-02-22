import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/life_engine.dart';
import '../core/life_cell.dart';
import '../data/country_repository.dart';
import '../data/local_storage.dart';
import 'life_grid.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<LifeCell> _cells = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final storage = context.read<LocalStorage>();
    final countryRepo = context.read<CountryRepository>();

    final profile = await storage.getUserProfile();
    if (profile != null) {
      final countryData =
          countryRepo.getCountryData(profile.countryCodeOverride ?? "DEFAULT");

      // Calculate Grid
      final config = LifeConfig(
        birthDate: DateTime.parse(profile.birthDate),
        lifeExpectancyYears:
            profile.lifeExpectancyOverride ?? countryData.lifeExpectancy,
        // TODO: Load custom milestones
      );

      setState(() {
        _cells = LifeCalculationEngine.calculateGrid(
            config: config, currentDate: DateTime.now());
        _isLoading = false;
      });
    }
  }

  void _onCellTap(LifeCell cell) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text("Week ${cell.index + 1} - Age ${cell.ageInYears}")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Life Calendar"),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : InteractiveViewer(
              minScale: 0.1,
              maxScale: 10.0,
              boundaryMargin: const EdgeInsets.all(100),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: LifeGrid(
                  cells: _cells,
                  onCellTap: _onCellTap,
                ),
              ),
            ),
    );
  }
}
