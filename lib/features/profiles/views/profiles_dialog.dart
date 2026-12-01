import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/widgets/components.dart';
import '../../pomodoro/controllers/focus_controller.dart';
import '../controllers/profiles_controller.dart';
import '../models/local_profile.dart';

IconData profileIcon(String avatar) => switch (avatar) {
  'science' => Icons.science_outlined,
  'work' => Icons.work_outline,
  'school' => Icons.school_outlined,
  'nature' => Icons.spa_outlined,
  'explore' => Icons.explore_outlined,
  _ => Icons.person_outline,
};

class ProfilesButton extends ConsumerWidget {
  const ProfilesButton({super.key, this.expanded = false});
  final bool expanded;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(profilesEnabledProvider)) {
      return const CircleAvatar(
        radius: 17,
        child: Text('P', style: TextStyle(fontSize: 13)),
      );
    }
    final profile = ref.watch(profilesControllerProvider).active;
    final avatar = CircleAvatar(
      radius: 17,
      backgroundColor: Color(profile.color),
      child: Icon(profileIcon(profile.avatar), color: Colors.white, size: 19),
    );
    void open() => showDialog<void>(
      context: context,
      builder: (_) => const ProfilesDialog(),
    );
    return expanded
        ? OutlinedButton.icon(
            onPressed: open,
            icon: avatar,
            label: Text(
              'Profil : ${profile.name}',
              overflow: TextOverflow.ellipsis,
            ),
          )
        : IconButton(
            tooltip: 'Changer de profil · ${profile.name}',
            onPressed: open,
            icon: avatar,
          );
  }
}

class ProfilesDialog extends ConsumerStatefulWidget {
  const ProfilesDialog({super.key});
  @override
  ConsumerState<ProfilesDialog> createState() => _ProfilesDialogState();
}

class _ProfilesDialogState extends ConsumerState<ProfilesDialog> {
  String? error;
  bool showArchived = false;
  void attempt(VoidCallback action) {
    try {
      action();
    } catch (e) {
      if (mounted) {
        setState(() => error = '$e');
      }
    }
  }

