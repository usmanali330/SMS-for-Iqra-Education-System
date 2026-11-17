class SeasonTimetablePeriod {
  int? id;
  int sortOrder;
  String startTime;
  String endTime;
  bool isBreak;
  String label;
  final Map<int, String> cells;

  SeasonTimetablePeriod({
    this.id,
    required this.sortOrder,
    required this.startTime,
    required this.endTime,
    this.isBreak = false,
    this.label = '',
    Map<int, String>? cells,
  }) : cells = cells ?? {for (var day = 1; day <= 6; day++) day: ''};

  factory SeasonTimetablePeriod.fromMap(
    Map<String, Object?> period,
    Map<int, String> cells,
  ) => SeasonTimetablePeriod(
    id: period['id'] as int?,
    sortOrder: period['sort_order'] as int? ?? 0,
    startTime: period['start_time'] as String? ?? '08:00',
    endTime: period['end_time'] as String? ?? '08:45',
    isBreak: (period['is_break'] as int? ?? 0) == 1,
    label: period['label'] as String? ?? '',
    cells: cells,
  );
}
