import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_profile.dart';
import 'note.dart';

class LocalStorage {
  late Isar _isar;
  late SharedPreferences _prefs;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [UserProfileSchema, NoteSchema],
      directory: dir.path,
    );
    _prefs = await SharedPreferences.getInstance();
  }

  // User Profile
  Future<UserProfile?> getUserProfile() async {
    return await _isar.userProfiles.where().findFirst();
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _isar.writeTxn(() async {
      await _isar.userProfiles.put(profile);
    });

    // Sync to SharedPrefs for Native Kotlin access (Widget/Wallpaper)
    await _prefs.setString('n_birth_date', profile.birthDate);
    if (profile.lifeExpectancyOverride != null) {
      await _prefs.setInt('n_life_expectancy', profile.lifeExpectancyOverride!);
    }
    if (profile.countryCodeOverride != null) {
      await _prefs.setString('n_country_code', profile.countryCodeOverride!);
    }
  }

  // Notes
  Future<List<Note>> getAllNotes() async {
    return await _isar.notes.where().findAll();
  }

  Future<Note?> getNoteForWeek(int weekIndex) async {
    return await _isar.notes.filter().weekIndexEqualTo(weekIndex).findFirst();
  }

  Future<void> saveNote(Note note) async {
    await _isar.writeTxn(() async {
      await _isar.notes.put(note);
    });
  }

  // Preferences
  bool get isOnboardingCompleted =>
      _prefs.getBool('onboarding_completed') ?? false;
  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool('onboarding_completed', value);
  }

  String get themeMode => _prefs.getString('theme_mode') ?? 'SYSTEM';
  Future<void> setThemeMode(String mode) async {
    await _prefs.setString('theme_mode', mode);
  }
}