  Future<void> switchTo(LocalProfile target) async {
    try {
      final profiles = ref.read(profilesControllerProvider.notifier);
      if (target.id == ref.read(profilesControllerProvider).activeId) {
        return;
      }
      ref.read(sessionActivityProvider).ensureIdle();
      final focus = ref.read(focusControllerProvider);
      if (focus.running) {
        final yes = await confirm(
          context,
          'Mettre le Pomodoro en pause ?',
          'Le minuteur du profil actuel sera enregistré en pause. Il ne continuera pas dans « ${target.name} ».',
          label: 'Mettre en pause et changer',
        );
        if (!yes || !mounted) {
          return;
        }
        ref.read(focusControllerProvider.notifier).pause();
      }
      if (!mounted) {
        return;
      }
      // The keyed profile scope will dispose this route, all drafts and timers.
      profiles.switchTo(target.id);
    } catch (e) {
      if (mounted) {
        setState(() => error = 'Changement impossible : $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(profilesControllerProvider);
    final controller = ref.read(profilesControllerProvider.notifier);
    return AlertDialog(
      title: const Text('Vos profils locaux'),
      content: SizedBox(
        width: 570,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Chaque profil garde ses projets, tâches, planning, thème et Pomodoro dans sa propre base. Changer de profil ferme les formulaires non enregistrés.',
              ),
              const SizedBox(height: 12),
              ...catalog.available.map(
                (profile) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Color(profile.color),
                    child: Icon(
                      profileIcon(profile.avatar),
                      color: Colors.white,
                    ),
                  ),
                  title: Text(profile.name),
                  subtitle: Text(
                    profile.id == catalog.activeId
                        ? 'Profil actif'
                        : 'Données séparées',
                  ),
                  onTap: profile.id == catalog.activeId
                      ? null
                      : () => switchTo(profile),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Options de ${profile.name}',
                    onSelected: (action) async {
                      if (action == 'edit') {
                        await showDialog<void>(
                          context: context,
                          builder: (_) => ProfileEditor(profile: profile),
                        );
                      } else if (action == 'archive') {
                        final yes = await confirm(
                          context,
                          'Archiver « ${profile.name} » ?',
                          'Le profil sera masqué de la liste, sans effacer sa base. Vous pourrez le rétablir ici.',
                        );
                        if (yes && mounted) {
                          attempt(() => controller.archive(profile.id));
                        }
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Nom, avatar et couleur'),
                      ),
                      if (profile.id != catalog.activeId)
                        const PopupMenuItem(
                          value: 'archive',
                          child: Text('Archiver le profil'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  await showDialog<void>(
                    context: context,
                    builder: (_) => const ProfileEditor(),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Créer un profil'),
              ),
              if (catalog.profiles.any((p) => p.archived)) ...[
                TextButton(
                  onPressed: () => setState(() => showArchived = !showArchived),
                  child: Text(
                    showArchived
                        ? 'Masquer les profils archivés'
                        : 'Voir les profils archivés',
                  ),
                ),
                if (showArchived)
                  ...catalog.profiles
                      .where((p) => p.archived)
                      .map(
                        (profile) => ListTile(
                          title: Text(profile.name),
                          trailing: TextButton(
                            onPressed: () =>
                                attempt(() => controller.unarchive(profile.id)),
                            child: const Text('Rétablir'),
                          ),
                        ),
                      ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Ce sont des espaces d’organisation, pas des comptes protégés par mot de passe. Ils ne constituent pas une séparation sécurisée entre plusieurs personnes.',
                style: TextStyle(fontSize: 12),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}

class ProfileEditor extends ConsumerStatefulWidget {
  const ProfileEditor({super.key, this.profile});
  final LocalProfile? profile;
  @override
  ConsumerState<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<ProfileEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name;
  late int color;
  late String avatar;
  String? error;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.profile?.name);
    color = widget.profile?.color ?? profileColors.first;
    avatar = widget.profile?.avatar ?? profileAvatars.first;
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.profile == null ? 'Créer un profil' : 'Personnaliser ce profil',
    ),
    content: SizedBox(
      width: 460,
      child: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: name,
                autofocus: true,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Nom du profil',
                  hintText: 'Personnel, Recherche, Travail…',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Choisissez un nom.' : null,
              ),
              const SizedBox(height: 14),
              const Text('Couleur du profil'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var index = 0; index < profileColors.length; index++)
                    Semantics(
                      label: 'Couleur ${index + 1}',
                      selected: color == profileColors[index],
                      button: true,
                      child: IconButton(
                        tooltip: 'Couleur ${index + 1}',
                        onPressed: () =>
                            setState(() => color = profileColors[index]),
                        style: IconButton.styleFrom(
                          backgroundColor: Color(profileColors[index]),
                          foregroundColor: Colors.white,
                        ),
                        icon: Icon(
                          color == profileColors[index]
                              ? Icons.check
                              : Icons.circle_outlined,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const Text('Avatar'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < profileAvatars.length; i++)
                    ChoiceChip(
                      label: Icon(profileIcon(profileAvatars[i]), size: 21),
                      tooltip: [
                        'Personnel',
                        'Recherche',
                        'Travail',
                        'Études',
                        'Nature',
                        'Exploration',
                      ][i],
                      selected: avatar == profileAvatars[i],
                      onSelected: (_) =>
                          setState(() => avatar = profileAvatars[i]),
                    ),
                ],
              ),
              if (widget.profile == null) ...[
                const SizedBox(height: 18),
                const Text(
                  'Le nouveau profil commence vide. Ouvrez-le ensuite pour répondre au questionnaire ou le passer.',
                ),
              ],
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () {
          if (!form.currentState!.validate()) {
            return;
          }
          try {
            final controller = ref.read(profilesControllerProvider.notifier);
            if (widget.profile == null) {
              controller.create(name.text, color, avatar);
            } else {
              controller.edit(widget.profile!.id, name.text, color, avatar);
            }
            Navigator.pop(context);
          } catch (e) {
            setState(() => error = 'Profil non enregistré : $e');
          }
        },
        child: const Text('Enregistrer'),
      ),
    ],
  );
}
