class AppNotificationSettings {
  const AppNotificationSettings({
    this.enabled = false,
    this.pomodoro = true,
    this.deadlines = true,
    this.showTitles = false,
  });
  final bool enabled, pomodoro, deadlines, showTitles;
  factory AppNotificationSettings.fromPreferences(Map<String, String> values) =>
      AppNotificationSettings(
        enabled: values['notifications.enabled'] == 'true',
        pomodoro: values['notifications.pomodoro'] != 'false',
        deadlines: values['notifications.deadlines'] != 'false',
        showTitles: values['notifications.showTitles'] == 'true',
      );
}
