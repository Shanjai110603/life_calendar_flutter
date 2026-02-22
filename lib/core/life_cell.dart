class LifeCell {
  final int index;
  final DateTime startDate;
  final DateTime endDate;
  final bool isPast;
  final bool isCurrent;
  final int ageInYears;
  final bool hasMilestone;
  final String? milestoneLabel;
  final String? note;

  LifeCell({
    required this.index,
    required this.startDate,
    required this.endDate,
    required this.isPast,
    required this.isCurrent,
    required this.ageInYears,
    required this.hasMilestone,
    this.milestoneLabel,
    this.note,
  });
}
