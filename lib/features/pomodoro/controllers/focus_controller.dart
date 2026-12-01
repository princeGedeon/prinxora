import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../models/focus_state.dart';
import '../../settings/controllers/sound_controller.dart';
import '../../settings/models/sound_settings.dart';
import '../../notifications/controllers/notification_controller.dart';

final focusControllerProvider = NotifierProvider<FocusController, FocusState>(
  FocusController.new,
  dependencies: [
    workspaceRepositoryProvider,
    soundControllerProvider,
    notificationControllerProvider,
  ],
);

class FocusController extends Notifier<FocusState> {
  Timer? _timer;
  @override
  FocusState build() {
    ref.onDispose(() => _timer?.cancel());
    try {
      final raw = ref.read(workspaceRepositoryProvider).preference('focus');
      final initial = raw == null
          ? const FocusState()
          : FocusState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (initial.running) {
        _startTicker();
      }
      return initial;
    } catch (_) {
      return const FocusState();
    }
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  void _commit(FocusState next) {
    ref.read(workspaceRepositoryProvider).setPreferences({
      'focus': jsonEncode(next.toJson()),
    });
    state = next;
    if (!next.running) {
      _timer?.cancel();
    }
  }

  void start() {
    if (!state.running) {
      _commit(
        state.change({
          'deadline': DateTime.now()
              .add(Duration(seconds: state.remaining))
              .toUtc()
              .toIso8601String(),
        }),
      );
      _startTicker();
    }
  }

  void pause() {
    tick();
    _commit(state.change({'deadline': null}));
  }

  void reset() =>
      _commit(state.change({'deadline': null, 'remaining': state.duration}));
  void selectPhase(String value) {
    if (state.running || !['work', 'short', 'long'].contains(value)) {
      return;
    }
    final next = state.change({'phase': value, 'deadline': null});
    _commit(next.change({'remaining': next.duration}));
  }

  void configure(int work, int short, int long, int cycles) {
    if (work < 1 ||
        work > 180 ||
        short < 1 ||
        short > 60 ||
        long < 1 ||
        long > 120 ||
        cycles < 1 ||
        cycles > 12) {
      throw const FormatException('Durées invalides.');
    }
    final next = state.change({
      'work': work,
      'short': short,
      'long': long,
      'cycles': cycles,
      'deadline': null,
    });
    _commit(next.change({'remaining': next.duration}));
  }

  void selectTask(String? id) => _commit(state.change({'task': id}));
  void tick({DateTime? now}) {
    if (!state.running) {
      return;
    }
    final remaining = math.max(
      0,
      (state.deadline!.difference(now ?? DateTime.now()).inMilliseconds / 1000)
          .ceil(),
    );
    if (remaining > 0) {
      state = state.change({'remaining': remaining});
      return;
    }
    final finished = FocusCue.values.byName(state.phase);
    final occurrence = state.deadline!.toUtc().toIso8601String();
    final completed = state.completed + (state.phase == 'work' ? 1 : 0);
    final phase = state.phase == 'work'
        ? (completed % state.cycles == 0 ? 'long' : 'short')
        : 'work';
    final next = state.change({
      'deadline': null,
      'phase': phase,
      'completed': completed,
      'focusSeconds':
          state.focusSeconds + (state.phase == 'work' ? state.work * 60 : 0),
    });
    try {
      _commit(next.change({'remaining': next.duration}));
    } catch (_) {
      state = next.change({
        'remaining': next.duration,
      }, error: 'Le résultat du minuteur n’a pas pu être enregistré.');
    }
    unawaited(
      ref.read(soundControllerProvider).play(finished).catchError((Object _) {
        if (ref.mounted) {
          state = state.withError(
            'La phase est terminée, mais le son n’a pas pu être joué. Vérifiez les réglages audio.',
          );
        }
      }),
    );
    unawaited(
      ref
          .read(notificationControllerProvider)
          .phaseFinished(finished, occurrence)
          .catchError((Object _) {
            if (ref.mounted) {
              state = state.withError(
                'Phase terminée. La notification n’a pas pu être affichée ; vérifiez les permissions système.',
              );
            }
          }),
    );
  }
}
