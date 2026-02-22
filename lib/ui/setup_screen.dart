import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/country_repository.dart';
import '../data/local_storage.dart';
import '../data/user_profile.dart';
import 'main_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  DateTime? _selectedDate;
  String? _selectedCountry;
  late int _lifeExpectancy;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _lifeExpectancy = 80; // Default
  }

  void _onCountryChanged(String? code) {
    if (code == null) return;
    setState(() {
      _selectedCountry = code;
      final repo = context.read<CountryRepository>();
      final data = repo.getCountryData(code);
      _lifeExpectancy = data.lifeExpectancy;
    });
  }

  Future<void> _submit() async {
    if (_selectedDate == null || _selectedCountry == null) return;

    final storage = context.read<LocalStorage>();

    final profile = UserProfile()
      ..birthDate = _selectedDate!.toIso8601String()
      ..creationDate = DateTime.now()
      ..countryCodeOverride = _selectedCountry
      ..lifeExpectancyOverride = _lifeExpectancy;

    await storage.saveUserProfile(profile);
    await storage.setOnboardingCompleted(true);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final countryRepo = context.read<CountryRepository>();
    final countries = countryRepo.getAllCountries();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Life Calendar",
                  style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text("Visualize your life in weeks. Memento Mori.",
                  style: Theme.of(context).textTheme.bodyLarge),

              const Spacer(),

              // Date Picker
              ListTile(
                title: Text(_selectedDate == null
                    ? "Select Birthdate"
                    : "${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}"),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.now().subtract(const Duration(days: 365 * 25)),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _selectedDate = date);
                  }
                },
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 16),

              // Country Picker
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "Country",
                  border: OutlineInputBorder(),
                ),
                // ignore: deprecated_member_use
                value: _selectedCountry,
                items: countries
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: _onCountryChanged,
              ),
              const SizedBox(height: 16),

              // Life Expectancy Slider
              Text("Life Expectancy: $_lifeExpectancy years"),
              Slider(
                value: _lifeExpectancy.toDouble(),
                min: 50,
                max: 100,
                divisions: 50,
                label: "$_lifeExpectancy",
                onChanged: (val) =>
                    setState(() => _lifeExpectancy = val.toInt()),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: (_selectedDate != null && _selectedCountry != null)
                      ? _submit
                      : null,
                  child: const Text("Create Calendar"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
