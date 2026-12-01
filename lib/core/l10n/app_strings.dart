import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

const appLanguages = <String, String>{
  'fr': 'Français',
  'en': 'English',
  'it': 'Italiano',
  'es': 'Español',
};

/// Explicit UI translations only: never translate titles or content written by users.
class AppStrings {
  const AppStrings(this.locale);
  final Locale locale;
  static const supportedLocales = [
    Locale('fr'),
    Locale('en'),
    Locale('it'),
    Locale('es'),
  ];
  static const delegate = _AppStringsDelegate();
  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings) ??
      const AppStrings(Locale('fr'));
  String text(String source, [Map<String, Object?> values = const {}]) {
    final index = switch (locale.languageCode) {
      'en' => 0,
      'it' => 1,
      'es' => 2,
      _ => -1,
    };
    final translations = uiTranslations[source];
    final translated = index < 0 || translations == null
        ? source
        : translations[index];
    return translated.replaceAllMapped(
      RegExp(r'\{([A-Za-z]+)\}'),
      (m) => values[m[1]]?.toString() ?? m[0]!,
    );
  }
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();
  @override
  bool isSupported(Locale locale) =>
      appLanguages.containsKey(locale.languageCode);
  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture(AppStrings(locale));
  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

extension UiTranslation on String {
  String tr(BuildContext context, [Map<String, Object?> values = const {}]) =>
      AppStrings.of(context).text(this, values);
}

