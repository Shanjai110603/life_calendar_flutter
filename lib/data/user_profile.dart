import 'package:isar_community/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = Isar.autoIncrement;

  late String birthDate; // ISO-8601
  late DateTime creationDate;

  int? lifeExpectancyOverride;
  String? countryCodeOverride;

  bool isPremium = false;
}
