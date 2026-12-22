/// Sugerencia predefinida de hábito vinculada a una categoría canónica (RF-04).
class HabitSuggestion {
  final String titulo;
  final String descripcion;
  final String categoria;
  final List<int> diasSemana;

  const HabitSuggestion({
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.diasSemana,
  });
}

/// Diccionario de textos localizado en Español, English, Português y Français.
class AppStrings {
  final String codigo;

  const AppStrings._(this.codigo);

  static const List<String> idiomasSoportados = ['es', 'en', 'pt', 'fr'];

  static const Map<String, String> nombresIdiomas = {
    'es': 'Español',
    'en': 'English',
    'pt': 'Português',
    'fr': 'Français',
  };

  factory AppStrings.of(String codigo) {
    switch (codigo) {
      case 'en':
        return const AppStrings._('en');
      case 'pt':
        return const AppStrings._('pt');
      case 'fr':
        return const AppStrings._('fr');
      case 'es':
      default:
        return const AppStrings._('es');
    }
  }

  String _pick(String es, String en, String pt, String fr) {
    switch (codigo) {
      case 'en':
        return en;
      case 'pt':
        return pt;
      case 'fr':
        return fr;
      case 'es':
      default:
        return es;
    }
  }

  // General & Navegación
  String get appTitle => _pick(
        'Hábitos Saludables',
        'Healthy Habits',
        'Hábitos Saudáveis',
        'Habitudes Saines',
      );
  String get appSubtitle => _pick(
        'Cultiva tu bienestar día a día',
        'Grow your wellbeing day by day',
        'Cultive seu bem-estar dia a dia',
        'Cultivez votre bien-être jour après jour',
      );
  String get navInicio => _pick('Inicio', 'Home', 'Início', 'Accueil');
  String get navEstadisticas =>
      _pick('Estadísticas', 'Stats', 'Estatísticas', 'Statistiques');
  String get navPerfil => _pick('Perfil', 'Profile', 'Perfil', 'Profil');
  String get navRailBrand => _pick('Hábitos', 'Habits', 'Hábitos', 'Habitudes');
  String get modoSincronizado => _pick(
        'Modo sincronizado',
        'Synced mode',
        'Modo sincronizado',
        'Mode synchronisé',
      );
  String get nuevoHabito =>
      _pick('Nuevo hábito', 'New habit', 'Novo hábito', 'Nouvelle habitude');
  String get cancelar => _pick('Cancelar', 'Cancel', 'Cancelar', 'Annuler');
  String get cerrar => _pick('Cerrar', 'Close', 'Fechar', 'Fermer');
  String get guardar => _pick('Guardar', 'Save', 'Salvar', 'Enregistrer');
  String get aceptar => _pick('Aceptar', 'Accept', 'Aceitar', 'Accepter');
  String get entendido =>
      _pick('Entendido', 'Got it', 'Entendido', 'Compris');
  String get usuarioPorDefecto =>
      _pick('Usuario', 'User', 'Usuário', 'Utilisateur');

  // Bienvenida animada
  String get tocaParaContinuar => _pick(
        'Toca para continuar',
        'Tap to continue',
        'Toque para continuar',
        'Appuyez pour continuer',
      );

  // AuthScreen
  String get iniciarSesion =>
      _pick('Iniciar Sesión', 'Sign In', 'Entrar', 'Se connecter');
  String get registrarse =>
      _pick('Registrarse', 'Sign Up', 'Cadastrar', 'S\'inscrire');
  String get crearCuenta =>
      _pick('Crear cuenta', 'Create account', 'Criar conta', 'Créer un compte');
  String get nombreCompleto =>
      _pick('Nombre completo', 'Full name', 'Nome completo', 'Nom complet');
  String get correoElectronico => _pick(
        'Correo electrónico',
        'Email address',
        'E-mail',
        'Adresse e-mail',
      );
  String get contrasena =>
      _pick('Contraseña', 'Password', 'Senha', 'Mot de passe');
  String get confirmarContrasena => _pick(
        'Confirmar contraseña',
        'Confirm password',
        'Confirmar senha',
        'Confirmer le mot de passe',
      );
  String get reglaContrasena => _pick(
        'Mínimo 6 caracteres, al menos 1 letra y 1 número.',
        'At least 6 characters, 1 letter and 1 number.',
        'Mínimo 6 caracteres, pelo menos 1 letra e 1 número.',
        'Au moins 6 caractères, 1 lettre et 1 chiffre.',
      );
  String get aceptoLos => _pick('Acepto los ', 'I accept the ', 'Aceito os ', 'J\'accepte les ');
  String get terminosYCondiciones => _pick(
        'Términos y Condiciones',
        'Terms & Conditions',
        'Termos e Condições',
        'Conditions Générales',
      );
  String get debesAceptarTerminos => _pick(
        'Debes aceptar los Términos y Condiciones para registrarte.',
        'You must accept the Terms & Conditions to sign up.',
        'Você deve aceitar os Termos e Condições para se cadastrar.',
        'Vous devez accepter les Conditions Générales pour vous inscrire.',
      );
  String get olvidasteContrasena => _pick(
        '¿Olvidaste tu contraseña?',
        'Forgot your password?',
        'Esqueceu sua senha?',
        'Mot de passe oublié ?',
      );
  String get recuperarContrasena => _pick(
        'Recuperar contraseña',
        'Reset password',
        'Recuperar senha',
        'Réinitialiser le mot de passe',
      );
  String get recuperarDescripcion => _pick(
        'Ingresa tu correo registrado para recibir el enlace de restablecimiento.',
        'Enter your registered email to receive a reset link.',
        'Digite seu e-mail cadastrado para receber o link de redefinição.',
        'Entrez votre e-mail enregistré pour recevoir le lien de réinitialisation.',
      );
  String get enviarCorreo =>
      _pick('Enviar correo', 'Send email', 'Enviar e-mail', 'Envoyer');
  String get correoEnviadoMsg => _pick(
        'Si el correo existe, recibirás un enlace para restablecer tu contraseña. Si no lo ves en Recibidos, revisa Spam o Correo no deseado.',
        'If the email exists, you will receive a password reset link. If you don\'t see it in your inbox, check Spam or Junk.',
        'Se o e-mail existir, você receberá um link para redefinir sua senha. Se não aparecer na caixa de entrada, verifique Spam ou Lixo eletrônico.',
        'Si l\'e-mail existe, vous recevrez un lien de réinitialisation. S\'il n\'apparaît pas dans votre boîte de réception, vérifiez les spams.',
      );
  String get correoEnviadoBadge => _pick(
        'CORREO ENVIADO',
        'EMAIL SENT',
        'E-MAIL ENVIADO',
        'E-MAIL ENVOYÉ',
      );
  String get correoEnviadoTitulo => _pick(
        'Revisa tu bandeja',
        'Check your inbox',
        'Verifique sua caixa',
        'Vérifiez vos e-mails',
      );
  String get toastListoBadge =>
      _pick('LISTO', 'DONE', 'PRONTO', 'TERMINÉ');
  String get toastArchivadoBadge =>
      _pick('ARCHIVADO', 'ARCHIVED', 'ARQUIVADO', 'ARCHIVÉ');
  String get toastPerfilBadge =>
      _pick('PERFIL', 'PROFILE', 'PERFIL', 'PROFIL');
  String get toastErrorBadge =>
      _pick('AVISO', 'NOTICE', 'AVISO', 'AVIS');
  String get toastErrorTitulo => _pick(
        'No se pudo completar',
        'Could not complete',
        'Não foi possível concluir',
        'Action impossible',
      );
  String get accesoSeguroFirebase => _pick(
        'Acceso seguro con Firebase Auth',
        'Secure access with Firebase Auth',
        'Acesso seguro com Firebase Auth',
        'Accès sécurisé avec Firebase Auth',
      );
  String get seguridadDebil =>
      _pick('Seguridad: Débil', 'Strength: Weak', 'Força: Fraca', 'Force : Faible');
  String get seguridadMedia =>
      _pick('Seguridad: Media', 'Strength: Medium', 'Força: Média', 'Force : Moyenne');
  String get seguridadFuerte =>
      _pick('Seguridad: Fuerte', 'Strength: Strong', 'Força: Forte', 'Force : Forte');

