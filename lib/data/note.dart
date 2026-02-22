import 'package:isar_community/isar.dart';

part 'note.g.dart';

@collection
class Note {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late int weekIndex;

  late String content;
  late DateTime createdAt;
  String? emotion; // "Happy", "Sad", "Neutral"
}
