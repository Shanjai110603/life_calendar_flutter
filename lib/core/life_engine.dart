import 'life_cell.dart';

class LifeConfig {
  final DateTime birthDate;
  final int lifeExpectancyYears;
  final List<Milestone> milestones;

  LifeConfig({
    required this.birthDate,
    required this.lifeExpectancyYears,
    this.milestones = const [],
  });
}

class Milestone {
  final int age;
  final String label;

  Milestone(this.age, this.label);
}

class LifeCalculationEngine {
  static List<LifeCell> calculateGrid({
    required LifeConfig config,
    required DateTime currentDate,
  }) {
    final totalWeeks = config.lifeExpectancyYears * 52;
    final grid = <LifeCell>[];

    // Find the Monday of the week of birth (Simple logic: just assume birthDate is start for now,
    // or adjust to previous Monday if strict week start is needed. keeping it simple for MVP port)
    // To be precise:
    // var currentWeekStart = config.birthDate.subtract(Duration(days: config.birthDate.weekday - 1));
    var currentWeekStart = config.birthDate;

    for (var i = 0; i < totalWeeks; i++) {
      final currentWeekEnd = currentWeekStart.add(const Duration(days: 6));

      final isPast = currentWeekEnd.isBefore(currentDate);
      final isCurrent = !isPast &&
          (currentDate.isAfter(currentWeekStart) ||
              currentDate.isAtSameMomentAs(currentWeekStart)) &&
          (currentDate.isBefore(currentWeekEnd) ||
              currentDate.isAtSameMomentAs(currentWeekEnd));

      // Age approx
      final ageInYears =
          currentWeekStart.difference(config.birthDate).inDays ~/ 365;

      // Milestone check (simple: if age matches milestone age and it's the first week of that age)
      // This is a rough heuristic.
      final milestone = config.milestones.firstWhere(
        (m) =>
            m.age == ageInYears &&
            currentWeekStart
                    .difference(
                        config.birthDate.add(Duration(days: m.age * 365)))
                    .inDays
                    .abs() <
                7,
        orElse: () => Milestone(-1, ''),
      );

      grid.add(LifeCell(
        index: i,
        startDate: currentWeekStart,
        endDate: currentWeekEnd,
        isPast: isPast,
        isCurrent: isCurrent,
        ageInYears: ageInYears,
        hasMilestone: milestone.age != -1,
        milestoneLabel: milestone.age != -1 ? milestone.label : null,
      ));

      currentWeekStart = currentWeekStart.add(const Duration(days: 7));
    }

    return grid;
  }
}