  // Validaciones Auth/Perfil
  String get errNombreVacio => _pick(
        'Ingresa tu nombre completo.',
        'Enter your full name.',
        'Digite seu nome completo.',
        'Entrez votre nom complet.',
      );
  String get errNombreCorto => _pick(
        'El nombre debe tener al menos 3 caracteres.',
        'Name must be at least 3 characters.',
        'O nome deve ter pelo menos 3 caracteres.',
        'Le nom doit comporter au moins 3 caractères.',
      );
  String get errNombreCaracteres => _pick(
        'El nombre solo puede contener letras y espacios.',
        'Name can only contain letters and spaces.',
        'O nome só pode conter letras e espaços.',
        'Le nom ne peut contenir que des lettres et des espaces.',
      );
  String get errEmailVacio => _pick(
        'Ingresa tu correo electrónico.',
        'Enter your email address.',
        'Digite seu e-mail.',
        'Entrez votre adresse e-mail.',
      );
  String get errEmailInvalido => _pick(
        'El formato del correo no es válido.',
        'Email format is not valid.',
        'O formato do e-mail não é válido.',
        'Le format de l\'e-mail n\'est pas valide.',
      );
  String get errPasswordVacio => _pick(
        'Ingresa tu contraseña.',
        'Enter your password.',
        'Digite sua senha.',
        'Entrez votre mot de passe.',
      );
  String get errPasswordEspacios => _pick(
        'La contraseña no puede contener espacios.',
        'Password cannot contain spaces.',
        'A senha não pode conter espaços.',
        'Le mot de passe ne peut pas contenir d\'espaces.',
      );
  String get errPasswordCorto => _pick(
        'La contraseña debe tener al menos 6 caracteres.',
        'Password must be at least 6 characters.',
        'A senha deve ter pelo menos 6 caracteres.',
        'Le mot de passe doit contenir au moins 6 caractères.',
      );
  String get errPasswordLetraNumero => _pick(
        'Debe incluir al menos una letra y un número.',
        'Must include at least one letter and one number.',
        'Deve incluir pelo menos uma letra e um número.',
        'Doit inclure au moins une lettre et un chiffre.',
      );
  String get errConfirmarVacio => _pick(
        'Confirma tu contraseña.',
        'Confirm your password.',
        'Confirme sua senha.',
        'Confirmez votre mot de passe.',
      );
  String get errPasswordsNoCoinciden => _pick(
        'Las contraseñas no coinciden.',
        'Passwords do not match.',
        'As senhas não coincidem.',
        'Les mots de passe ne correspondent pas.',
      );

  // HomeScreen
  String saludoHora(int hora) {
    if (hora < 12) {
      return _pick('Buenos días', 'Good morning', 'Bom dia', 'Bonjour');
    }
    if (hora < 18) {
      return _pick('Buenas tardes', 'Good afternoon', 'Boa tarde', 'Bon après-midi');
    }
    return _pick('Buenas noches', 'Good evening', 'Boa noite', 'Bonsoir');
  }

  String holaUsuario(String nombre) => _pick(
        'Hola, $nombre',
        'Hello, $nombre',
        'Olá, $nombre',
        'Bonjour, $nombre',
      );

  List<String> get diasSemanaCompletos {
    switch (codigo) {
      case 'en':
        return ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
      case 'pt':
        return ['Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira', 'Sexta-feira', 'Sábado', 'Domingo'];
      case 'fr':
        return ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
      case 'es':
      default:
        return ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    }
  }

