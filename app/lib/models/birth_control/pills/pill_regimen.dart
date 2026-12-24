class PillRegimen {
  final int? id;
  final String name;
  final int activePills;
  final int placeboPills;
  final DateTime startDate;
  final bool isActive;

  PillRegimen({
    this.id,
    required this.name,
    required this.activePills,
    required this.placeboPills,
    required this.startDate,
    required this.isActive,
  });

  PillRegimen copyWith({
    int? id,
    String? name,
    int? activePills,
    int? placeboPills,
    DateTime? startDate,
    bool? isActive,
  }) {
    return PillRegimen(
      id: id ?? this.id,
      name: name ?? this.name,
      activePills: activePills ?? this.activePills,
      placeboPills: placeboPills ?? this.placeboPills,
      startDate: startDate ?? this.startDate,
      isActive: isActive ?? this.isActive,
    );
  }

  int get packLength => activePills + placeboPills;

  /// Calendar days from the start of the regimen to [date], ignoring the time of day.
  /// UTC days always have 24 hours, so daylight saving changes do not shift the count.
  int _daysSinceStart(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day)
          .difference(DateTime.utc(startDate.year, startDate.month, startDate.day))
          .inDays;

  /// The pill number (from 1) due on [date], or 0 if the regimen has not started.
  int pillNumberOn(DateTime date) {
    final days = _daysSinceStart(date);
    return days < 0 ? 0 : days % packLength + 1;
  }

  /// Midnight on the first day of the pack in use on [date].
  /// The regimen repeats, so this moves forward every [packLength] days.
  DateTime packStartOn(DateTime date) {
    final days = _daysSinceStart(date);
    final completedPacks = days < 0 ? 0 : days ~/ packLength;
    return DateTime(startDate.year, startDate.month, startDate.day + completedPacks * packLength);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'active_pills': activePills,
      'placebo_pills': placeboPills,
      'start_date': startDate.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  factory PillRegimen.fromMap(Map<String, dynamic> map) {
    return PillRegimen(
      id: map['id'],
      name: map['name'],
      activePills: map['active_pills'],
      placeboPills: map['placebo_pills'],
      startDate: DateTime.parse(map['start_date']),
      isActive: map['is_active'] == 1,
    );
  }
}