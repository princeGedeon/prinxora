class FocusState {
  const FocusState({
    this.work = 25,
    this.short = 5,
    this.long = 15,
    this.cycles = 4,
    this.completed = 0,
    this.focusSeconds = 0,
    this.remaining = 1500,
    this.phase = 'work',
    this.task,
    this.deadline,
    this.error,
  });
  final int work, short, long, cycles, completed, focusSeconds, remaining;
  final String phase;
  final String? task, error;
  final DateTime? deadline;
  bool get running => deadline != null;
  int get duration =>
      (phase == 'work'
          ? work
          : phase == 'short'
          ? short
          : long) *
      60;
  Map<String, dynamic> toJson() => {
    'work': work,
    'short': short,
    'long': long,
    'cycles': cycles,
    'completed': completed,
    'focusSeconds': focusSeconds,
    'remaining': remaining,
    'phase': phase,
    'task': task,
    'deadline': deadline?.toUtc().toIso8601String(),
  };
  factory FocusState.fromJson(Map<String, dynamic> json) {
    int number(String key, int fallback, int max) =>
        (json[key] as int? ?? fallback).clamp(1, max);
    final phase = ['work', 'short', 'long'].contains(json['phase'])
        ? json['phase'] as String
        : 'work';
    return FocusState(
      work: number('work', 25, 180),
      short: number('short', 5, 60),
      long: number('long', 15, 120),
      cycles: number('cycles', 4, 12),
      completed: (json['completed'] as int? ?? 0).clamp(0, 10000000),
      focusSeconds: (json['focusSeconds'] as int? ?? 0).clamp(0, 1000000000),
      remaining: (json['remaining'] as int? ?? 1500).clamp(0, 10800),
      phase: phase,
      task: json['task'] as String?,
      deadline: DateTime.tryParse(json['deadline'] as String? ?? ''),
    );
  }
  FocusState change(Map<String, dynamic> changes, {String? error}) =>
      FocusState.fromJson({...toJson(), ...changes}).withError(error);
  FocusState withError(String? value) => FocusState(
    work: work,
    short: short,
    long: long,
    cycles: cycles,
    completed: completed,
    focusSeconds: focusSeconds,
    remaining: remaining,
    phase: phase,
    task: task,
    deadline: deadline,
    error: value,
  );
}