  List<String> get mesesCompletos {
    switch (codigo) {
      case 'en':
        return ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
      case 'pt':
        return ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];
      case 'fr':
        return ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];
      case 'es':
      default:
        return ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
    }
  }

  String formatearFechaHoy(DateTime ahora) {
    final dia = diasSemanaCompletos[ahora.weekday - 1];
    final mes = mesesCompletos[ahora.month - 1];
    if (codigo == 'en') {
      return '$dia, $mes ${ahora.day}';
    }
    if (codigo == 'fr') {
      return '$dia ${ahora.day} $mes';
    }
    return '$dia, ${ahora.day} de $mes';
  }

  String get filtroHoy => _pick('Hoy', 'Today', 'Hoje', 'Aujourd\'hui');
  String get filtroTodos => _pick('Todos', 'All', 'Todos', 'Tous');
  String get vacioHoy => _pick(
        'No tienes hábitos programados para hoy',
        'No habits scheduled for today',
        'Você não tem hábitos programados para hoje',
        'Aucune habitude prévue pour aujourd\'hui',
      );
  String get vacioTodos => _pick(
        'Aún no tienes hábitos activos',
        'You don\'t have active habits yet',
        'Você ainda não tem hábitos ativos',
        'Vous n\'avez pas encore d\'habitudes actives',
      );
  String get vacioSubtitulo => _pick(
        'Usa el botón + o empieza ahora mismo con un nuevo hábito saludable.',
        'Use the + button or start right now with a new healthy habit.',
        'Use o botão + ou comece agora mesmo com um novo hábito saudável.',
        'Utilisez le bouton + ou commencez dès maintenant avec une nouvelle habitude.',
      );
  String get crearPrimerHabito => _pick(
        'Crear mi primer hábito',
        'Create my first habit',
        'Criar meu primeiro hábito',
        'Créer ma première habitude',
      );
  String get confirmarArchivarTitulo => _pick(
        '¿Archivar hábito?',
        'Archive habit?',
        'Arquivar hábito?',
        'Archiver l\'habitude ?',
      );
  String confirmarArchivarContenido(String titulo) => _pick(
        'El hábito "$titulo" desaparecerá de tu lista diaria, pero su historial de cumplimiento se conservará en tus estadísticas.',
        'The habit "$titulo" will leave your daily list, while its completion history stays in your stats.',
        'O hábito "$titulo" sairá da sua lista diária, mas seu histórico permanecerá nas estatísticas.',
        'L\'habitude "$titulo" quittera votre liste quotidienne, mais son historique sera conservé dans vos statistiques.',
      );
  String get archivar => _pick('Archivar', 'Archive', 'Arquivar', 'Archiver');
  String get habitoArchivado =>
      _pick('Hábito archivado.', 'Habit archived.', 'Hábito arquivado.', 'Habitude archivée.');
  String get errorArchivar => _pick(
        'No se pudo archivar el hábito.',
        'Could not archive the habit.',
        'Não foi possível arquivar o hábito.',
        'Impossible d\'archiver l\'habitude.',
      );

  // ProgressSummaryCard
  String get progresoDeHoy =>
      _pick('Progreso de hoy', 'Today\'s progress', 'Progresso de hoje', 'Progrès du jour');
  String get completoBadge =>
      _pick('¡Completo!', 'Complete!', 'Concluído!', 'Terminé !');
  String conteoHabitosHoy(int completados, int total) => _pick(
        '$completados de $total hábitos',
        '$completados of $total habits',
        '$completados de $total hábitos',
        '$completados sur $total habitudes',
      );
  String pendientesTexto(int pendientes) => _pick(
        '$pendientes pendiente${pendientes == 1 ? '' : 's'}',
        '$pendientes pending',
        '$pendientes pendente${pendientes == 1 ? '' : 's'}',
        '$pendientes en attente',
      );
  String mensajeProgreso(int total, int pendientes, bool completo) {
    if (total == 0) {
      return _pick(
        'Crea o programa un hábito para comenzar tu día.',
        'Create or schedule a habit to start your day.',
        'Crie ou agende um hábito para começar seu dia.',
        'Créez ou planifiez une habitude pour démarrer votre journée.',
      );
    }
    if (completo) {
      return _pick(
        '¡Día perfecto! Completaste todos tus hábitos programados.',
        'Perfect day! You completed all your scheduled habits.',
        'Dia perfeito! Você concluiu todos os seus hábitos programados.',
        'Journée parfaite ! Vous avez accompli toutes vos habitudes prévues.',
      );
    }
    if (pendientes == 1) {
      return _pick(
        '¡Casi listo! Solo falta 1 hábito para completar tu día.',
        'Almost done! Just 1 habit left to complete your day.',
        'Quase lá! Falta só 1 hábito para concluir seu dia.',
        'Presque fini ! Plus qu\'1 habitude pour compléter votre journée.',
      );
    }
    return _pick(
      'Avanza paso a paso: te quedan $pendientes hábitos hoy.',
      'Step by step: $pendientes habits left today.',
      'Passo a passo: restam $pendientes hábitos hoje.',
      'Pas à pas : il reste $pendientes habitudes aujourd\'hui.',
    );
  }

  // HabitCard & Categorías
  String get completadoBadge =>
      _pick('Completado', 'Completed', 'Concluído', 'Accompli');
  String get noTocaHoy =>
      _pick('No toca hoy', 'Not today', 'Não hoje', 'Pas aujourd\'hui');
  String get marcarHabitoTooltip =>
      _pick('Marcar hábito', 'Check habit', 'Marcar hábito', 'Valider l\'habitude');
  String get desmarcarHabitoTooltip => _pick(
        'Desmarcar hábito',
        'Uncheck habit',
        'Desmarcar hábito',
        'Décocher l\'habitude',
      );
  String get opcionesHabitoTooltip => _pick(
        'Opciones del hábito',
        'Habit options',
        'Opções do hábito',
        'Options de l\'habitude',
      );
  String get editar => _pick('Editar', 'Edit', 'Editar', 'Modifier');
  String etiquetaRacha(int racha) {
    if (codigo == 'en') return '$racha ${racha == 1 ? 'day' : 'days'}';
    if (codigo == 'pt') return '$racha ${racha == 1 ? 'dia' : 'dias'}';
    if (codigo == 'fr') return '$racha ${racha == 1 ? 'jour' : 'jours'}';
    return '$racha ${racha == 1 ? 'día' : 'días'}';
  }

  String get todosLosDias => _pick(
        'Todos los días',
        'Every day',
        'Todos os dias',
        'Tous les jours',
      );

  List<String> get letrasDias {
    switch (codigo) {
      case 'en':
        return ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      case 'pt':
        return ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
      case 'fr':
        return ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
      case 'es':
      default:
        return ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    }
  }

  String traducirCategoria(String canonica) {
    switch (canonica) {
      case 'Hidratación':
        return _pick('Hidratación', 'Hydration', 'Hidratação', 'Hydratation');
      case 'Ejercicio':
        return _pick('Ejercicio', 'Exercise', 'Exercício', 'Exercice');
      case 'Alimentación':
        return _pick('Alimentación', 'Nutrition', 'Alimentação', 'Alimentation');
      case 'Sueño':
        return _pick('Sueño', 'Sleep', 'Sono', 'Sommeil');
      case 'Bienestar Mental':
        return _pick(
          'Bienestar Mental',
          'Mental Wellness',
          'Bem-estar Mental',
          'Bien-être Mental',
        );
      case 'Otro':
        return _pick('Otro', 'Other', 'Outro', 'Autre');
      default:
        return canonica;
    }
  }

  // HabitFormScreen + Sugerencias rápidas
  String get nuevoHabitoTitulo =>
      _pick('Nuevo Hábito', 'New Habit', 'Novo Hábito', 'Nouvelle Habitude');
  String get editarHabitoTitulo =>
      _pick('Editar Hábito', 'Edit Habit', 'Editar Hábito', 'Modifier l\'Habitude');
  String get cultivaBienestar => _pick(
        'Cultiva tu bienestar',
        'Cultivate your wellbeing',
        'Cultive seu bem-estar',
        'Cultivez votre bien-être',
      );
  String get cultivaSubtitulo => _pick(
        'Cada pequeño ritual florece con paciencia y constancia.',
        'Every small ritual flourishes with patience and consistency.',
        'Cada pequeno ritual floresce com paciência e constância.',
        'Chaque petit rituel s\'épanouit avec patience et constance.',
      );
  String get sugerenciasRapidasTitulo => _pick(
        'Sugerencias rápidas',
        'Quick suggestions',
        'Sugestões rápidas',
        'Suggestions rapides',
      );
  String get sugerenciasRapidasSubtitulo => _pick(
        'Toca una idea para rellenar el formulario al instante',
        'Tap an idea to fill out the form instantly',
        'Toque em uma ideia para preencher o formulário na hora',
        'Appuyez sur une idée pour remplir le formulaire instantanément',
      );
  String get tituloHabitoLabel => _pick(
        'Título del hábito',
        'Habit title',
        'Título do hábito',
        'Titre de l\'habitude',
      );
  String get tituloHabitoHint => _pick(
        'Ej. Tomar 2L de agua fresca',
        'e.g. Drink 2L of fresh water',
        'Ex. Beber 2L de água',
        'Ex. Boire 2L d\'eau fraîche',
      );
  String get descripcionOpcionalLabel => _pick(
        'Descripción (opcional)',
        'Description (optional)',
        'Descrição (opcional)',
        'Description (facultatif)',
      );
  String get descripcionOpcionalHint => _pick(
        'Detalles o meta diaria...',
        'Details or daily goal...',
        'Detalhes ou meta diária...',
        'Détails ou objectif quotidien...',
      );
  String get categoriaLabel =>
      _pick('Categoría', 'Category', 'Categoria', 'Catégorie');
  String get frecuenciaSemanal => _pick(
        'Frecuencia semanal',
        'Weekly frequency',
        'Frequência semanal',
        'Fréquence hebdomadaire',
      );
  String diasSeleccionadosTexto(int total) {
    if (codigo == 'en') {
      return '$total ${total == 1 ? 'day' : 'days'} selected per week';
    }
    if (codigo == 'pt') {
      return '$total ${total == 1 ? 'dia selecionado' : 'dias selecionados'} por semana';
    }
    if (codigo == 'fr') {
      return '$total ${total == 1 ? 'jour sélectionné' : 'jours sélectionnés'} par semaine';
    }
    return '$total ${total == 1 ? 'día seleccionado' : 'días seleccionados'} por semana';
  }

  String get errDiasVacio => _pick(
        'Debes seleccionar al menos un día de la semana.',
        'You must select at least one day of the week.',
        'Você deve selecionar pelo menos um dia da semana.',
        'Vous devez sélectionner au moins un jour de la semaine.',
      );
  String get errTituloObligatorio => _pick(
        'El título del hábito es obligatorio.',
        'Habit title is required.',
        'O título do hábito é obrigatório.',
        'Le titre de l\'habitude est obligatoire.',
      );
  String get errTituloCorto => _pick(
        'El título debe tener al menos 3 caracteres.',
        'Title must be at least 3 characters.',
        'O título deve ter pelo menos 3 caracteres.',
        'Le titre doit contenir au moins 3 caractères.',
      );
  String get errTituloDuplicado => _pick(
        'Ya tienes un hábito activo con ese título.',
        'You already have an active habit with that title.',
        'Você já tem um hábito ativo com esse título.',
        'Vous avez déjà une habitude active avec ce titre.',
      );
  String get recordatorioDiario => _pick(
        'Recordatorio diario',
        'Daily reminder',
        'Lembrete diário',
        'Rappel quotidien',
      );
  String get recordatorioSubtitulo => _pick(
        'Hora preferida de aviso en días programados',
        'Preferred alert time on scheduled days',
        'Horário preferido de aviso nos dias programados',
        'Heure de rappel préférée les jours prévus',
      );
  String get horaPreferida =>
      _pick('Hora preferida:', 'Preferred time:', 'Horário preferido:', 'Heure préférée :');
  String get seleccionarHora => _pick(
        'Seleccionar hora',
        'Select time',
        'Selecionar hora',
        'Choisir l\'heure',
      );
  String get horaLabel => _pick('Hora', 'Hour', 'Hora', 'Heure');
  String get minutoLabel => _pick('Minuto', 'Minute', 'Minuto', 'Minute');
  String get probarAviso =>
      _pick('Probar aviso', 'Test alert', 'Testar aviso', 'Tester l\'alerte');
  String get avisoEnviado => _pick(
        'Aviso de prueba enviado.',
        'Test alert sent.',
        'Aviso de teste enviado.',
        'Alerte de test envoyée.',
      );
  String horaDeTuHabito(String titulo) => _pick(
        '⏰ ¡Es hora de tu hábito: $titulo!',
        '⏰ Time for your habit: $titulo!',
        '⏰ Hora do seu hábito: $titulo!',
        '⏰ C\'est l\'heure de votre habitude : $titulo !',
      );
  String recordatorioActivoInfo(String hora) => _pick(
        'Se notificará en los días seleccionados a las $hora.',
        'Will notify on selected days at $hora.',
        'Notificará nos dias selecionados às $hora.',
        'Notifiera les jours sélectionnés à $hora.',
      );
  String get recordatorioBadge =>
      _pick('RECORDATORIO', 'REMINDER', 'LEMBRETE', 'RAPPEL');
  String get recordatorioTarjetaSub => _pick(
        '¡Es hora de cumplir este hábito saludable!',
        'Time to complete this healthy habit!',
        'Hora de cumprir este hábito saudável!',
        'Il est temps d\'accomplir cette habitude !',
      );
  String get guardarCambios =>
      _pick('Guardar Cambios', 'Save Changes', 'Salvar Alterações', 'Enregistrer');
  String get guardarHabito =>
      _pick('Guardar Hábito', 'Save Habit', 'Salvar Hábito', 'Créer l\'habitude');
  String get habitoActualizado => _pick(
        'Hábito actualizado correctamente.',
        'Habit updated successfully.',
        'Hábito atualizado com sucesso.',
        'Habitude mise à jour avec succès.',
      );
  String get habitoCreado => _pick(
        'Hábito creado correctamente.',
        'Habit created successfully.',
        'Hábito criado com sucesso.',
        'Habitude créée avec succès.',
      );
  String get errGuardarHabito => _pick(
        'No se pudo guardar el hábito.',
        'Could not save the habit.',
        'Não foi possível salvar o hábito.',
        'Impossible d\'enregistrer l\'habitude.',
      );

  List<HabitSuggestion> get sugerenciasHabitos => [
        HabitSuggestion(
          titulo: _pick(
            'Tomar 2L de agua',
            'Drink 2L of water',
            'Beber 2L de água',
            'Boire 2L d\'eau',
          ),
          descripcion: _pick(
            '8 vasos distribuidos durante el día',
            '8 glasses spaced throughout the day',
            '8 copos ao longo do dia',
            '8 verres répartis dans la journée',
          ),
          categoria: 'Hidratación',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Vaso de agua al despertar',
            'Glass of water on waking',
            'Copo de água ao acordar',
            'Verre d\'eau au réveil',
          ),
          descripcion: _pick(
            'Activar el cuerpo antes del desayuno',
            'Hydrate right before breakfast',
            'Ativar o corpo antes do café',
            'S\'hydrater avant le petit-déjeuner',
          ),
          categoria: 'Hidratación',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Caminar 30 minutos',
            'Walk 30 minutes',
            'Caminhar 30 minutos',
            'Marcher 30 minutes',
          ),
          descripcion: _pick(
            'Paseo a ritmo constante al aire libre',
            'Steady outdoor walk',
            'Caminhada em ritmo constante',
            'Marche à rythme régulier',
          ),
          categoria: 'Ejercicio',
          diasSemana: const [1, 2, 3, 4, 5],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Estiramientos matutinos',
            'Morning stretching',
            'Alongamento matinal',
            'Étirements matinaux',
          ),
          descripcion: _pick(
            '10 minutos de movilidad articular',
            '10 minutes of joint mobility',
            '10 minutos de mobilidade articular',
            '10 minutes de mobilité articulaire',
          ),
          categoria: 'Ejercicio',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Incluir fruta y verdura',
            'Eat fruit & vegetables',
            'Comer frutas e vegetais',
            'Manger fruits et légumes',
          ),
          descripcion: _pick(
            'Al menos 3 porciones naturales hoy',
            'At least 3 natural servings today',
            'Pelo menos 3 porções naturais hoje',
            'Au moins 3 portions naturelles aujourd\'hui',
          ),
          categoria: 'Alimentación',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Cero bebidas azucaradas',
            'Zero sugary drinks',
            'Zero bebidas açucaradas',
            'Zéro boissons sucrées',
          ),
          descripcion: _pick(
            'Elegir agua, té o infusiones sin azúcar',
            'Choose water or unsweetened tea',
            'Escolher água ou chás sem açúcar',
            'Choisir de l\'eau ou du thé sans sucre',
          ),
          categoria: 'Alimentación',
          diasSemana: const [1, 2, 3, 4, 5, 6],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Dormir 8 horas',
            'Sleep 8 hours',
            'Dormir 8 horas',
            'Dormir 8 heures',
          ),
          descripcion: _pick(
            'Acostarme antes de las 10:30 PM',
            'Go to bed before 10:30 PM',
            'Deitar antes das 22:30',
            'Se coucher avant 22h30',
          ),
          categoria: 'Sueño',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Sin pantallas antes de dormir',
            'Screen-free before bed',
            'Sem telas antes de dormir',
            'Sans écrans avant de dormir',
          ),
          descripcion: _pick(
            'Apagar celular y TV 30 min antes',
            'Turn off phone & TV 30 min prior',
            'Desligar celular e TV 30 min antes',
            'Éteindre téléphone et TV 30 min avant',
          ),
          categoria: 'Sueño',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Meditar 10 minutos',
            'Meditate 10 minutes',
            'Meditar 10 minutos',
            'Méditer 10 minutes',
          ),
          descripcion: _pick(
            'Respiración consciente y calma mental',
            'Mindful breathing and mental calm',
            'Respiração consciente e calma mental',
            'Respiration consciente et calme mental',
          ),
          categoria: 'Bienestar Mental',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
        HabitSuggestion(
          titulo: _pick(
            'Leer 15 minutos',
            'Read 15 minutes',
            'Ler 15 minutos',
            'Lire 15 minutes',
          ),
          descripcion: _pick(
            'Lectura relajante fuera del trabajo',
            'Relaxing reading away from screens',
            'Leitura relaxante fora do trabalho',
            'Lecture apaisante hors travail',
          ),
          categoria: 'Bienestar Mental',
          diasSemana: const [1, 2, 3, 4, 5, 6, 7],
        ),
      ];

  // StatsScreen
  String get progresoYEstadisticas => _pick(
        'Progreso y Estadísticas',
        'Progress & Statistics',
        'Progresso e Estatísticas',
        'Progrès et Statistiques',
      );
  String get resumenEstadisticas => _pick(
        'Resumen de adherencia, consistencia y rachas',
        'Summary of adherence, consistency and streaks',
        'Resumo de adesão, consistência e sequências',
        'Résumé d\'adhésion, régularité et séries',
      );
  String get ultimos7Dias => _pick(
        'Últimos 7 días',
        'Last 7 days',
        'Últimos 7 dias',
        '7 derniers jours',
      );
  String get ultimos30Dias => _pick(
        'Últimos 30 días',
        'Last 30 days',
        'Últimos 30 dias',
        '30 derniers jours',
      );
  String get adherenciaSemanal => _pick(
        'Adherencia semanal',
        'Weekly adherence',
        'Adesão semanal',
        'Adhésion hebdomadaire',
      );
  String get adherenciaMensual => _pick(
        'Adherencia mensual',
        'Monthly adherence',
        'Adesão mensal',
        'Adhésion mensuelle',
      );
  String habitosCumplidos(int c, int p) => _pick(
        '$c de $p hábitos cumplidos',
        '$c of $p habits completed',
        '$c de $p hábitos concluídos',
        '$c sur $p habitudes accomplies',
      );
  String diasPerfectosTexto(int d) => _pick(
        '$d días al 100%',
        '$d days at 100%',
        '$d dias em 100%',
        '$d jours à 100 %',
      );
  String promedioDiaTexto(double avg) => _pick(
        'Promedio: ${avg.toStringAsFixed(1)}/día',
        'Average: ${avg.toStringAsFixed(1)}/day',
        'Média: ${avg.toStringAsFixed(1)}/dia',
        'Moyenne : ${avg.toStringAsFixed(1)}/jour',
      );
  String get cumplimientoPorDia => _pick(
        'Cumplimiento por día',
        'Daily completion',
        'Cumprimento por dia',
        'Accomplissement par jour',
      );
  String get sinRegistrosPeriodo => _pick(
        'Aún no tienes registros en este periodo',
        'No logs in this period yet',
        'Ainda não há registros neste período',
        'Aucun enregistrement sur cette période',
      );
  String get sinRegistrosSub => _pick(
        'Marca tus hábitos diarios en Inicio para ver tu gráfico de progreso.',
        'Check off your daily habits on Home to see your progress chart.',
        'Marque seus hábitos diários no Início para ver seu gráfico.',
        'Validez vos habitudes dans l\'Accueil pour voir votre graphique.',
      );
  String mapaConsistencia(int dias) => _pick(
        'Mapa de consistencia ($dias días)',
        'Consistency heatmap ($dias days)',
        'Mapa de consistência ($dias dias)',
        'Carte de régularité ($dias jours)',
      );
  String get menos => _pick('Menos', 'Less', 'Menos', 'Moins');
  String get mas => _pick('Más', 'More', 'Mais', 'Plus');
  String get mejoresRachasTitulo => _pick(
        'Mejores Rachas por Hábito',
        'Best Streaks by Habit',
        'Melhores Sequências por Hábito',
        'Meilleures Séries par Habitude',
      );
  String activosConteo(int total) => _pick(
        '$total activos',
        '$total active',
        '$total ativos',
        '$total actives',
      );
  String get creaHabitosComparar => _pick(
        'Crea hábitos para comparar tus rachas.',
        'Create habits to compare your streaks.',
        'Crie hábitos para comparar suas sequências.',
        'Créez des habitudes pour comparer vos séries.',
      );
  String rachaActualStat(int d) => _pick(
        'Racha actual: $d días',
        'Current streak: $d days',
        'Sequência atual: $d dias',
        'Série actuelle : $d jours',
      );
  String mejorRachaStat(int d) => _pick(
        'Mejor racha: $d días',
        'Best streak: $d days',
        'Melhor sequência: $d dias',
        'Meilleure série : $d jours',
      );

  // ProfileScreen & Apariencia/Idioma
  String get miembroActivo => _pick(
        'Miembro Activo • Ritmo consciente',
        'Active Member • Mindful rhythm',
        'Membro Ativo • Ritmo consciente',
        'Membre Actif • Rythme conscient',
      );
  String get editarPerfil =>
      _pick('Editar perfil', 'Edit profile', 'Editar perfil', 'Modifier le profil');
  String get perfilActualizado => _pick(
        'Perfil actualizado correctamente.',
        'Profile updated successfully.',
        'Perfil atualizado com sucesso.',
        'Profil mis à jour avec succès.',
      );
  String get habitosActivos =>
      _pick('Hábitos activos', 'Active habits', 'Hábitos ativos', 'Habitudes actives');
  String get mejorRacha =>
      _pick('Mejor racha', 'Best streak', 'Melhor sequência', 'Meilleure série');
  String get firestoreActivo =>
      _pick('Firestore activo', 'Firestore active', 'Firestore ativo', 'Firestore actif');
  String get offlineLabel => _pick('Offline', 'Offline', 'Offline', 'Hors ligne');

  String get aparienciaEIdioma => _pick(
        'Apariencia e Idioma',
        'Appearance & Language',
        'Aparência e Idioma',
        'Apparence et Langue',
      );
  String get modoOscuroTitulo => _pick(
        'Modo oscuro',
        'Dark mode',
        'Modo escuro',
        'Mode sombre',
      );
  String get idiomaLabel => _pick('Idioma', 'Language', 'Idioma', 'Langue');
  String get recordatoriosEstadoTitulo =>
      _pick('Recordatorios', 'Reminders', 'Lembretes', 'Rappels');
  String get recordatoriosActivosEstado => _pick(
        'Notificaciones activas',
        'Notifications active',
        'Notificações ativas',
        'Notifications actives',
      );
  String get recordatoriosPendientesEstado => _pick(
        'Permiso pendiente',
        'Permission pending',
        'Permissão pendente',
        'Autorisation en attente',
      );
  String get recordatoriosBloqueadosEstado => _pick(
        'Notificaciones bloqueadas',
        'Notifications blocked',
        'Notificações bloqueadas',
        'Notifications bloquées',
      );
  String get recordatoriosNoSoportadosEstado => _pick(
        'Solo avisos dentro de la app',
        'In-app alerts only',
        'Apenas avisos no app',
        'Alertes dans l\'app uniquement',
      );
  String get recordatoriosBloqueadosAyuda => _pick(
        'Actívalas en el candado junto a la dirección web o en los ajustes del dispositivo.',
        'Enable them in the browser lock icon or device settings.',
        'Ative no cadeado ao lado do endereço web ou nos ajustes do dispositivo.',
        'Activez-les dans le cadenas du navigateur ou les paramètres de l\'appareil.',
      );
  String get activarNotificacionesBtn =>
      _pick('Activar', 'Enable', 'Ativar', 'Activer');

  String get privacidadTitulo => _pick(
        'Privacidad y Almacenamiento Seguro',
        'Privacy & Secure Storage',
        'Privacidade e Armazenamento Seguro',
        'Confidentialité et Stockage Sécurisé',
      );
  String get privacidadSubtitulo => _pick(
        'Tus hábitos y check-ins diarios se almacenan en Cloud Firestore con persistencia offline nativa y están protegidos mediante Firebase Authentication y reglas firestore.rules.',
        'Your habits and daily check-ins are stored in Cloud Firestore with offline persistence and protected by Firebase Authentication and firestore.rules.',
        'Seus hábitos e check-ins são salvos no Cloud Firestore com persistência offline e protegidos por Firebase Authentication e firestore.rules.',
        'Vos habitudes et validations sont stockées dans Cloud Firestore avec persistance hors ligne et protégées par Firebase Auth et firestore.rules.',
      );
  String get acercaDeTitulo => _pick(
        'Acerca de la aplicación (v1.0 MVP)',
        'About the app (v1.0 MVP)',
        'Sobre o aplicativo (v1.0 MVP)',
        'À propos de l\'application (v1.0 MVP)',
      );
  String get acercaDeSubtitulo => _pick(
        'Proyecto #23 — Aplicación de Hábitos Saludables (SENA ADSO, Ficha 3407799).',
        'Project #23 — Healthy Habits App (SENA ADSO, Ficha 3407799).',
        'Projeto #23 — Aplicativo de Hábitos Saudáveis (SENA ADSO, Ficha 3407799).',
        'Projet #23 — Application Habitudes Saines (SENA ADSO, Ficha 3407799).',
      );
  String get terminosSubtitulo => _pick(
        'Consulta las condiciones de uso, cuenta y manejo de tus datos.',
        'Review terms of use, account policies and data handling.',
        'Consulte os termos de uso, conta e tratamento dos seus dados.',
        'Consultez les conditions d\'utilisation et de gestion des données.',
      );
  String get cerrarSesion =>
      _pick('Cerrar Sesión', 'Sign Out', 'Sair', 'Se déconnecter');
  String get confirmarSalirTitulo =>
      _pick('¿Cerrar sesión?', 'Sign out?', 'Sair da conta?', 'Se déconnecter ?');
  String get confirmarSalirContenido => _pick(
        'Tendrás que volver a ingresar tu correo y contraseña para acceder a tus hábitos.',
        'You will need to enter your email and password again to access your habits.',
        'Você precisará inserir seu e-mail e senha novamente para acessar seus hábitos.',
        'Vous devrez saisir à nouveau votre e-mail et mot de passe pour accéder à vos habitudes.',
      );
  String get siSalir =>
      _pick('Sí, salir', 'Yes, sign out', 'Sim, sair', 'Oui, quitter');

  // Subir foto de perfil
  String get fotoAvatarTitulo => _pick(
        'Foto / Avatar de bienestar',
        'Photo / Wellness Avatar',
        'Foto / Avatar de bem-estar',
        'Photo / Avatar bien-être',
      );
  String get subirFoto =>
      _pick('Subir foto', 'Upload photo', 'Enviar foto', 'Importer une photo');
  String get quitarFoto =>
      _pick('Quitar foto', 'Remove photo', 'Remover foto', 'Supprimer');
  String get fotoCargadaOk => _pick(
        'Foto lista para guardar.',
        'Photo ready to save.',
        'Foto pronta para salvar.',
        'Photo prête à enregistrer.',
      );
  String get errCargarFoto => _pick(
        'No se pudo cargar la imagen seleccionada.',
        'Could not load the selected image.',
        'Não foi possível carregar a imagem selecionada.',
        'Impossible de charger l\'image sélectionnée.',
      );
  String get inicialesLabel =>
      _pick('Iniciales', 'Initials', 'Iniciais', 'Initiales');
  String get errActualizarPerfil => _pick(
        'No se pudo actualizar el perfil.',
        'Could not update profile.',
        'Não foi possível atualizar o perfil.',
        'Impossible de mettre à jour le profil.',
      );
  String get tuMejorRachaHistorica => _pick(
        'Tu mejor racha histórica',
        'Your all-time best streak',
        'Sua melhor sequência histórica',
        'Votre meilleure série historique',
      );
  String get descartarCambiosTitulo => _pick(
        '¿Descartar cambios?',
        'Discard changes?',
        'Descartar alterações?',
        'Abandonner les modifications ?',
      );
  String get descartarCambiosContenido => _pick(
        'Tienes cambios sin guardar en este hábito. Si sales ahora, se perderán.',
        'You have unsaved changes on this habit. If you leave now, they will be lost.',
        'Você tem alterações não salvas neste hábito. Se sair agora, serão perdidas.',
        'Vous avez des modifications non enregistrées. Si vous quittez, elles seront perdues.',
      );
  String get seguirEditando => _pick(
        'Seguir editando',
        'Keep editing',
        'Continuar editando',
        'Continuer',
      );
  String get descartar =>
      _pick('Descartar', 'Discard', 'Descartar', 'Abandonner');
  String get hitoRachaTitulo => _pick(
        '¡Hito de racha!',
        'Streak milestone!',
        'Marco de sequência!',
        'Cap de série !',
      );
  String hitoRachaDias(int dias) => _pick(
        '$dias días seguidos',
        '$dias days in a row',
        '$dias dias seguidos',
        '$dias jours d\'affilée',
      );

  String traducirErrorAuth(String mensaje) {
    if (codigo == 'es') return mensaje;
    switch (mensaje) {
      case 'Este correo ya está registrado.':
        return _pick(
          mensaje,
          'This email is already registered.',
          'Este e-mail já está cadastrado.',
          'Cet e-mail est déjà enregistré.',
        );
      case 'El formato del correo electrónico no es válido.':
        return _pick(
          mensaje,
          'The email address format is invalid.',
          'O formato do e-mail é inválido.',
          'Le format de l\'adresse e-mail est invalide.',
        );
      case 'La contraseña debe tener al menos 6 caracteres.':
        return _pick(
          mensaje,
          'Password must be at least 6 characters.',
          'A senha deve ter pelo menos 6 caracteres.',
          'Le mot de passe doit contenir au moins 6 caractères.',
        );
      case 'Correo o contraseña incorrectos.':
        return _pick(
          mensaje,
          'Incorrect email or password.',
          'E-mail ou senha incorretos.',
          'E-mail ou mot de passe incorrect.',
        );
      case 'Demasiados intentos fallidos. Intenta más tarde.':
        return _pick(
          mensaje,
          'Too many failed attempts. Please try again later.',
          'Muitas tentativas com falha. Tente mais tarde.',
          'Trop de tentatives échouées. Réessayez plus tard.',
        );
      case 'Por seguridad, vuelve a iniciar sesión antes de cambiar tu correo electrónico.':
        return _pick(
          mensaje,
          'For security, please sign in again before changing your email.',
          'Por segurança, entre novamente antes de alterar seu e-mail.',
          'Par sécurité, reconnectez-vous avant de modifier votre e-mail.',
        );
      case 'El nombre debe tener entre 3 y 60 caracteres.':
        return _pick(
          mensaje,
          'Name must be between 3 and 60 characters.',
          'O nome deve ter entre 3 e 60 caracteres.',
          'Le nom doit contenir entre 3 et 60 caractères.',
        );
      default:
        const prefix = 'Error de autenticación (';
        if (mensaje.startsWith(prefix)) {
          final resto = mensaje.substring(prefix.length);
          return _pick(
            mensaje,
            'Authentication error ($resto',
            'Erro de autenticação ($resto',
            'Erreur d\'authentification ($resto',
          );
        }
        return mensaje;
    }
  }

  // Modales legales e informativos (Punto 2)
  String get terminosModalContenido => _pick(
        '1. Uso de la aplicación\n'
            'Hábitos Saludables es una herramienta personal de seguimiento diario. La información registrada tiene fines organizativos y de bienestar, y no sustituye asesoría médica o profesional.\n\n'
            '2. Cuenta y seguridad\n'
            'Eres responsable de mantener la confidencialidad de tu correo y contraseña (mínimo 6 caracteres). Tus credenciales se gestionan mediante Firebase Authentication.\n\n'
            '3. Privacidad y datos\n'
            'Tus hábitos y registros diarios se almacenan de forma privada en Cloud Firestore bajo reglas de aislamiento por propietario (firestore.rules). Al archivar un hábito se conserva tu historial estadístico.',
        '1. Use of the application\n'
            'Healthy Habits is a personal daily tracking tool. Recorded information is for organizational and wellness purposes and does not replace medical or professional advice.\n\n'
            '2. Account and security\n'
            'You are responsible for keeping your email and password (minimum 6 characters) confidential. Your credentials are managed via Firebase Authentication.\n\n'
            '3. Privacy and data\n'
            'Your habits and daily logs are stored privately in Cloud Firestore under owner-isolation rules (firestore.rules). Archiving a habit preserves your statistical history.',
        '1. Uso do aplicativo\n'
            'Hábitos Saudáveis é uma ferramenta pessoal de acompanhamento diário. As informações registradas têm fins organizacionais e de bem-estar e não substituem aconselhamento médico ou profissional.\n\n'
            '2. Conta e segurança\n'
            'Você é responsável por manter a confidencialidade do seu e-mail e senha (mínimo 6 caracteres). Suas credenciais são gerenciadas pelo Firebase Authentication.\n\n'
            '3. Privacidade e dados\n'
            'Seus hábitos e registros diários são armazenados de forma privada no Cloud Firestore sob regras de isolamento por proprietário (firestore.rules). Ao arquivar um hábito, seu histórico estatístico é mantido.',
        '1. Utilisation de l\'application\n'
            'Habitudes Saines est un outil personnel de suivi quotidien. Les informations enregistrées ont des fins d\'organisation et de bien-être et ne remplacent pas un avis médical ou professionnel.\n\n'
            '2. Compte et sécurité\n'
            'Vous êtes responsable de la confidentialité de votre e-mail et mot de passe (minimum 6 caractères). Vos identifiants sont gérés via Firebase Authentication.\n\n'
            '3. Confidentialité et données\n'
            'Vos habitudes et journaux quotidiens sont stockés en privé dans Cloud Firestore avec des règles d\'isolation par propriétaire (firestore.rules). Archiver une habitude conserve votre historique statistique.',
      );

  String get privacidadModalContenido => _pick(
        '• Autenticación segura (RNF-03):\n'
            'Tus credenciales se gestionan exclusivamente con Firebase Authentication; nunca se guardan contraseñas en texto plano.\n\n'
            '• Aislamiento por propietario (RNF-02 / firestore.rules):\n'
            'Cada lectura o escritura en users, habits y habit_logs valida que tu UID autenticado coincida con el propietario del documento.\n\n'
            '• Modo offline y sincronización (RNF-05):\n'
            'Cloud Firestore mantiene una caché local cifrada por el dispositivo para registrar check-ins sin conexión y sincronizar al reconectar.\n\n'
            '• Comunicación cifrada:\n'
            'Todo el tráfico viaja sobre canales HTTPS / TLS 1.2+.',
        '• Secure authentication (RNF-03):\n'
            'Your credentials are managed exclusively by Firebase Authentication; passwords are never stored in plain text.\n\n'
            '• Owner isolation (RNF-02 / firestore.rules):\n'
            'Every read or write to users, habits, and habit_logs validates that your authenticated UID matches the document owner.\n\n'
            '• Offline mode and sync (RNF-05):\n'
            'Cloud Firestore keeps an encrypted local cache on your device to record check-ins offline and sync when back online.\n\n'
            '• Encrypted communication:\n'
            'All traffic travels over HTTPS / TLS 1.2+.',
        '• Autenticação segura (RNF-03):\n'
            'Suas credenciais são gerenciadas exclusivamente pelo Firebase Authentication; senhas nunca são salvas em texto puro.\n\n'
            '• Isolamento por proprietário (RNF-02 / firestore.rules):\n'
            'Cada leitura ou escrita em users, habits e habit_logs valida se seu UID autenticado corresponde ao proprietário do documento.\n\n'
            '• Modo offline e sincronização (RNF-05):\n'
            'O Cloud Firestore mantém um cache local criptografado no dispositivo para registrar check-ins sem internet e sincronizar ao reconectar.\n\n'
            '• Comunicação criptografada:\n'
            'Todo o tráfego viaja por canais HTTPS / TLS 1.2+.',
        '• Authentification sécurisée (RNF-03) :\n'
            'Vos identifiants sont gérés exclusivement par Firebase Authentication ; aucun mot de passe n\'est stocké en clair.\n\n'
            '• Isolation par propriétaire (RNF-02 / firestore.rules) :\n'
            'Chaque lecture ou écriture dans users, habits et habit_logs vérifie que votre UID authentifié correspond au propriétaire du document.\n\n'
            '• Mode hors ligne et synchronisation (RNF-05) :\n'
            'Cloud Firestore conserve un cache local chiffré pour enregistrer les validations hors ligne et synchroniser à la reconnexion.\n\n'
            '• Communication chiffrée :\n'
            'Tout le trafic transite par HTTPS / TLS 1.2+.',
      );

  String get acercaDeModalContenido => _pick(
        'Aplicación de Hábitos Saludables — v1.0 MVP\n\n'
            '• Proyecto asignado: #23 (Nivel Avanzado)\n'
            '• Programa: Tecnólogo en Análisis y Desarrollo de Software (ADSO) — SENA\n'
            '• Ficha: 3407799\n'
            '• Autor: Steveen Pérez Polania\n'
            '• Stack tecnológico: Flutter (Dart), Material Design 3, Provider, fl_chart, Firebase Authentication y Cloud Firestore.',
        'Healthy Habits App — v1.0 MVP\n\n'
            '• Assigned project: #23 (Advanced Level)\n'
            '• Program: Software Analysis & Development (ADSO) — SENA\n'
            '• Ficha: 3407799\n'
            '• Author: Steveen Pérez Polania\n'
            '• Tech stack: Flutter (Dart), Material Design 3, Provider, fl_chart, Firebase Authentication, and Cloud Firestore.',
        'Aplicativo de Hábitos Saudáveis — v1.0 MVP\n\n'
            '• Projeto atribuído: #23 (Nível Avançado)\n'
            '• Programa: Análise e Desenvolvimento de Software (ADSO) — SENA\n'
            '• Ficha: 3407799\n'
            '• Autor: Steveen Pérez Polania\n'
            '• Stack tecnológica: Flutter (Dart), Material Design 3, Provider, fl_chart, Firebase Authentication e Cloud Firestore.',
        'Application Habitudes Saines — v1.0 MVP\n\n'
            '• Projet assigné : #23 (Niveau Avancé)\n'
            '• Programme : Analyse et Développement Logiciel (ADSO) — SENA\n'
            '• Ficha: 3407799\n'
            '• Auteur : Steveen Pérez Polania\n'
            '• Stack technique : Flutter (Dart), Material Design 3, Provider, fl_chart, Firebase Authentication et Cloud Firestore.',
      );

  // Etiquetas de avatares predefinidos
  String traducirAvatarPreset(String clave) {
    switch (clave) {
      case 'preset:leaf':
        return _pick('Hoja', 'Leaf', 'Folha', 'Feuille');
      case 'preset:water':
        return _pick('Agua', 'Water', 'Água', 'Eau');
      case 'preset:run':
        return _pick('Energía', 'Energy', 'Energia', 'Énergie');
      case 'preset:moon':
        return _pick('Sueño', 'Sleep', 'Sono', 'Sommeil');
      case 'preset:sun':
        return _pick('Sol', 'Sun', 'Sol', 'Soleil');
      case 'preset:heart':
        return _pick('Bienestar', 'Wellness', 'Bem-estar', 'Bien-être');
      default:
        return clave;
    }
  }

  // Canal de notificaciones del sistema
  String get notifCanalNombre => _pick(
        'Recordatorios de hábitos',
        'Habit reminders',
        'Lembretes de hábitos',
        'Rappels d\'habitudes',
      );
  String get notifCanalDescripcion => _pick(
        'Avisos diarios programados para tus hábitos saludables.',
        'Daily scheduled alerts for your healthy habits.',
        'Avisos diários programados para seus hábitos saudáveis.',
        'Alertes quotidiennes programmées pour vos habitudes saines.',
      );

  String traducirErrorHabito(String mensaje) {
    if (codigo == 'es') return mensaje;
    switch (mensaje) {
      case 'El título del hábito es obligatorio.':
        return errTituloObligatorio;
      case 'El título debe tener al menos 3 caracteres.':
        return errTituloCorto;
      case 'El título no puede superar los 50 caracteres.':
        return _pick(
          mensaje,
          'Title cannot exceed 50 characters.',
          'O título não pode ultrapassar 50 caracteres.',
          'Le titre ne peut pas dépasser 50 caractères.',
        );
      case 'La descripción no puede superar los 200 caracteres.':
        return _pick(
          mensaje,
          'Description cannot exceed 200 characters.',
          'A descrição não pode ultrapassar 200 caracteres.',
          'La description ne peut pas dépasser 200 caractères.',
        );
      case 'Debes seleccionar al menos un día de la semana.':
        return errDiasVacio;
      case 'Los días de la semana seleccionados no son válidos.':
        return _pick(
          mensaje,
          'The selected days of the week are invalid.',
          'Os dias da semana selecionados não são válidos.',
          'Les jours de la semaine sélectionnés ne sont pas valides.',
        );
      case 'La categoría seleccionada no es válida.':
        return _pick(
          mensaje,
          'The selected category is invalid.',
          'A categoria selecionada não é válida.',
          'La catégorie sélectionnée n\'est pas valide.',
        );
      case 'Ya tienes un hábito activo con ese título.':
        return errTituloDuplicado;
      case 'Ingresa un nombre para la categoría.':
        return errCategoriaVacia;
      case 'Debe tener entre 3 y 25 caracteres.':
        return errCategoriaLongitud;
      case 'Usa solo letras, números y espacios (mínimo 2 letras).':
        return errCategoriaCaracteres;
      case 'Esa categoría ya existe.':
        return errCategoriaDuplicada;
      default:
        return mensaje;
    }
  }

  // Eliminar hábito permanentemente
  String get eliminar =>
      _pick('Eliminar', 'Delete', 'Excluir', 'Supprimer');
  String get eliminarHabito => _pick(
        'Eliminar hábito',
        'Delete habit',
        'Excluir hábito',
        'Supprimer l\'habitude',
      );
  String get confirmarEliminarTitulo => _pick(
        '¿Eliminar hábito?',
        'Delete habit?',
        'Excluir hábito?',
        'Supprimer l\'habitude ?',
      );
  String confirmarEliminarContenido(String titulo) => _pick(
        'El hábito "$titulo" y todo su historial de registros se eliminarán permanentemente. Si prefieres conservar tus estadísticas, usa Archivar.',
        'The habit "$titulo" and all of its log history will be permanently deleted. If you prefer to keep your stats, use Archive instead.',
        'O hábito "$titulo" e todo o seu histórico de registros serão excluídos permanentemente. Se preferir manter suas estatísticas, use Arquivar.',
        'L\'habitude "$titulo" et tout son historique seront supprimés définitivement. Si vous préférez conserver vos statistiques, utilisez Archiver.',
      );
  String get toastEliminadoBadge =>
      _pick('ELIMINADO', 'DELETED', 'EXCLUÍDO', 'SUPPRIMÉ');
  String get habitoEliminado => _pick(
        'Hábito eliminado permanentemente.',
        'Habit permanently deleted.',
        'Hábito excluído permanentemente.',
        'Habitude supprimée définitivement.',
      );
  String get errorEliminar => _pick(
        'No se pudo eliminar el hábito.',
        'Could not delete the habit.',
        'Não foi possível excluir o hábito.',
        'Impossible de supprimer l\'habitude.',
      );

  // Mapa de consistencia interactivo
  List<String> get mesesCortos {
    switch (codigo) {
      case 'en':
        return ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      case 'pt':
        return ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];
      case 'fr':
        return ['janv', 'févr', 'mars', 'avr', 'mai', 'juin', 'juil', 'août', 'sept', 'oct', 'nov', 'déc'];
      case 'es':
      default:
        return ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    }
  }

  String formatearFechaCortaMapa(DateTime fecha, {required bool esHoy}) {
    final diaSemana = diasSemanaCompletos[fecha.weekday - 1];
    final mes = mesesCortos[fecha.month - 1];
    final base = codigo == 'en'
        ? '$diaSemana, $mes ${fecha.day}'
        : codigo == 'fr'
            ? '$diaSemana ${fecha.day} $mes'
            : '$diaSemana, ${fecha.day} $mes';
    if (!esHoy) return base;
    return '$base • $filtroHoy';
  }

  String get mapaTocaDiaHint => _pick(
        'Toca un día para ver su detalle',
        'Tap a day to view details',
        'Toque em um dia para ver detalhes',
        'Appuyez sur un jour pour voir le détail',
      );
  String get mapaSinProgramadosDia => _pick(
        'Sin hábitos programados este día',
        'No habits scheduled this day',
        'Sem hábitos programados neste dia',
        'Aucune habitude prévue ce jour',
      );
  String get mapaDiaPerfecto => _pick(
        '¡100% cumplido!',
        '100% completed!',
        '100% concluído!',
        '100 % accompli !',
      );

  // Filtro por categoría en Inicio
  String get todasCategorias => _pick('Todas', 'All', 'Todas', 'Toutes');
  String vacioCategoria(String cat) => _pick(
        'No tienes hábitos en "$cat" para esta vista',
        'No habits in "$cat" for this view',
        'Nenhum hábito em "$cat" nesta visualização',
        'Aucune habitude dans « $cat » pour cette vue',
      );
  String get vacioCategoriaSub => _pick(
        'Prueba cambiando entre Hoy y Todos o vuelve a mostrar todas las categorías.',
        'Try switching between Today and All or show all categories again.',
        'Tente alternar entre Hoje e Todos ou exiba todas as categorias novamente.',
        'Essayez de basculer entre Aujourd\'hui et Tous ou affichez toutes les catégories.',
      );
  String get verTodasCategorias => _pick(
        'Ver todas las categorías',
        'Show all categories',
        'Ver todas as categorias',
        'Voir toutes les catégories',
      );

  // Hábitos archivados y restaurar en Perfil
  String get habitosArchivadosTitulo => _pick(
        'Hábitos archivados',
        'Archived habits',
        'Hábitos arquivados',
        'Habitudes archivées',
      );
  String get habitosArchivadosSubtitulo => _pick(
        'Consulta los hábitos que archivaste y restáuralos conservando su historial.',
        'View your archived habits and restore them while keeping their history.',
        'Consulte os hábitos arquivados e restaure-os mantendo o histórico.',
        'Consultez vos habitudes archivées et restaurez-les avec leur historique.',
      );
  String get sinHabitosArchivados => _pick(
        'No tienes hábitos archivados en este momento.',
        'You have no archived habits right now.',
        'Você não tem hábitos arquivados no momento.',
        'Vous n\'avez aucune habitude archivée pour le moment.',
      );
  String get restaurar =>
      _pick('Restaurar', 'Restore', 'Restaurar', 'Restaurer');
  String get toastRestauradoBadge =>
      _pick('RESTAURADO', 'RESTORED', 'RESTAURADO', 'RESTAURÉ');
  String get habitoRestaurado => _pick(
        'Hábito restaurado a tu lista activa.',
        'Habit restored to your active list.',
        'Hábito restaurado para sua lista ativa.',
        'Habitude restaurée dans votre liste active.',
      );
  String get errorRestaurar => _pick(
        'No se pudo restaurar el hábito.',
        'Could not restore the habit.',
        'Não foi possível restaurar o hábito.',
        'Impossible de restaurer l\'habitude.',
      );

  // Categorías personalizadas (+ Nueva categoría y 20 íconos)
  String get nuevaCategoriaBtn => _pick(
        'Nueva categoría',
        'New category',
        'Nova categoria',
        'Nouvelle catégorie',
      );
  String get crearCategoriaTitulo => _pick(
        'Nueva categoría',
        'New category',
        'Nova categoria',
        'Nouvelle catégorie',
      );
  String get nombreCategoriaLabel => _pick(
        'Nombre de la categoría',
        'Category name',
        'Nome da categoria',
        'Nom de la catégorie',
      );
  String get nombreCategoriaHint => _pick(
        'Ej. Higiene dental',
        'e.g. Dental hygiene',
        'Ex. Higiene bucal',
        'Ex. Hygiène dentaire',
      );
  String get eligeIconoLabel => _pick(
        'Elige un ícono',
        'Choose an icon',
        'Escolha um ícone',
        'Choisissez une icône',
      );
  String get iconoSugerenciaHint => _pick(
        'Te sugeriremos un ícono según lo que escribas, o elige uno abajo.',
        'We\'ll suggest an icon based on what you type, or pick one below.',
        'Sugerimos um ícone conforme você digita, ou escolha um abaixo.',
        'Nous suggérons une icône selon votre saisie, ou choisissez-en une ci-dessous.',
      );
  String get iconoSugeridoAuto => _pick(
        'Ícono sugerido automáticamente (puedes cambiarlo si quieres).',
        'Icon suggested automatically (you can change it).',
        'Ícone sugerido automaticamente (você pode alterá-lo).',
        'Icône suggérée automatiquement (vous pouvez la changer).',
      );
  String get paginaAnteriorTooltip => _pick(
        'Página anterior',
        'Previous page',
        'Página anterior',
        'Page précédente',
      );
  String get paginaSiguienteTooltip => _pick(
        'Página siguiente',
        'Next page',
        'Próxima página',
        'Page suivante',
      );
  String get crearBtn => _pick('Crear', 'Create', 'Criar', 'Créer');
  String get errCategoriaVacia => _pick(
        'Ingresa un nombre para la categoría.',
        'Enter a category name.',
        'Digite um nome para a categoria.',
        'Entrez un nom pour la catégorie.',
      );
  String get errCategoriaLongitud => _pick(
        'Debe tener entre 3 y 25 caracteres.',
        'Must be between 3 and 25 characters.',
        'Deve ter entre 3 e 25 caracteres.',
        'Doit contenir entre 3 et 25 caractères.',
      );
  String get errCategoriaCaracteres => _pick(
        'Usa solo letras, números y espacios (mínimo 2 letras).',
        'Use only letters, numbers and spaces (at least 2 letters).',
        'Use apenas letras, números e espaços (mínimo 2 letras).',
        'Utilisez uniquement lettres, chiffres et espaces (min. 2 lettres).',
      );
  String get errCategoriaDuplicada => _pick(
        'Esa categoría ya existe.',
        'That category already exists.',
        'Essa categoria já existe.',
        'Cette catégorie existe déjà.',
      );
  String errMaxCategorias(int max) => _pick(
        'Puedes crear hasta $max categorías personalizadas. Elimina una si deseas agregar otra.',
        'You can create up to $max custom categories. Delete one to add another.',
        'Você pode criar até $max categorias personalizadas. Exclua uma para adicionar outra.',
        'Vous pouvez créer jusqu\'à $max catégories personnalisées. Supprimez-en une pour en ajouter.',
      );
  String get toastCategoriaBadge =>
      _pick('CATEGORÍA', 'CATEGORY', 'CATEGORIA', 'CATÉGORIE');
  String get categoriaCreadaTitulo => _pick(
        'Categoría creada',
        'Category created',
        'Categoria criada',
        'Catégorie créée',
      );
  String get eliminarCategoriaTooltip => _pick(
        'Eliminar categoría',
        'Delete category',
        'Excluir categoria',
        'Supprimer la catégorie',
      );
  String confirmarEliminarCategoriaTitulo(String nombre) => _pick(
        '¿Eliminar categoría "$nombre"?',
        'Delete category "$nombre"?',
        'Excluir categoria "$nombre"?',
        'Supprimer la catégorie « $nombre » ?',
      );
  String get confirmarEliminarCategoriaVacia => _pick(
        'Esta categoría personalizada se quitará de tu lista.',
        'This custom category will be removed from your list.',
        'Esta categoria personalizada será removida da sua lista.',
        'Cette catégorie personnalisée sera retirée de votre liste.',
      );
  String confirmarEliminarCategoriaConHabitos(
    String nombre,
    int cantidad,
    String otroLabel,
  ) =>
      _pick(
        'Tienes $cantidad ${cantidad == 1 ? 'hábito' : 'hábitos'} en "$nombre". Si la eliminas, ${cantidad == 1 ? 'pasará' : 'pasarán'} automáticamente a la categoría "$otroLabel" sin perder sus rachas ni su historial.',
        'You have $cantidad ${cantidad == 1 ? 'habit' : 'habits'} in "$nombre". If you delete it, ${cantidad == 1 ? 'it' : 'they'} will automatically move to "$otroLabel" without losing streaks or history.',
        'Você tem $cantidad ${cantidad == 1 ? 'hábito' : 'hábitos'} em "$nombre". Se excluir, ${cantidad == 1 ? 'passará' : 'passarão'} automaticamente para "$otroLabel" sem perder sequências ou histórico.',
        'Vous avez $cantidad ${cantidad == 1 ? 'habitude' : 'habitudes'} dans « $nombre ». Si vous la supprimez, ${cantidad == 1 ? 'elle passera' : 'elles passeront'} automatiquement dans « $otroLabel » sans perdre séries ni historique.',
      );
  String eliminarYMoverAOtro(String otroLabel) => _pick(
        'Eliminar y mover a $otroLabel',
        'Delete & move to $otroLabel',
        'Excluir e mover para $otroLabel',
        'Supprimer et déplacer vers $otroLabel',
      );
  String categoriaEliminadaVacia(String nombre) => _pick(
        'Categoría "$nombre" eliminada.',
        'Category "$nombre" deleted.',
        'Categoria "$nombre" excluída.',
        'Catégorie « $nombre » supprimée.',
      );
  String categoriaEliminadaMovidos(
    String nombre,
    int cantidad,
    String otroLabel,
  ) =>
      _pick(
        'Categoría "$nombre" eliminada · $cantidad ${cantidad == 1 ? 'hábito pasó' : 'hábitos pasaron'} a "$otroLabel".',
        'Category "$nombre" deleted · $cantidad ${cantidad == 1 ? 'habit' : 'habits'} moved to "$otroLabel".',
        'Categoria "$nombre" excluída · $cantidad ${cantidad == 1 ? 'hábito passou' : 'hábitos passaram'} para "$otroLabel".',
        'Catégorie « $nombre » supprimée · $cantidad ${cantidad == 1 ? 'habitude déplacée' : 'habitudes déplacées'} vers « $otroLabel ».',
      );
}
