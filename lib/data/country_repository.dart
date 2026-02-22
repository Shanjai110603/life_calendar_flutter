import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class CountryData {
  final int lifeExpectancy;
  final String weekStart;
  final String dateFormat;
  final List<String> holidays;
  final String theme;

  CountryData({
    required this.lifeExpectancy,
    required this.weekStart,
    required this.dateFormat,
    required this.holidays,
    required this.theme,
  });

  factory CountryData.fromJson(Map<String, dynamic> json) {
    return CountryData(
      lifeExpectancy: json['life_expectancy'] ?? 80,
      weekStart: json['week_start'] ?? 'MONDAY',
      dateFormat: json['date_format'] ?? 'DD/MM/YYYY',
      holidays: List<String>.from(json['holidays'] ?? []),
      theme: json['theme'] ?? 'MINIMAL',
    );
  }
}

class CountryRepository {
  Map<String, CountryData> _countryMap = {};

  Future<void> load() async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/country_data.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString);

      _countryMap = jsonMap
          .map((key, value) => MapEntry(key, CountryData.fromJson(value)));
    } catch (e) {
      debugPrint("Error loading country data: $e");
    }
  }

  CountryData getCountryData(String countryCode) {
    return _countryMap[countryCode.toUpperCase()] ??
        _countryMap['DEFAULT'] ??
        CountryData(
            lifeExpectancy: 80,
            weekStart: 'MONDAY',
            dateFormat: 'DD/MM/YYYY',
            holidays: [],
            theme: 'MINIMAL');
  }

  List<String> getAllCountries() {
    return _countryMap.keys.where((k) => k != 'DEFAULT').toList()..sort();
  }
}
