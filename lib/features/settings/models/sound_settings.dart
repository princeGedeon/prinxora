enum FocusCue { work, short, long }

const soundStyles = <String, String>{
  'chime': 'Carillon',
  'wood': 'Boisé',
  'crystal': 'Cristal',
};

class SoundSettings {
  const SoundSettings({
    this.enabled = true,
    this.volume = .5,
    this.style = 'chime',
  });
  final bool enabled;
  final double volume;
  final String style;
  String asset(FocusCue cue) => 'sounds/${style}_${cue.name}.wav';
  factory SoundSettings.fromPreferences(Map<String, String> preferences) {
    final volume = double.tryParse(preferences['soundVolume'] ?? '');
    return SoundSettings(
      enabled: preferences['soundEnabled'] != 'false',
      volume: volume != null && volume.isFinite ? volume.clamp(0, 1) : .5,
      style: soundStyles.containsKey(preferences['soundStyle'])
          ? preferences['soundStyle']!
          : 'chime',
    );
  }
}