// French source, followed by English, Italian and Spanish. No runtime network calls.
const uiTranslations = <String, List<String>>{
  'Notifications système': [
    'System notifications',
    'Notifiche di sistema',
    'Notificaciones del sistema',
  ],
  'Activer les notifications': [
    'Enable notifications',
    'Attiva notifiche',
    'Activar notificaciones',
  ],
  'Fin des phases Pomodoro': [
    'Pomodoro phase endings',
    'Fine delle fasi Pomodoro',
    'Fin de las fases Pomodoro',
  ],
  'Échéances des tâches': [
    'Task deadlines',
    'Scadenze delle attività',
    'Fechas límite de tareas',
  ],
  'Afficher les titres des tâches': [
    'Show task titles',
    'Mostra titoli delle attività',
    'Mostrar títulos de tareas',
  ],
  'Tester une notification': [
    'Test a notification',
    'Prova una notifica',
    'Probar una notificación',
  ],
  'Notification de test Prinxora.': [
    'Prinxora test notification.',
    'Notifica di prova Prinxora.',
    'Notificación de prueba de Prinxora.',
  ],
  'Session de concentration terminée.': [
    'Focus session complete.',
    'Sessione di concentrazione terminata.',
    'Sesión de concentración terminada.',
  ],
  'Pause courte terminée.': [
    'Short break complete.',
    'Pausa breve terminata.',
    'Pausa corta terminada.',
  ],
  'Pause longue terminée.': [
    'Long break complete.',
    'Pausa lunga terminata.',
    'Pausa larga terminada.',
  ],
  'Une tâche arrive à échéance.': [
    'A task is approaching its deadline.',
    'Un’attività è prossima alla scadenza.',
    'Una tarea se acerca a su fecha límite.',
  ],
  'Assistant': ['Assistant', 'Assistente', 'Asistente'],
  'Configurer l’IA': ['Configure AI', 'Configura IA', 'Configurar IA'],
  'Discussion': ['Chat', 'Conversazione', 'Conversación'],
  'Travail guidé': ['Guided work', 'Lavoro guidato', 'Trabajo guiado'],
  'Contexte partagé : {count}': [
    'Shared context: {count}',
    'Contesto condiviso: {count}',
    'Contexto compartido: {count}',
  ],
  'Envoyer': ['Send', 'Invia', 'Enviar'],
  'Vous': ['You', 'Tu', 'Tú'],
  'Votre message': ['Your message', 'Il tuo messaggio', 'Tu mensaje'],
  'Fournisseur': ['Provider', 'Fornitore', 'Proveedor'],
  'URL de base': ['Base URL', 'URL di base', 'URL base'],
  'Identifiant du modèle': [
    'Model ID',
    'Identificativo modello',
    'Identificador del modelo',
  ],
  'Modèle à choisir': [
    'Choose a model',
    'Scegli un modello',
    'Elige un modelo',
  ],
  'Changer de modèle': ['Switch model', 'Cambia modello', 'Cambiar modelo'],
  'Clé API personnelle': [
    'Personal API key',
    'Chiave API personale',
    'Clave API personal',
  ],
  'Clé enregistrée': ['Key saved', 'Chiave salvata', 'Clave guardada'],
  'Clé à configurer': ['Key required', 'Chiave richiesta', 'Clave pendiente'],
  'Service local': ['Local service', 'Servizio locale', 'Servicio local'],
  'Choisir le contexte partagé': [
    'Choose shared context',
    'Scegli il contesto condiviso',
    'Elegir contexto compartido',
  ],
  'Tout désélectionner': [
    'Deselect all',
    'Deseleziona tutto',
    'Deseleccionar todo',
  ],
  'Effacer la conversation': [
    'Clear conversation',
    'Cancella conversazione',
    'Borrar conversación',
  ],
  'Aucune modification sans votre validation.': [
    'No changes without your approval.',
    'Nessuna modifica senza la tua conferma.',
    'Ningún cambio sin tu aprobación.',
  ],
  'Par quoi commencer ?': [
    'Where shall we start?',
    'Da dove iniziamo?',
    '¿Por dónde empezamos?',
  ],
  'Expliquez votre besoin, sans coller de clé API.': [
    'Describe what you need. Do not paste an API key.',
    'Descrivi cosa ti serve. Non incollare chiavi API.',
    'Explica qué necesitas. No pegues una clave API.',
  ],
  'Relire et modifier': [
    'Review and edit',
    'Rivedi e modifica',
    'Revisar y editar',
  ],
  'Proposition à vérifier': [
    'Proposal to review',
    'Proposta da verificare',
    'Propuesta para revisar',
  ],
  'Valider et enregistrer': [
    'Approve and save',
    'Conferma e salva',
    'Aprobar y guardar',
  ],
  'Refuser': ['Reject', 'Rifiuta', 'Rechazar'],
  'Aucun élément disponible.': [
    'No items available.',
    'Nessun elemento disponibile.',
    'No hay elementos disponibles.',
  ],
  'Enregistrer et tester la connexion': [
    'Save and test connection',
    'Salva e verifica connessione',
    'Guardar y probar conexión',
  ],
  'Enregistrement…': ['Saving…', 'Salvataggio…', 'Guardando…'],
  'Afficher ou masquer la clé': [
    'Show or hide key',
    'Mostra o nascondi chiave',
    'Mostrar u ocultar clave',
  ],
  'Effacer les clés de ce profil': [
    'Delete keys for this profile',
    'Elimina le chiavi di questo profilo',
    'Eliminar las claves de este perfil',
  ],
  'Modèles annoncés par le service': [
    'Models listed by the service',
    'Modelli elencati dal servizio',
    'Modelos anunciados por el servicio',
  ],
  'Copiez un identifiant depuis votre fournisseur.': [
    'Copy a model ID from your provider.',
    'Copia un identificativo dal fornitore.',
    'Copia un identificador de tu proveedor.',
  ],
  'Quels espaces vous seront utiles ?': [
    'Which areas will help you?',
    'Quali aree ti saranno utili?',
    '¿Qué áreas te serán útiles?',
  ],
  'Personnel': ['Personal', 'Personale', 'Personal'],
  'Travail': ['Work', 'Lavoro', 'Trabajo'],
  'Recherche': ['Research', 'Ricerca', 'Investigación'],
  'Études': ['Studies', 'Studi', 'Estudios'],
  'Apprentissage': ['Learning', 'Apprendimento', 'Aprendizaje'],
  'Création': ['Creative work', 'Creazione', 'Creación'],
  'Choisissez un point de départ': [
    'Choose a starting point',
    'Scegli un punto di partenza',
    'Elige un punto de partida',
  ],
  'Autres objectifs ou précisions': [
    'Other goals or details',
    'Altri obiettivi o dettagli',
    'Otros objetivos o detalles',
  ],
  'Des routines à ajouter ?': [
    'Any routines to add?',
    'Vuoi aggiungere delle routine?',
    '¿Quieres añadir rutinas?',
  ],
  'Mieux organiser mes journées': [
    'Organize my days better',
    'Organizzare meglio le mie giornate',
    'Organizar mejor mis días',
  ],
  'Avancer un projet important': [
    'Move an important project forward',
    'Far avanzare un progetto importante',
    'Avanzar en un proyecto importante',
  ],
  'Préparer une publication': [
    'Prepare a publication',
    'Preparare una pubblicazione',
    'Preparar una publicación',
  ],
  'Structurer mes expérimentations': [
    'Organize my experiments',
    'Strutturare i miei esperimenti',
    'Estructurar mis experimentos',
  ],
  'Suivre mes projets professionnels': [
    'Track my work projects',
    'Seguire i miei progetti professionali',
    'Seguir mis proyectos profesionales',
  ],
  'Préparer mes prochaines échéances': [
    'Prepare for upcoming deadlines',
    'Preparare le prossime scadenze',
    'Preparar mis próximas fechas límite',
  ],
  'Apprendre régulièrement': [
    'Learn regularly',
    'Imparare regolarmente',
    'Aprender con regularidad',
  ],
  'Publier un contenu personnel': [
    'Publish personal work',
    'Pubblicare contenuti personali',
    'Publicar contenido personal',
  ],
  'Lire un peu chaque jour': [
    'Read a little every day',
    'Leggere un po’ ogni giorno',
    'Leer un poco cada día',
  ],
  'Pratiquer une langue': [
    'Practice a language',
    'Praticare una lingua',
    'Practicar un idioma',
  ],
  'Faire le point sur ma journée': [
    'Review my day',
    'Fare il punto sulla giornata',
    'Hacer balance del día',
  ],
  'Prendre une pause active': [
    'Take an active break',
    'Fare una pausa attiva',
    'Tomar una pausa activa',
  ],
  'Créneau indicatif, du lundi au vendredi': [
    'Preferred slot, Monday to Friday',
    'Fascia indicativa, dal lunedì al venerdì',
    'Franja orientativa, de lunes a viernes',
  ],
  'Je réglerai mes disponibilités plus tard': [
    'I will set availability later',
    'Imposterò la disponibilità più tardi',
    'Configuraré la disponibilidad más tarde',
  ],
  'Matin : 9 h à 12 h': [
    'Morning: 9 am to noon',
    'Mattina: dalle 9 alle 12',
    'Mañana: de 9 a 12',
  ],
  'Après-midi : 14 h à 17 h': [
    'Afternoon: 2 pm to 5 pm',
    'Pomeriggio: dalle 14 alle 17',
    'Tarde: de 14 a 17',
  ],
  'Soir : 18 h à 21 h': [
    'Evening: 6 pm to 9 pm',
    'Sera: dalle 18 alle 21',
    'Noche: de 18 a 21',
  ],
  'Vue d’ensemble': ['Overview', 'Panoramica', 'Vista general'],
  'Objectifs': ['Goals', 'Obiettivi', 'Objetivos'],
  'Projets': ['Projects', 'Progetti', 'Proyectos'],
  'Tâches': ['Tasks', 'Attività', 'Tareas'],
  'Planning': ['Planner', 'Pianificazione', 'Planificación'],
  'Routines': ['Routines', 'Routine', 'Rutinas'],
  'Concentration': ['Focus', 'Concentrazione', 'Concentración'],
  'Notes & connaissances': [
    'Notes & knowledge',
    'Note e conoscenze',
    'Notas y conocimientos',
  ],
  'Liens entre éléments': ['Connections', 'Collegamenti', 'Conexiones'],
  'Bilans': ['Reviews', 'Bilanci', 'Balances'],
  'Paramètres': ['Settings', 'Impostazioni', 'Ajustes'],
  'Objectif': ['Goal', 'Obiettivo', 'Objetivo'],
  'Projet': ['Project', 'Progetto', 'Proyecto'],
  'Tâche': ['Task', 'Attività', 'Tarea'],
  'Note': ['Note', 'Nota', 'Nota'],
  'Routine': ['Routine', 'Routine', 'Rutina'],
  'Créneau': ['Time slot', 'Fascia oraria', 'Franja horaria'],
  'À faire': ['To do', 'Da fare', 'Por hacer'],
  'En cours': ['In progress', 'In corso', 'En curso'],
  'Terminé': ['Done', 'Completato', 'Completado'],
  'Archivé': ['Archived', 'Archiviato', 'Archivado'],
  'Créer': ['Create', 'Crea', 'Crear'],
  'Modifier': ['Edit', 'Modifica', 'Editar'],
  'Créer · {kind}': ['Create · {kind}', 'Crea · {kind}', 'Crear · {kind}'],
  'Annuler': ['Cancel', 'Annulla', 'Cancelar'],
  'Confirmer': ['Confirm', 'Conferma', 'Confirmar'],
  'Enregistrer': ['Save', 'Salva', 'Guardar'],
  'Appliquer': ['Apply', 'Applica', 'Aplicar'],
  'Fermer': ['Close', 'Chiudi', 'Cerrar'],
  'Retour': ['Back', 'Indietro', 'Volver'],
  'Continuer': ['Continue', 'Continua', 'Continuar'],
  'Tout voir': ['View all', 'Mostra tutto', 'Ver todo'],
  'Archiver': ['Archive', 'Archivia', 'Archivar'],
  'Restaurer': ['Restore', 'Ripristina', 'Restaurar'],
  'Rétablir': ['Restore', 'Ripristina', 'Restaurar'],
  'Sans date': ['No date', 'Senza data', 'Sin fecha'],
  'Aujourd’hui': ['Today', 'Oggi', 'Hoy'],
  'Sans échéance': ['No deadline', 'Senza scadenza', 'Sin fecha límite'],
  'Titre': ['Title', 'Titolo', 'Título'],
  'Statut': ['Status', 'Stato', 'Estado'],
  'Priorité': ['Priority', 'Priorità', 'Prioridad'],
  'Basse': ['Low', 'Bassa', 'Baja'],
  'Normale': ['Normal', 'Normale', 'Normal'],
  'Haute': ['High', 'Alta', 'Alta'],
  'Priorité haute': ['High priority', 'Priorità alta', 'Prioridad alta'],
  'Description et notes': [
    'Description and notes',
    'Descrizione e note',
    'Descripción y notas',
  ],
  'Contenu (texte / Markdown)': [
    'Content (text / Markdown)',
    'Contenuto (testo / Markdown)',
    'Contenido (texto / Markdown)',
  ],
  'Projet lié (facultatif)': [
    'Linked project (optional)',
    'Progetto collegato (facoltativo)',
    'Proyecto vinculado (opcional)',
  ],
  'Objectif lié (facultatif)': [
    'Linked goal (optional)',
    'Obiettivo collegato (facoltativo)',
    'Objetivo vinculado (opcional)',
  ],
  'Aucun projet': ['No project', 'Nessun progetto', 'Sin proyecto'],
  'Aucun objectif': ['No goal', 'Nessun obiettivo', 'Sin objetivo'],
  'Début facultatif': [
    'Optional start',
    'Inizio facoltativo',
    'Inicio opcional',
  ],
  'Fin / échéance': ['End / deadline', 'Fine / scadenza', 'Fin / fecha límite'],
  'Durée estimée (minutes)': [
    'Estimated duration (minutes)',
    'Durata stimata (minuti)',
    'Duración estimada (minutos)',
  ],
  'Éléments liés': [
    'Linked items',
    'Elementi collegati',
    'Elementos vinculados',
  ],
  'Ajoutez un titre.': [
    'Enter a title.',
    'Inserisci un titolo.',
    'Introduce un título.',
  ],
  'La fin doit être après le début.': [
    'The end must be after the start.',
    'La fine deve essere successiva all’inizio.',
    'El final debe ser posterior al inicio.',
  ],
  'Durée entre 1 et 1 440 minutes.': [
    'Duration between 1 and 1,440 minutes.',
    'Durata tra 1 e 1.440 minuti.',
    'Duración entre 1 y 1.440 minutos.',
  ],
  'Archiver cet élément ?': [
    'Archive this item?',
    'Archiviare questo elemento?',
    '¿Archivar este elemento?',
  ],
  'Il sera masqué des vues actives mais conservé dans les archives.': [
    'It will be hidden from active views but kept in the archive.',
    'Sarà nascosto dalle viste attive ma conservato nell’archivio.',
    'Se ocultará de las vistas activas, pero se conservará en el archivo.',
  ],
  'Navigation': ['Navigation', 'Navigazione', 'Navegación'],
  'Changer le thème': [
    'Toggle light / dark',
    'Cambia chiaro / scuro',
    'Cambiar claro / oscuro',
  ],
  'Rechercher (Ctrl+K)': [
    'Search (Ctrl+K)',
    'Cerca (Ctrl+K)',
    'Buscar (Ctrl+K)',
  ],
  'Vos données, ici.': [
    'Your data stays here.',
    'I tuoi dati restano qui.',
    'Tus datos se quedan aquí.',
  ],
  'Faites de la place à vos ambitions.': [
    'Make room for your ambitions.',
    'Fai spazio alle tue ambizioni.',
    'Haz sitio a tus ambiciones.',
  ],
  'Bonjour, {name}.': ['Hello, {name}.', 'Ciao, {name}.', 'Hola, {name}.'],
  'Une vue claire pour choisir la prochaine action. À votre rythme.': [
    'A clear view of your next step. At your own pace.',
    'Una visione chiara della prossima azione. Al tuo ritmo.',
    'Una vista clara de tu próximo paso. A tu ritmo.',
  ],
  'Tâches ouvertes': ['Open tasks', 'Attività aperte', 'Tareas abiertas'],
  'Projets actifs': ['Active projects', 'Progetti attivi', 'Proyectos activos'],
  'Minutes de concentration': [
    'Focus minutes',
    'Minuti di concentrazione',
    'Minutos de concentración',
  ],
  'Vos prochaines actions': [
    'Your next actions',
    'Le tue prossime azioni',
    'Tus próximas acciones',
  ],
  'Qu’allez-vous faire avancer ?': [
    'What will you move forward?',
    'Cosa vuoi far avanzare?',
    '¿Qué quieres hacer avanzar?',
  ],
  'Créez une tâche, avec ou sans projet. Une prochaine action suffit.': [
    'Create a task, with or without a project. One next step is enough.',
    'Crea un’attività, con o senza un progetto. Basta un prossimo passo.',
    'Crea una tarea, con o sin proyecto. Basta con un próximo paso.',
  ],
  'Créer une tâche': ['Create a task', 'Crea un’attività', 'Crear una tarea'],
  'Un temps pour avancer': [
    'Time to move forward',
    'Tempo per avanzare',
    'Tiempo para avanzar',
  ],
  'Une seule chose à la fois. Les pauses comptent aussi.': [
    'One thing at a time. Breaks count too.',
    'Una cosa alla volta. Anche le pause contano.',
    'Una cosa a la vez. Las pausas también cuentan.',
  ],
  'Ouvrir le Pomodoro': ['Open Pomodoro', 'Apri Pomodoro', 'Abrir Pomodoro'],
  'Les projets qui vous portent': [
    'Projects that move you forward',
    'I progetti che ti guidano',
    'Los proyectos que te impulsan',
  ],
  'Votre prochain projet commence ici': [
    'Your next project starts here',
    'Il tuo prossimo progetto inizia qui',
    'Tu próximo proyecto empieza aquí',
  ],
  'Rassemblez les actions qui contribuent à une même ambition.': [
    'Bring together actions that serve one ambition.',
    'Riunisci le azioni che contribuiscono alla stessa ambizione.',
    'Reúne las acciones que contribuyen a una misma ambición.',
  ],
  'Créer un projet': [
    'Create a project',
    'Crea un progetto',
    'Crear un proyecto',
  ],
  'Créer un objectif': [
    'Create a goal',
    'Crea un obiettivo',
    'Crear un objetivo',
  ],
  'Gardez le cap.': [
    'Stay on course.',
    'Mantieni la rotta.',
    'Mantén el rumbo.',
  ],
  'De l’intention à l’action.': [
    'From intention to action.',
    'Dall’intenzione all’azione.',
    'De la intención a la acción.',
  ],
  'Vos ambitions donnent une direction. Vos tâches rendent leur progression visible.':
      [
        'Your ambitions set the direction. Your tasks make progress visible.',
        'Le ambizioni danno una direzione. Le attività rendono visibili i progressi.',
        'Tus ambiciones marcan el rumbo. Tus tareas hacen visible el progreso.',
      ],
  'Un même espace pour vos projets de recherche, de travail et de vie.': [
    'One space for research, work and personal projects.',
    'Uno spazio per ricerca, lavoro e progetti personali.',
    'Un espacio para tus proyectos de investigación, trabajo y vida.',
  ],
  'Commencez simplement. Vous pourrez préciser les détails plus tard.': [
    'Start simply. Add the details later.',
    'Inizia in modo semplice. Aggiungi i dettagli più tardi.',
    'Empieza con algo sencillo. Añade los detalles más adelante.',
  ],
  'Voir les tâches': ['View tasks', 'Mostra attività', 'Ver tareas'],
  'Ajoutez des tâches pour avancer.': [
    'Add tasks to move forward.',
    'Aggiungi attività per avanzare.',
    'Añade tareas para avanzar.',
  ],
  'Calcul : tâches liées terminées / tâches liées.': [
    'Calculation: completed linked tasks / linked tasks.',
    'Calcolo: attività collegate completate / attività collegate.',
    'Cálculo: tareas vinculadas completadas / tareas vinculadas.',
  ],
  'Une prochaine action suffit.': [
    'One next step is enough.',
    'Basta un prossimo passo.',
    'Basta con un próximo paso.',
  ],
  'Liste, Kanban ou chronologie : les mêmes tâches, toujours reliées.': [
    'List, Kanban or timeline: the same connected tasks.',
    'Elenco, Kanban o cronologia: le stesse attività collegate.',
    'Lista, Kanban o cronología: las mismas tareas conectadas.',
  ],
  'Liste': ['List', 'Elenco', 'Lista'],
  'Chronologie': ['Timeline', 'Cronologia', 'Cronología'],
  'Afficher': ['Show', 'Mostra', 'Mostrar'],
  'À faire et en cours': [
    'To do and in progress',
    'Da fare e in corso',
    'Por hacer y en curso',
  ],
  'Terminées': ['Completed', 'Completate', 'Completadas'],
  'Archives': ['Archive', 'Archivio', 'Archivo'],
  'Filtrer les tâches': ['Filter tasks', 'Filtra attività', 'Filtrar tareas'],
  'Aucune tâche dans cette vue': [
    'No tasks in this view',
    'Nessuna attività in questa vista',
    'No hay tareas en esta vista',
  ],
  'Créez une tâche ou modifiez vos filtres.': [
    'Create a task or change your filters.',
    'Crea un’attività o modifica i filtri.',
    'Crea una tarea o cambia los filtros.',
  ],
  'Déposez une tâche ici.': [
    'Drop a task here.',
    'Trascina un’attività qui.',
    'Suelta una tarea aquí.',
  ],
  'Jour': ['Day', 'Giorno', 'Día'],
  'Semaine': ['Week', 'Settimana', 'Semana'],
  'Mois': ['Month', 'Mese', 'Mes'],
  'Du temps pour l’essentiel.': [
    'Time for what matters.',
    'Tempo per ciò che conta.',
    'Tiempo para lo esencial.',
  ],
  'Une échéance n’est pas une réservation de temps. Les créneaux restent distincts des tâches.':
      [
        'A deadline is not a time reservation. Time slots stay separate from tasks.',
        'Una scadenza non è una prenotazione di tempo. Le fasce orarie restano distinte dalle attività.',
        'Una fecha límite no es una reserva de tiempo. Las franjas siguen separadas de las tareas.',
      ],
  'Proposer des créneaux': [
    'Suggest time slots',
    'Suggerisci fasce orarie',
    'Proponer franjas horarias',
  ],
  'Exporter .ics': ['Export .ics', 'Esporta .ics', 'Exportar .ics'],
  'Échéance': ['Deadline', 'Scadenza', 'Fecha límite'],
  'Libre': ['Free', 'Libero', 'Libre'],
  'Ajouter un créneau': [
    'Add a time slot',
    'Aggiungi una fascia oraria',
    'Añadir una franja horaria',
  ],
  'Période précédente': [
    'Previous period',
    'Periodo precedente',
    'Periodo anterior',
  ],
  'Période suivante': [
    'Next period',
    'Periodo successivo',
    'Periodo siguiente',
  ],
  'Proposition de planning': [
    'Suggested schedule',
    'Pianificazione proposta',
    'Planificación propuesta',
  ],
  'Ajouter ces créneaux': [
    'Add these slots',
    'Aggiungi queste fasce',
    'Añadir estas franjas',
  ],
  'Une chose à la fois.': [
    'One thing at a time.',
    'Una cosa alla volta.',
    'Una cosa a la vez.',
  ],
  'Concentrez-vous, puis soufflez. Le suivi du temps reste un choix.': [
    'Focus, then breathe. Time tracking is optional.',
    'Concentrati, poi respira. Il monitoraggio del tempo è facoltativo.',
    'Concéntrate y luego descansa. Registrar el tiempo es opcional.',
  ],
  'Pause courte': ['Short break', 'Pausa breve', 'Pausa corta'],
  'Pause longue': ['Long break', 'Pausa lunga', 'Pausa larga'],
  'Votre temps est protégé.': [
    'This time is yours.',
    'Questo tempo è tuo.',
    'Este tiempo es tuyo.',
  ],
  'Prêt quand vous l’êtes.': [
    'Ready when you are.',
    'Pronto quando vuoi.',
    'Listo cuando tú lo estés.',
  ],
  'Pause': ['Pause', 'Pausa', 'Pausa'],
  'Démarrer': ['Start', 'Avvia', 'Iniciar'],
  'Réinitialiser': ['Reset', 'Reimposta', 'Restablecer'],
  'Durées et cycles': [
    'Durations and cycles',
    'Durate e cicli',
    'Duraciones y ciclos',
  ],
  'Tâche de cette session (facultatif)': [
    'Task for this session (optional)',
    'Attività della sessione (facoltativa)',
    'Tarea de esta sesión (opcional)',
  ],
  'Concentration libre': [
    'Free focus',
    'Concentrazione libera',
    'Concentración libre',
  ],
  'Votre rythme': ['Your rhythm', 'Il tuo ritmo', 'Tu ritmo'],
  'Travail (min)': ['Work (min)', 'Lavoro (min)', 'Trabajo (min)'],
  'Pause courte (min)': [
    'Short break (min)',
    'Pausa breve (min)',
    'Pausa corta (min)',
  ],
  'Pause longue (min)': [
    'Long break (min)',
    'Pausa lunga (min)',
    'Pausa larga (min)',
  ],
  'Cycles avant pause longue': [
    'Cycles before long break',
    'Cicli prima della pausa lunga',
    'Ciclos antes de la pausa larga',
  ],
  'Garder une trace de vos idées.': [
    'Keep track of your ideas.',
    'Conserva le tue idee.',
    'Guarda tus ideas.',
  ],
  'Gardez une trace de vos idées.': [
    'Keep track of your ideas.',
    'Conserva le tue idee.',
    'Guarda tus ideas.',
  ],
  'Notes en texte / Markdown, reliées à vos projets et objectifs.': [
    'Text / Markdown notes linked to your projects and goals.',
    'Note di testo / Markdown collegate a progetti e obiettivi.',
    'Notas de texto / Markdown vinculadas a tus proyectos y objetivos.',
  ],
  'Une idée mérite un endroit où rester': [
    'An idea deserves a place to stay',
    'Un’idea merita un posto dove restare',
    'Una idea merece un lugar donde quedarse',
  ],
  'Exporter en Markdown': [
    'Export Markdown',
    'Esporta Markdown',
    'Exportar Markdown',
  ],
  'La régularité, sans pression.': [
    'Consistency, without pressure.',
    'Costanza, senza pressione.',
    'Constancia, sin presión.',
  ],
  'Un petit rendez-vous avec vous-même': [
    'A small appointment with yourself',
    'Un piccolo appuntamento con te stesso',
    'Una pequeña cita contigo',
  ],
  'Fait aujourd’hui': ['Done today', 'Fatto oggi', 'Hecho hoy'],
  'À votre rythme': ['At your pace', 'Al tuo ritmo', 'A tu ritmo'],
  'Prenez un peu de recul.': [
    'Take a step back.',
    'Fermati a riflettere.',
    'Toma un poco de perspectiva.',
  ],
  'Un état des lieux local, sans score imposé et sans IA.': [
    'A local overview, without imposed scores or AI.',
    'Un riepilogo locale, senza punteggi imposti né IA.',
    'Un resumen local, sin puntuaciones impuestas ni IA.',
  ],
  'Votre activité actuelle': [
    'Your current activity',
    'La tua attività attuale',
    'Tu actividad actual',
  ],
  'Écrire mon bilan': [
    'Write my review',
    'Scrivi il mio bilancio',
    'Escribir mi balance',
  ],
  'Votre espace, vos choix.': [
    'Your space, your choices.',
    'Il tuo spazio, le tue scelte.',
    'Tu espacio, tus decisiones.',
  ],
  'Personnalisation, données et état réel des fonctionnalités.': [
    'Personalization, data and current feature availability.',
    'Personalizzazione, dati e disponibilità attuale delle funzioni.',
    'Personalización, datos y disponibilidad actual de las funciones.',
  ],
  'Configuration et disponibilités': [
    'Setup and availability',
    'Configurazione e disponibilità',
    'Configuración y disponibilidad',
  ],
  'Questionnaire de nouveaux projets': [
    'New project questionnaire',
    'Questionario per nuovi progetti',
    'Cuestionario de nuevos proyectos',
  ],
  'Disponibilités du planning': [
    'Planner availability',
    'Disponibilità della pianificazione',
    'Disponibilidad de la planificación',
  ],
  'Sauvegardes et exports': [
    'Backups and exports',
    'Backup ed esportazioni',
    'Copias de seguridad y exportaciones',
  ],
  'Sauvegarder': ['Back up', 'Crea backup', 'Crear copia de seguridad'],
  'Exporter CSV': ['Export CSV', 'Esporta CSV', 'Exportar CSV'],
  'Exporter calendrier .ics': [
    'Export calendar .ics',
    'Esporta calendario .ics',
    'Exportar calendario .ics',
  ],
  'Aucun élément archivé.': [
    'No archived items.',
    'Nessun elemento archiviato.',
    'No hay elementos archivados.',
  ],
  'Ce qui viendra ensuite': ['Coming next', 'Prossimamente', 'Próximamente'],
  'À venir': ['Planned', 'Previsto', 'Previsto'],
  'Cinq palettes, votre ambiance': [
    'Five palettes, your atmosphere',
    'Cinque palette, la tua atmosfera',
    'Cinco paletas, tu ambiente',
  ],
  'Luminosité, indépendante de la palette': [
    'Brightness, independent of the palette',
    'Luminosità, indipendente dalla palette',
    'Luminosidad, independiente de la paleta',
  ],
  'Suivre le système': [
    'Follow system',
    'Segui il sistema',
    'Seguir el sistema',
  ],
  'Clair': ['Light', 'Chiaro', 'Claro'],
  'Sombre': ['Dark', 'Scuro', 'Oscuro'],
  'Personnaliser l’accent': [
    'Customize accent',
    'Personalizza l’accento',
    'Personalizar acento',
  ],
  'Réinitialiser l’apparence': [
    'Reset appearance',
    'Reimposta aspetto',
    'Restablecer apariencia',
  ],
  'Couleur d’accent': ['Accent color', 'Colore d’accento', 'Color de acento'],
  'Code hexadécimal': [
    'Hex color code',
    'Codice colore esadecimale',
    'Código de color hexadecimal',
  ],
  'Sons du Pomodoro': [
    'Pomodoro sounds',
    'Suoni del Pomodoro',
    'Sonidos del Pomodoro',
  ],
  'Activer les sons de fin de phase': [
    'Enable end-of-phase sounds',
    'Attiva i suoni di fine fase',
    'Activar sonidos al finalizar la fase',
  ],
  'Sons autorisés pour ce profil': [
    'Sounds enabled for this profile',
    'Suoni attivi per questo profilo',
    'Sonidos activados para este perfil',
  ],
  'Mode silencieux': ['Silent mode', 'Modalità silenziosa', 'Modo silencioso'],
  'Sonnerie': ['Sound', 'Suoneria', 'Sonido'],
  'Carillon': ['Chime', 'Carillon', 'Campanilla'],
  'Boisé': ['Wood', 'Legno', 'Madera'],
  'Cristal': ['Crystal', 'Cristallo', 'Cristal'],
  'Tester le son': ['Test sound', 'Prova il suono', 'Probar sonido'],
  'Lecture…': ['Playing…', 'Riproduzione…', 'Reproduciendo…'],
  'Langue de l’application': [
    'App language',
    'Lingua dell’applicazione',
    'Idioma de la aplicación',
  ],
  'La langue est enregistrée pour ce profil. Vos titres et notes ne sont pas traduits.':
      [
        'The language is saved for this profile. Your titles and notes are not translated.',
        'La lingua viene salvata per questo profilo. I tuoi titoli e le tue note non vengono tradotti.',
        'El idioma se guarda para este perfil. Tus títulos y notas no se traducen.',
      ],
  'Retrouver une idée, un projet, une action': [
    'Find an idea, project or action',
    'Trova un’idea, un progetto o un’azione',
    'Encontrar una idea, un proyecto o una acción',
  ],
  'Rechercher dans les titres et les textes': [
    'Search titles and text',
    'Cerca nei titoli e nei testi',
    'Buscar en títulos y textos',
  ],
  'Aucun résultat.': ['No results.', 'Nessun risultato.', 'Sin resultados.'],
  'Un espace qui part de vous.': [
    'A space that starts with you.',
    'Uno spazio che parte da te.',
    'Un espacio que empieza contigo.',
  ],
  'Transformons vos idées en actions.': [
    'Turn your ideas into actions.',
    'Trasforma le idee in azioni.',
    'Convierte tus ideas en acciones.',
  ],
  'Vérifiez votre point de départ.': [
    'Review your starting point.',
    'Controlla il punto di partenza.',
    'Revisa tu punto de partida.',
  ],
  'Quelques réponses suffisent. Tout est facultatif et reste sur cet appareil.':
      [
        'A few answers are enough. Everything is optional and stays on this device.',
        'Bastano poche risposte. Tutto è facoltativo e resta su questo dispositivo.',
        'Bastan unas respuestas. Todo es opcional y permanece en este dispositivo.',
      ],
  'Un élément par ligne. Aucune date ne sera inventée.': [
    'One item per line. No dates will be invented.',
    'Un elemento per riga. Nessuna data verrà inventata.',
    'Un elemento por línea. No se inventarán fechas.',
  ],
  'Rien n’est créé avant votre validation. Revenez en arrière pour corriger.': [
    'Nothing is created before your approval. Go back to make changes.',
    'Nulla viene creato senza la tua conferma. Torna indietro per correggere.',
    'No se crea nada sin tu aprobación. Vuelve atrás para corregir.',
  ],
  'Comment vous appeler ?': [
    'What should we call you?',
    'Come ti chiami?',
    '¿Cómo te llamas?',
  ],
  'Votre prénom ou votre pseudonyme': [
    'Your first name or nickname',
    'Il tuo nome o soprannome',
    'Tu nombre o apodo',
  ],
  'Votre situation, vos ambitions et vos disponibilités': [
    'Your situation, ambitions and availability',
    'La tua situazione, le ambizioni e la disponibilità',
    'Tu situación, ambiciones y disponibilidad',
  ],
  'Quels résultats souhaitez-vous atteindre ?': [
    'What would you like to achieve?',
    'Quali risultati vuoi raggiungere?',
    '¿Qué resultados quieres alcanzar?',
  ],
  'Un objectif par ligne': [
    'One goal per line',
    'Un obiettivo per riga',
    'Un objetivo por línea',
  ],
  'Quels projets occupent votre attention ?': [
    'Which projects are on your mind?',
    'Quali progetti hai in mente?',
    '¿Qué proyectos tienes en mente?',
  ],
  'Un projet par ligne': [
    'One project per line',
    'Un progetto per riga',
    'Un proyecto por línea',
  ],
  'Quelles sont les prochaines actions concrètes ?': [
    'What are your next concrete actions?',
    'Quali sono le prossime azioni concrete?',
    '¿Cuáles son tus próximas acciones concretas?',
  ],
  'Une tâche par ligne': [
    'One task per line',
    'Un’attività per riga',
    'Una tarea por línea',
  ],
  'Créer mon espace': [
    'Create my workspace',
    'Crea il mio spazio',
    'Crear mi espacio',
  ],
  'Configurer plus tard': [
    'Set up later',
    'Configura più tardi',
    'Configurar más tarde',
  ],
  'Local · sans compte': [
    'Local · no account',
    'Locale · senza account',
    'Local · sin cuenta',
  ],
  'Vos profils locaux': [
    'Your local profiles',
    'I tuoi profili locali',
    'Tus perfiles locales',
  ],
  'Profil actif': ['Active profile', 'Profilo attivo', 'Perfil activo'],
  'Données séparées': ['Separate data', 'Dati separati', 'Datos separados'],
  'Créer un profil': ['Create a profile', 'Crea un profilo', 'Crear un perfil'],
  'Personnaliser ce profil': [
    'Customize this profile',
    'Personalizza questo profilo',
    'Personalizar este perfil',
  ],
  'Nom du profil': ['Profile name', 'Nome del profilo', 'Nombre del perfil'],
  'Couleur du profil': [
    'Profile color',
    'Colore del profilo',
    'Color del perfil',
  ],
  'Nom, avatar et couleur': [
    'Name, avatar and color',
    'Nome, avatar e colore',
    'Nombre, avatar y color',
  ],
  'Archiver le profil': [
    'Archive profile',
    'Archivia profilo',
    'Archivar perfil',
  ],
  'Voir les profils archivés': [
    'Show archived profiles',
    'Mostra profili archiviati',
    'Mostrar perfiles archivados',
  ],
  'Masquer les profils archivés': [
    'Hide archived profiles',
    'Nascondi profili archiviati',
    'Ocultar perfiles archivados',
  ],
  'Choisissez un nom.': [
    'Choose a name.',
    'Scegli un nome.',
    'Elige un nombre.',
  ],
};
