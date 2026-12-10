local ADDON_NAME = ...

MPlusOverviewDB = MPlusOverviewDB or {}

local LEFT_W  = 0

-- Réglages d'apparence (modifiables dans /mpo config, aperçu en direct)
local DEFAULTS = { iconSize = 46, levelSize = 20, yOffset = -34, bgAlpha = 0.85, showAbbr = true, showScore = true }

local function Get(key)
    local v = MPlusOverviewDB[key]
    if v == nil then return DEFAULTS[key] end
    return v
end

-- Localisation : suit automatiquement la langue du client de jeu
local LOCALES = {
    enUS = { best = "Best key", score = "Score", time = "Time", timed = "Timed", overtime = "Depleted", none = "No key completed", autoOn = "Auto-accept invites: ON", autoOff = "Auto-accept invites: OFF", signOn = "Auto-sign: ON", signOff = "Auto-sign: OFF", queueOn = "Auto-accept queue pops: ON", queueOff = "Auto-accept queue pops: OFF" },
    frFR = { best = "Meilleure clé", score = "Score", time = "Temps", timed = "Dans les temps", overtime = "Hors délai", none = "Aucune clé terminée", autoOn = "Auto-accept des invitations : ACTIVÉ", autoOff = "Auto-accept des invitations : DÉSACTIVÉ", signOn = "Auto-inscription : ACTIVÉE", signOff = "Auto-inscription : DÉSACTIVÉE", queueOn = "Auto-accept des files : ACTIVÉ", queueOff = "Auto-accept des files : DÉSACTIVÉ" },
    deDE = { best = "Beste Stufe", score = "Wertung", time = "Zeit", timed = "In der Zeit", overtime = "Zeit überschritten", none = "Kein Schlüssel abgeschlossen", autoOn = "Einladungen automatisch annehmen: AN", autoOff = "Einladungen automatisch annehmen: AUS", signOn = "Auto-Anmeldung: AN", signOff = "Auto-Anmeldung: AUS" },
    esES = { best = "Mejor piedra", score = "Puntuación", time = "Tiempo", timed = "A tiempo", overtime = "Fuera de tiempo", none = "Ninguna piedra completada", autoOn = "Aceptar invitaciones automáticamente: SÍ", autoOff = "Aceptar invitaciones automáticamente: NO", signOn = "Auto-inscripción: SÍ", signOff = "Auto-inscripción: NO" },
    esMX = { best = "Mejor piedra", score = "Puntuación", time = "Tiempo", timed = "A tiempo", overtime = "Fuera de tiempo", none = "Ninguna piedra completada", autoOn = "Aceptar invitaciones automáticamente: SÍ", autoOff = "Aceptar invitaciones automáticamente: NO", signOn = "Auto-inscripción: SÍ", signOff = "Auto-inscripción: NO" },
    itIT = { best = "Miglior chiave", score = "Punteggio", time = "Tempo", timed = "Nei tempi", overtime = "Fuori tempo", none = "Nessuna chiave completata", autoOn = "Accetta inviti automaticamente: ON", autoOff = "Accetta inviti automaticamente: OFF", signOn = "Iscrizione automatica: ON", signOff = "Iscrizione automatica: OFF" },
    ptBR = { best = "Melhor chave", score = "Pontuação", time = "Tempo", timed = "No prazo", overtime = "Fora do prazo", none = "Nenhuma chave concluída", autoOn = "Aceitar convites automaticamente: LIGADO", autoOff = "Aceitar convites automaticamente: DESLIGADO", signOn = "Inscrição automática: LIGADA", signOff = "Inscrição automática: DESLIGADA" },
    ruRU = { best = "Лучший ключ", score = "Рейтинг", time = "Время", timed = "В срок", overtime = "Просрочен", none = "Нет завершённых ключей", autoOn = "Автопринятие приглашений: ВКЛ", autoOff = "Автопринятие приглашений: ВЫКЛ", signOn = "Автозапись: ВКЛ", signOff = "Автозапись: ВЫКЛ" },
    koKR = { best = "최고 쐐기", score = "점수", time = "시간", timed = "제한 시간 내", overtime = "시간 초과", none = "완료한 쐐기 없음", autoOn = "초대 자동 수락: 켜짐", autoOff = "초대 자동 수락: 꺼짐", signOn = "자동 신청: 켜짐", signOff = "자동 신청: 꺼짐" },
    zhCN = { best = "最佳钥石", score = "评分", time = "用时", timed = "限时完成", overtime = "超时", none = "尚未完成钥石", autoOn = "自动接受邀请：开", autoOff = "自动接受邀请：关", signOn = "自动报名：开", signOff = "自动报名：关" },
    zhTW = { best = "最佳鑰石", score = "評分", time = "用時", timed = "限時完成", overtime = "超時", none = "尚未完成鑰石", autoOn = "自動接受邀請：開", autoOff = "自動接受邀請：關", signOn = "自動報名：開", signOff = "自動報名：關" },
}
LOCALES.deDE.queueOn, LOCALES.deDE.queueOff = "Warteschlangen automatisch annehmen: AN", "Warteschlangen automatisch annehmen: AUS"
LOCALES.esES.queueOn, LOCALES.esES.queueOff = "Aceptar colas automáticamente: SÍ", "Aceptar colas automáticamente: NO"
LOCALES.esMX.queueOn, LOCALES.esMX.queueOff = LOCALES.esES.queueOn, LOCALES.esES.queueOff
LOCALES.ptBR.queueOn, LOCALES.ptBR.queueOff = "Aceitar filas automaticamente: LIGADO", "Aceitar filas automaticamente: DESLIGADO"
-- Langue active : le réglage de l'addon, sinon la langue du client
local function Lang() return MPlusOverviewDB.lang or GetLocale() end
local function Translator(all, fallback)
    return setmetatable({}, { __index = function(_, k)
        local t = all[Lang()]
        local v = t and t[k]
        if v == nil then v = fallback[k] end
        return v
    end })
end

local L = Translator(LOCALES, LOCALES.enUS)

-- Textes du panneau de réglages (EN + FR ; autres langues -> anglais)
local SETTINGS_TEXT = {
    enUS = {
        signHeader = "Auto Sign-Up (Premade Groups)",
        signLabel  = "Auto-sign when clicking a premade group",
        signDesc   = "Skips the role dialog and instantly signs up with your selected roles.\nHold Shift when clicking a group to skip auto-sign.",
        rolesHeader = "Preferred Roles",
        tank = "Tank", healer = "Healer", dps = "Damage",
        acceptHeader = "Auto Accept",
        acceptLabel  = "Auto-accept group invites",
        acceptDesc   = "Automatically accepts the invite when a group leader invites you after your application.",
        queueHeader  = "Auto Accept Queue",
        queueDesc    = "Auto-accept queue pops and auto-sign for LFG groups.",
        queueLabel   = "Enable Auto Accept Queue",
        barHeader = "Overview bar",
        barLabel  = "Show the M+ overview bar below the Dungeons & Raids window",
        minimapLabel = "Show the minimap button",
        appearHeader = "Appearance",
        iconSize = "Icon size", levelSize = "Key level size", yOffset = "Vertical position", bgAlpha = "Background opacity",
        showAbbr = "Show dungeon abbreviation", showScore = "Show score",
        previewLabel = "Live preview",
        previewDesc  = "The bar is previewed at the top of this panel. Vertical position only applies to the real window.",
        reset = "Reset appearance",
        mmLeft = "Left-click: open settings", mmRight = "Right-click: show / hide the bar", mmDrag = "Drag: move the button",
    },
    frFR = {
        signHeader = "Inscription auto (groupes prédéfinis)",
        signLabel  = "S'inscrire automatiquement en cliquant sur un groupe",
        signDesc   = "Saute la fenêtre de rôle et t'inscrit directement avec tes rôles choisis.\nMaintiens Maj en cliquant sur un groupe pour ignorer l'inscription auto.",
        rolesHeader = "Rôles préférés",
        tank = "Tank", healer = "Soigneur", dps = "Dégâts",
        acceptHeader = "Acceptation auto",
        acceptLabel  = "Accepter automatiquement les invitations de groupe",
        acceptDesc   = "Accepte automatiquement l'invitation quand le chef de groupe t'invite après ta candidature.",
        queueHeader  = "Acceptation auto des files",
        queueDesc    = "Accepte automatiquement les files (fenêtre « Prêt ») et valide la vérification de rôle pour les groupes LFG.",
        queueLabel   = "Activer l'acceptation auto des files",
        barHeader = "Barre récapitulative",
        barLabel  = "Afficher la barre M+ sous la fenêtre Donjons & Raids",
        minimapLabel = "Afficher le bouton de la minimap",
        appearHeader = "Apparence",
        iconSize = "Taille des icônes", levelSize = "Taille du niveau de clé", yOffset = "Position verticale", bgAlpha = "Opacité du fond",
        showAbbr = "Afficher l'abréviation du donjon", showScore = "Afficher le score",
        previewLabel = "Aperçu en direct",
        previewDesc  = "La barre s'affiche en aperçu en haut de ce panneau. La position verticale ne s'applique qu'à la vraie fenêtre.",
        reset = "Réinitialiser l'apparence",
        mmLeft = "Clic gauche : ouvrir les réglages", mmRight = "Clic droit : afficher / cacher la barre", mmDrag = "Glisser : déplacer le bouton",
    },
}
SETTINGS_TEXT.deDE = {
    signHeader = "Automatische Anmeldung (Gruppensuche)",
    signLabel  = "Beim Klick auf eine Gruppe automatisch anmelden",
    signDesc   = "Überspringt den Rollendialog und meldet dich sofort mit den gewählten Rollen an.\nHalte Umschalt gedrückt, um die automatische Anmeldung zu überspringen.",
    rolesHeader = "Bevorzugte Rollen",
    tank = "Tank", healer = "Heiler", dps = "Schaden",
    acceptHeader = "Automatische Annahme",
    acceptLabel  = "Gruppeneinladungen automatisch annehmen",
    acceptDesc   = "Nimmt die Einladung automatisch an, wenn dich der Gruppenleiter nach deiner Bewerbung einlädt.",
    queueHeader  = "Warteschlangen automatisch annehmen",
    queueDesc    = "Nimmt Warteschlangen automatisch an und bestätigt die Rollenabfrage für LFG-Gruppen.",
    queueLabel   = "Automatische Annahme der Warteschlange aktivieren",
    barHeader = "Übersichtsleiste",
    barLabel  = "M+-Übersichtsleiste unter dem Dungeonbrowser anzeigen",
    minimapLabel = "Minikarten-Button anzeigen",
    appearHeader = "Aussehen",
    iconSize = "Symbolgröße", levelSize = "Größe der Stufenanzeige", yOffset = "Vertikale Position", bgAlpha = "Deckkraft des Hintergrunds",
    showAbbr = "Dungeon-Kürzel anzeigen", showScore = "Wertung anzeigen",
    previewLabel = "Live-Vorschau",
    previewDesc  = "Die Leiste wird oben in diesem Fenster als Vorschau angezeigt. Die vertikale Position gilt nur für das echte Fenster.",
    reset = "Aussehen zurücksetzen",
    mmLeft = "Linksklick: Einstellungen öffnen", mmRight = "Rechtsklick: Leiste ein-/ausblenden", mmDrag = "Ziehen: Button verschieben",
}
SETTINGS_TEXT.esES = {
    signHeader = "Inscripción automática (grupos predefinidos)",
    signLabel  = "Inscribirse automáticamente al hacer clic en un grupo",
    signDesc   = "Omite la ventana de rol y te inscribe al instante con los roles elegidos.\nMantén Mayús al hacer clic en un grupo para omitir la inscripción automática.",
    rolesHeader = "Roles preferidos",
    tank = "Tanque", healer = "Sanador", dps = "Daño",
    acceptHeader = "Aceptación automática",
    acceptLabel  = "Aceptar automáticamente las invitaciones de grupo",
    acceptDesc   = "Acepta automáticamente la invitación cuando el líder del grupo te invita tras tu solicitud.",
    queueHeader  = "Aceptación automática de colas",
    queueDesc    = "Acepta automáticamente las colas y confirma la comprobación de rol en los grupos de LFG.",
    queueLabel   = "Activar la aceptación automática de colas",
    barHeader = "Barra de resumen",
    barLabel  = "Mostrar la barra de M+ bajo el buscador de mazmorras",
    minimapLabel = "Mostrar el botón del minimapa",
    appearHeader = "Apariencia",
    iconSize = "Tamaño de los iconos", levelSize = "Tamaño del nivel de la piedra", yOffset = "Posición vertical", bgAlpha = "Opacidad del fondo",
    showAbbr = "Mostrar la abreviatura de la mazmorra", showScore = "Mostrar la puntuación",
    previewLabel = "Vista previa en directo",
    previewDesc  = "La barra se muestra como vista previa en la parte superior de este panel. La posición vertical solo se aplica a la ventana real.",
    reset = "Restablecer apariencia",
    mmLeft = "Clic izquierdo: abrir los ajustes", mmRight = "Clic derecho: mostrar u ocultar la barra", mmDrag = "Arrastrar: mover el botón",
}
SETTINGS_TEXT.esMX = SETTINGS_TEXT.esES
SETTINGS_TEXT.ptBR = {
    signHeader = "Inscrição automática (grupos pré-formados)",
    signLabel  = "Inscrever-se automaticamente ao clicar em um grupo",
    signDesc   = "Pula a janela de função e inscreve você na hora com as funções escolhidas.\nSegure Shift ao clicar em um grupo para pular a inscrição automática.",
    rolesHeader = "Funções preferidas",
    tank = "Tanque", healer = "Curador", dps = "Dano",
    acceptHeader = "Aceitação automática",
    acceptLabel  = "Aceitar convites de grupo automaticamente",
    acceptDesc   = "Aceita o convite automaticamente quando o líder do grupo convida você após sua candidatura.",
    queueHeader  = "Aceitação automática de filas",
    queueDesc    = "Aceita as filas automaticamente e confirma a verificação de função nos grupos do LFG.",
    queueLabel   = "Ativar a aceitação automática de filas",
    barHeader = "Barra de resumo",
    barLabel  = "Mostrar a barra de M+ abaixo do Localizador de masmorras",
    minimapLabel = "Mostrar o botão do minimapa",
    appearHeader = "Aparência",
    iconSize = "Tamanho dos ícones", levelSize = "Tamanho do nível da chave", yOffset = "Posição vertical", bgAlpha = "Opacidade do fundo",
    showAbbr = "Mostrar a abreviação da masmorra", showScore = "Mostrar a pontuação",
    previewLabel = "Prévia ao vivo",
    previewDesc  = "A barra aparece como prévia no topo deste painel. A posição vertical só vale para a janela real.",
    reset = "Redefinir aparência",
    mmLeft = "Clique esquerdo: abrir as configurações", mmRight = "Clique direito: mostrar ou ocultar a barra", mmDrag = "Arrastar: mover o botão",
}
local T = Translator(SETTINGS_TEXT, SETTINGS_TEXT.enUS)

-- Textes de la fenêtre de réglages, des commandes et des rappels (EN, FR, DE, ES, PT)
local STRINGS = {
    enUS = {
        language = "Language", langAuto = "Auto (game)",
        helpIds = "list the season dungeon IDs (for translations)", colName = "Character", colScore = "Score", colDone = "Runs", colKey = "Keystone",
        lightTheme = "Light theme", opacity = "Window opacity",
        close = "Close", general = "General", automation = "Automation", about = "About",
        vaultToggle = "Show Great Vault progress", keyToggle = "Show your current keystone",
        winSize = "Window size", accent = "Accent color", autoKey = "Auto-insert keystone",
        reminders = "Login reminders and vault alert",
        author = "Author: ", reportBug = "Report a bug", copyHint = "Click a field, then Ctrl+C to copy the link.",
        data = "Data", resetHint = "Erases your settings, rerolls and history, then reloads the UI.", resetBtn = "Reset data",
        resetConfirm = "M+ Overview: erase all settings and data, then reload the UI?",
        debugBtn = "Copy debug info", debugTitle = "Debug info", debugHint = "Press Ctrl+C, then paste it into your GitHub issue.",
        keyWord = "Key", keyNone = "none", vaultWord = "Great Vault", world = "World",
        noKeystone = "no keystone", noChars = "no characters saved yet",
        vaultWaiting = "Great Vault rewards are waiting for you!", keyNotRun = "key not run yet this week: ",
        slotUnlocked = "new Great Vault slot unlocked!", commands = "commands",
        helpBase = "show / hide the bar", helpConfig = "open the settings", helpKey = "your current keystone",
        helpVault = "Great Vault progress", helpReroll = "score and keystone of your characters",
        helpSign = "auto sign-up", helpQueue = "auto-accept queues", helpAuto = "auto-accept invites",
        helpWelcome = "welcome window", helpDebug = "debug info for bug reports", helpHelp = "this list",
        welcomeTitle = "Welcome to M+ Overview",
        welcomeIntro = "Your best Mythic+ keys below the Dungeons & Raids window. Open the settings with /mpo config.",
        tabsHeader = "The tabs", commandsHeader = "Commands",
        tabGeneral = "bar, minimap, window size, color", tabAutomation = "sign-up, accept, keystone, roles",
        tabAppearance = "bar sizes and background, live preview", tabRerolls = "score and keystone of your characters",
        tabNotes = "what's new", tabAbout = "version, links, reset",
        openSettings = "Open settings", gotIt = "Got it",
        bindSettings = "Open the settings",
    },
    frFR = {
        language = "Langue", langAuto = "Auto (jeu)",
        helpIds = "liste les ID des donjons (traductions)", colName = "Personnage", colScore = "Score", colDone = "Faites", colKey = "Clé",
        lightTheme = "Thème clair", opacity = "Opacité de la fenêtre",
        close = "Fermer", general = "Général", automation = "Automatisation", about = "À propos",
        vaultToggle = "Afficher la progression du Grand coffre", keyToggle = "Afficher ta clé actuelle",
        winSize = "Taille de la fenêtre", accent = "Couleur d'accent", autoKey = "Insérer la clé automatiquement",
        reminders = "Rappels à la connexion et alerte du coffre",
        author = "Auteur : ", reportBug = "Signaler un bug", copyHint = "Clique dans le champ puis Ctrl+C pour copier le lien.",
        data = "Données", resetHint = "Efface tes réglages, tes rerolls et l'historique, puis recharge l'interface.", resetBtn = "Réinitialiser les données",
        resetConfirm = "M+ Overview : effacer tous les réglages et toutes les données, puis recharger l'interface ?",
        debugBtn = "Copier les infos de debug", debugTitle = "Infos de debug", debugHint = "Appuie sur Ctrl+C, puis colle le texte dans ton issue GitHub.",
        keyWord = "Clé", keyNone = "aucune", vaultWord = "Grand coffre", world = "Monde",
        noKeystone = "aucune clé", noChars = "aucun reroll enregistré",
        vaultWaiting = "des récompenses du Grand coffre t'attendent !", keyNotRun = "clé pas encore faite cette semaine : ",
        slotUnlocked = "nouvelle case du Grand coffre débloquée !", commands = "commandes",
        helpBase = "affiche / cache la barre", helpConfig = "ouvre les réglages", helpKey = "ta clé actuelle",
        helpVault = "progression du Grand coffre", helpReroll = "score et clé de tes rerolls",
        helpSign = "inscription automatique", helpQueue = "acceptation auto des files", helpAuto = "acceptation auto des invitations",
        helpWelcome = "fenêtre d'accueil", helpDebug = "infos de debug pour les rapports de bug", helpHelp = "cette liste",
        welcomeTitle = "Bienvenue dans M+ Overview",
        welcomeIntro = "Tes meilleures clés M+ sous la fenêtre Donjons & Raids. Ouvre les réglages avec /mpo config.",
        tabsHeader = "Les onglets", commandsHeader = "Les commandes",
        tabGeneral = "barre, minimap, taille de la fenêtre, couleur", tabAutomation = "inscription, acceptation, clé, rôles",
        tabAppearance = "tailles et fond de la barre, aperçu en direct", tabRerolls = "score et clé de tes personnages",
        tabNotes = "les nouveautés", tabAbout = "version, liens, remise à zéro",
        openSettings = "Ouvrir les réglages", gotIt = "Compris",
        bindSettings = "Ouvrir les réglages",
    },
    deDE = {
        language = "Sprache", langAuto = "Auto (Spiel)",
        helpIds = "Dungeon-IDs auflisten (Übersetzungen)", colName = "Charakter", colScore = "Wertung", colDone = "Erledigt", colKey = "Schlüssel",
        lightTheme = "Helles Design", opacity = "Fenster-Deckkraft",
        close = "Schließen", general = "Allgemein", automation = "Automatik", about = "Über",
        vaultToggle = "Fortschritt der Großen Schatzkammer anzeigen", keyToggle = "Aktuellen Schlüsselstein anzeigen",
        winSize = "Fenstergröße", accent = "Akzentfarbe", autoKey = "Schlüsselstein automatisch einsetzen",
        reminders = "Erinnerungen beim Anmelden und Schatzkammer-Hinweis",
        author = "Autor: ", reportBug = "Fehler melden", copyHint = "Feld anklicken, dann Strg+C, um den Link zu kopieren.",
        data = "Daten", resetHint = "Löscht deine Einstellungen, Zweitcharaktere und den Verlauf und lädt die Oberfläche neu.", resetBtn = "Daten zurücksetzen",
        resetConfirm = "M+ Overview: Alle Einstellungen und Daten löschen und die Oberfläche neu laden?",
        debugBtn = "Debug-Infos kopieren", debugTitle = "Debug-Infos", debugHint = "Drücke Strg+C und füge den Text in dein GitHub-Issue ein.",
        keyWord = "Schlüssel", keyNone = "keiner", vaultWord = "Große Schatzkammer", world = "Welt",
        noKeystone = "kein Schlüsselstein", noChars = "noch keine Charaktere gespeichert",
        vaultWaiting = "Belohnungen aus der Großen Schatzkammer warten auf dich!", keyNotRun = "Schlüssel diese Woche noch nicht gelaufen: ",
        slotUnlocked = "neuer Platz in der Großen Schatzkammer freigeschaltet!", commands = "Befehle",
        helpBase = "Leiste ein-/ausblenden", helpConfig = "Einstellungen öffnen", helpKey = "dein aktueller Schlüsselstein",
        helpVault = "Fortschritt der Großen Schatzkammer", helpReroll = "Wertung und Schlüsselstein deiner Charaktere",
        helpSign = "automatische Anmeldung", helpQueue = "Warteschlangen automatisch annehmen", helpAuto = "Einladungen automatisch annehmen",
        helpWelcome = "Willkommensfenster", helpDebug = "Debug-Infos für Fehlermeldungen", helpHelp = "diese Liste",
        welcomeTitle = "Willkommen bei M+ Overview",
        welcomeIntro = "Deine besten Mythisch+-Schlüssel unter dem Dungeonbrowser. Öffne die Einstellungen mit /mpo config.",
        tabsHeader = "Die Tabs", commandsHeader = "Befehle",
        tabGeneral = "Leiste, Minikarte, Fenstergröße, Farbe", tabAutomation = "Anmeldung, Annahme, Schlüsselstein, Rollen",
        tabAppearance = "Größen und Hintergrund der Leiste, Vorschau", tabRerolls = "Wertung und Schlüsselstein deiner Charaktere",
        tabNotes = "Neuigkeiten", tabAbout = "Version, Links, Zurücksetzen",
        openSettings = "Einstellungen öffnen", gotIt = "Verstanden",
        bindSettings = "Einstellungen öffnen",
    },
    esES = {
        language = "Idioma", langAuto = "Auto (juego)",
        helpIds = "lista los ID de mazmorras (traducciones)", colName = "Personaje", colScore = "Puntuación", colDone = "Hechas", colKey = "Piedra",
        lightTheme = "Tema claro", opacity = "Opacidad de la ventana",
        close = "Cerrar", general = "General", automation = "Automatización", about = "Acerca de",
        vaultToggle = "Mostrar el progreso de la Gran Cámara", keyToggle = "Mostrar tu piedra angular actual",
        winSize = "Tamaño de la ventana", accent = "Color de acento", autoKey = "Insertar la piedra angular automáticamente",
        reminders = "Recordatorios al conectar y aviso de la cámara",
        author = "Autor: ", reportBug = "Informar de un error", copyHint = "Haz clic en el campo y pulsa Ctrl+C para copiar el enlace.",
        data = "Datos", resetHint = "Borra tus ajustes, tus personajes secundarios y el historial, y recarga la interfaz.", resetBtn = "Restablecer datos",
        resetConfirm = "M+ Overview: ¿borrar todos los ajustes y datos y recargar la interfaz?",
        debugBtn = "Copiar datos de depuración", debugTitle = "Datos de depuración", debugHint = "Pulsa Ctrl+C y pega el texto en tu issue de GitHub.",
        keyWord = "Piedra", keyNone = "ninguna", vaultWord = "Gran Cámara", world = "Mundo",
        noKeystone = "sin piedra angular", noChars = "aún no hay personajes guardados",
        vaultWaiting = "¡Te esperan recompensas de la Gran Cámara!", keyNotRun = "piedra aún sin usar esta semana: ",
        slotUnlocked = "¡nueva ranura de la Gran Cámara desbloqueada!", commands = "comandos",
        helpBase = "mostrar u ocultar la barra", helpConfig = "abrir los ajustes", helpKey = "tu piedra angular actual",
        helpVault = "progreso de la Gran Cámara", helpReroll = "puntuación y piedra de tus personajes",
        helpSign = "inscripción automática", helpQueue = "aceptar colas automáticamente", helpAuto = "aceptar invitaciones automáticamente",
        helpWelcome = "ventana de bienvenida", helpDebug = "datos de depuración para informes de errores", helpHelp = "esta lista",
        welcomeTitle = "Te damos la bienvenida a M+ Overview",
        welcomeIntro = "Tus mejores piedras de Mítico+ bajo el buscador de mazmorras. Abre los ajustes con /mpo config.",
        tabsHeader = "Las pestañas", commandsHeader = "Comandos",
        tabGeneral = "barra, minimapa, tamaño de ventana, color", tabAutomation = "inscripción, aceptación, piedra, roles",
        tabAppearance = "tamaños y fondo de la barra, vista previa", tabRerolls = "puntuación y piedra de tus personajes",
        tabNotes = "novedades", tabAbout = "versión, enlaces, restablecer",
        openSettings = "Abrir ajustes", gotIt = "Entendido",
        bindSettings = "Abrir los ajustes",
    },
    ptBR = {
        language = "Idioma", langAuto = "Auto (jogo)",
        helpIds = "lista os IDs das masmorras (traduções)", colName = "Personagem", colScore = "Pontuação", colDone = "Feitas", colKey = "Chave",
        lightTheme = "Tema claro", opacity = "Opacidade da janela",
        close = "Fechar", general = "Geral", automation = "Automação", about = "Sobre",
        vaultToggle = "Mostrar o progresso do Grande Cofre", keyToggle = "Mostrar sua chave atual",
        winSize = "Tamanho da janela", accent = "Cor de destaque", autoKey = "Inserir a chave automaticamente",
        reminders = "Lembretes ao entrar e aviso do cofre",
        author = "Autor: ", reportBug = "Relatar um erro", copyHint = "Clique no campo e use Ctrl+C para copiar o link.",
        data = "Dados", resetHint = "Apaga suas configurações, seus personagens secundários e o histórico, e recarrega a interface.", resetBtn = "Redefinir dados",
        resetConfirm = "M+ Overview: apagar todas as configurações e dados e recarregar a interface?",
        debugBtn = "Copiar dados de depuração", debugTitle = "Dados de depuração", debugHint = "Use Ctrl+C e cole o texto na sua issue do GitHub.",
        keyWord = "Chave", keyNone = "nenhuma", vaultWord = "Grande Cofre", world = "Mundo",
        noKeystone = "sem chave", noChars = "nenhum personagem salvo ainda",
        vaultWaiting = "Há recompensas do Grande Cofre esperando por você!", keyNotRun = "chave ainda não feita nesta semana: ",
        slotUnlocked = "novo espaço do Grande Cofre desbloqueado!", commands = "comandos",
        helpBase = "mostrar ou ocultar a barra", helpConfig = "abrir as configurações", helpKey = "sua chave atual",
        helpVault = "progresso do Grande Cofre", helpReroll = "pontuação e chave dos seus personagens",
        helpSign = "inscrição automática", helpQueue = "aceitar filas automaticamente", helpAuto = "aceitar convites automaticamente",
        helpWelcome = "janela de boas-vindas", helpDebug = "dados de depuração para relatar erros", helpHelp = "esta lista",
        welcomeTitle = "Boas-vindas ao M+ Overview",
        welcomeIntro = "Suas melhores chaves de Mítico+ abaixo do Localizador de masmorras. Abra as configurações com /mpo config.",
        tabsHeader = "As abas", commandsHeader = "Comandos",
        tabGeneral = "barra, minimapa, tamanho da janela, cor", tabAutomation = "inscrição, aceitação, chave, funções",
        tabAppearance = "tamanhos e fundo da barra, prévia ao vivo", tabRerolls = "pontuação e chave dos seus personagens",
        tabNotes = "novidades", tabAbout = "versão, links, redefinir",
        openSettings = "Abrir configurações", gotIt = "Entendi",
        bindSettings = "Abrir as configurações",
    },
}
STRINGS.esMX = STRINGS.esES
local S = Translator(STRINGS, STRINGS.enUS)


local bar
local cells = {}

-- Abréviations personnalisées (optionnel) : [mapID] = "ABR"
local OVERRIDES = {}

local SKIP = { ["the"] = true }

local function Abbrev(mapID, name)
    if OVERRIDES[mapID] then return OVERRIDES[mapID] end
    name = name:gsub("[%-:']", " ")
    local letters = {}
    for word in name:gmatch("%S+") do
        if not SKIP[word:lower()] then
            local first = word:match("^[%z\1-\127\194-\244][\128-\191]*")
            if first then letters[#letters + 1] = first:upper() end
        end
    end
    if #letters <= 1 then
        return (name:gsub("%s", ""):sub(1, 3)):upper()
    end
    return table.concat(letters):sub(1, 4)
end

local function ScoreColor(score, overall)
    if score and score > 0 then
        local fn = overall and C_ChallengeMode.GetDungeonScoreRarityColor
                           or C_ChallengeMode.GetSpecificDungeonScoreRarityColor
        if fn then
            local c = fn(score)
            if c then return c.r, c.g, c.b end
        end
        return 1, 1, 1
    end
    return 0.5, 0.5, 0.5
end

local function GetRunInfo(mapID)
    local level, score, overtime, duration = 0, 0, false, nil

    if C_MythicPlus.GetSeasonBestAffixScoreInfoForMap then
        local affixScores, overall = C_MythicPlus.GetSeasonBestAffixScoreInfoForMap(mapID)
        if affixScores then
            for _, info in ipairs(affixScores) do
                if (info.score or 0) >= score and (info.level or 0) > 0 then
                    level    = info.level
                    score    = info.score or 0
                    overtime = info.overTime and true or false
                    duration = info.durationSec
                end
            end
        end
        if overall and overall > score then score = overall end
    end

    if level == 0 and C_MythicPlus.GetSeasonBestForMap then
        local inTime, overTime = C_MythicPlus.GetSeasonBestForMap(mapID)
        local best = inTime or overTime
        if best then
            level    = best.level or 0
            score    = best.dungeonScore or 0
            overtime = (inTime == nil)
            duration = best.durationSec
        end
    end

    return level, score, overtime, duration
end

-- Mise en page (dépend des réglages) + aperçu en direct
local preview = false
local previewAnchor

local function CellHeight()
    local levelSize = Get("levelSize")
    local h = 6 + Get("iconSize") + 3 + levelSize + 4
    if Get("showAbbr") then h = h + 16 end
    if Get("showScore") then h = h + math.max(9, math.floor(levelSize * 0.6)) + 2 end
    return h
end

local function LayoutCell(c)
    local showAbbr, showScore = Get("showAbbr"), Get("showScore")
    local size, levelSize = Get("iconSize"), Get("levelSize")
    c:SetHeight(CellHeight())

    c.abbr:ClearAllPoints()
    c.abbr:SetPoint("TOP", 0, -4)
    c.abbr:SetShown(showAbbr)

    c.icon:ClearAllPoints()
    c.icon:SetSize(size, size)
    if showAbbr then
        c.icon:SetPoint("TOP", c.abbr, "BOTTOM", 0, -2)
    else
        c.icon:SetPoint("TOP", 0, -4)
    end

    c.level:SetFont(STANDARD_TEXT_FONT, levelSize, "OUTLINE")
    c.level:ClearAllPoints()
    c.level:SetPoint("TOP", c.icon, "BOTTOM", 0, -1)

    c.score:SetFont(STANDARD_TEXT_FONT, math.max(9, math.floor(levelSize * 0.6)), "OUTLINE")
    c.score:ClearAllPoints()
    c.score:SetPoint("TOP", c.level, "BOTTOM", 0, 0)
    c.score:SetShown(showScore)
end

local function PositionBar()
    if not bar then return end
    local yo = Get("yOffset")
    bar:ClearAllPoints()
    if preview and previewAnchor then
        bar:SetParent(previewAnchor)
        bar:SetFrameStrata(previewAnchor:GetFrameStrata())
        bar:SetFrameLevel(previewAnchor:GetFrameLevel() + 2)
        bar:SetPoint("TOPLEFT", previewAnchor, "TOPLEFT", 8, -8)
        bar:SetPoint("TOPRIGHT", previewAnchor, "TOPRIGHT", -8, -8)
        bar:Show()
    else
        bar:SetParent(PVEFrame)
        bar:SetFrameStrata(PVEFrame:GetFrameStrata())
        bar:SetPoint("TOPLEFT", PVEFrame, "BOTTOMLEFT", 0, yo)
        bar:SetPoint("TOPRIGHT", PVEFrame, "BOTTOMRIGHT", 0, yo)
        bar:SetShown(MPlusOverviewDB.showBar ~= false)
    end
end

local function ApplyLayout()
    if not bar then return end
    PositionBar()
    for _, c in ipairs(cells) do LayoutCell(c) end
    bar:SetHeight(CellHeight())
    bar.bg:SetColorTexture(0.03, 0.03, 0.05, Get("bgAlpha"))
    if previewAnchor then
        previewAnchor:SetHeight(preview and (CellHeight() + 16) or 1)
        previewAnchor.bg:SetShown(preview and true or false)
    end
end

local function SetPreview(on)
    if preview == on then return end
    preview = on
    if not bar then return end
    ApplyLayout()
    if bar.Refresh then bar:Refresh() end
    ApplyLayout()
end

local function CreateCell(i)
    local c = CreateFrame("Frame", nil, bar)
    c:EnableMouse(true)

    c.abbr = c:CreateFontString(nil, "OVERLAY")
    c.abbr:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    c.abbr:SetPoint("TOP", 0, -4)
    c.abbr:SetTextColor(1, 0.82, 0)

    c.icon = c:CreateTexture(nil, "ARTWORK")
    c.icon:SetPoint("TOP", c.abbr, "BOTTOM", 0, -2)
    c.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    c.level = c:CreateFontString(nil, "OVERLAY")
    c.level:SetFont(STANDARD_TEXT_FONT, 20, "OUTLINE")
    c.level:SetPoint("TOP", c.icon, "BOTTOM", 0, -1)

    c.score = c:CreateFontString(nil, "OVERLAY")
    c.score:SetFont(STANDARD_TEXT_FONT, 12, "OUTLINE")
    c.score:SetPoint("TOP", c.level, "BOTTOM", 0, 0)

    c:SetScript("OnEnter", function(self)
        if not self.mapID then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(self.fullName or "", 1, 1, 1)
        if self.runLevel and self.runLevel > 0 then
            local r, g, b = ScoreColor(self.runScore)
            GameTooltip:AddDoubleLine(L.best, "+" .. self.runLevel, 0.8, 0.8, 0.8, r, g, b)
            GameTooltip:AddDoubleLine(L.score, tostring(math.floor(self.runScore + 0.5)), 0.8, 0.8, 0.8, r, g, b)
            if self.runDuration then
                GameTooltip:AddDoubleLine(L.time, SecondsToClock(self.runDuration), 0.8, 0.8, 0.8, 1, 1, 1)
            end
            if self.runOvertime then
                GameTooltip:AddLine(L.overtime, 1, 0.3, 0.3)
            else
                GameTooltip:AddLine(L.timed, 0.3, 1, 0.3)
            end
        else
            GameTooltip:AddLine(L.none, 0.6, 0.6, 0.6)
        end
        GameTooltip:Show()
    end)
    c:SetScript("OnLeave", GameTooltip_Hide)

    LayoutCell(c)
    cells[i] = c
    return c
end

local function BuildBar()
    if bar or not PVEFrame then return end

    bar = CreateFrame("Frame", "MPlusOverviewFrame", PVEFrame)

    bar.bg = bar:CreateTexture(nil, "BACKGROUND")
    bar.bg:SetAllPoints()

    bar:SetScript("OnShow", function() if bar.Refresh then bar:Refresh() end end)
    bar:SetScript("OnSizeChanged", function(self, w)
        if self.Refresh and w ~= self._w then self._w = w; self:Refresh() end
    end)
    ApplyLayout()
end

function MPlusOverview_Refresh()
    if not bar then return end
    bar:Refresh()
end

local function Refresh()
    if not bar then return end

    local maps = C_ChallengeMode.GetMapTable() or {}
    local n = #maps
    local cw = (bar:GetWidth() - LEFT_W) / math.max(n, 1)

    -- Tri : clés dans les temps d'abord (niveau puis score décroissants),
    -- ensuite les clés hors délai, enfin les donjons sans clé
    local list = {}
    for i = 1, n do
        local mapID = maps[i]
        local level, score, overtime, duration = GetRunInfo(mapID)
        local rank = (level > 0 and not overtime) and 1 or (level > 0 and 2 or 3)
        list[i] = { mapID = mapID, level = level, score = score, overtime = overtime, duration = duration, rank = rank, order = i }
    end
    table.sort(list, function(a, b)
        if a.rank ~= b.rank then return a.rank < b.rank end
        if a.level ~= b.level then return a.level > b.level end
        if a.score ~= b.score then return a.score > b.score end
        return a.order < b.order
    end)

    for i = 1, math.max(n, #cells) do
        local c = cells[i] or CreateCell(i)
        local entry = list[i]
        local mapID = entry and entry.mapID
        if mapID then
            local name, _, _, texture, bgTexture = C_ChallengeMode.GetMapUIInfo(mapID)
            local level, score, overtime, duration = entry.level, entry.score, entry.overtime, entry.duration

            c:ClearAllPoints()
            c:SetPoint("TOPLEFT", bar, "TOPLEFT", LEFT_W + (i - 1) * cw, 0)
            c:SetWidth(cw)

            c.mapID, c.fullName = mapID, name
            c.runLevel, c.runScore, c.runOvertime, c.runDuration = level, score, overtime, duration

            c.abbr:SetText(Abbrev(mapID, name or "?"))
            c.icon:SetTexture(texture)

            if level > 0 then
                c.level:SetText(level)
                if overtime then
                    c.level:SetTextColor(0.7, 0.3, 0.3)
                    c.score:SetTextColor(0.7, 0.3, 0.3)
                else
                    c.level:SetTextColor(ScoreColor(score))
                    c.score:SetTextColor(ScoreColor(score))
                end
                c.score:SetText(math.floor(score + 0.5))
            else
                c.level:SetText("-")
                c.level:SetTextColor(0.5, 0.5, 0.5)
                c.score:SetText("")
            end
            c:Show()
        else
            c:Hide()
        end
    end
end

-- Auto-sign : clic sur un groupe = inscription directe avec tes rôles déjà choisis
-- (saute la fenêtre de rôle). Maintiens Maj (Shift) en cliquant pour l'ignorer.
local hooked, autoSigning = false, false

local function ApplyPreferredRoles(dialog)
    local r = MPlusOverviewDB.roles
    if not r or not (r.tank or r.healer or r.dps) then return end
    local canTank, canHeal, canDps = UnitGetAvailableRoles("player")
    local t, h, d = r.tank and canTank, r.healer and canHeal, r.dps and canDps
    if not (t or h or d) then return end
    local function set(btn, v)
        if btn and btn.CheckButton then btn.CheckButton:SetChecked(v and true or false) end
    end
    set(dialog.TankButton, t)
    set(dialog.HealerButton, h)
    set(dialog.DamagerButton, d)
    if LFGListApplicationDialog_UpdateValidState then LFGListApplicationDialog_UpdateValidState(dialog) end
end

local function InstallHooks()
    if hooked then return end
    if not (LFGListSearchEntry_OnClick and LFGListApplicationDialog_Show) then return end
    hooked = true

    hooksecurefunc("LFGListSearchEntry_OnClick", function(self, button)
        if not MPlusOverviewDB.autoSign then return end
        if button ~= "LeftButton" or IsShiftKeyDown() then return end
        local panel = LFGListFrame and LFGListFrame.SearchPanel
        if not panel or not self.resultID then return end
        if LFGListSearchPanelUtil_CanSelectResult and not LFGListSearchPanelUtil_CanSelectResult(self.resultID) then return end
        if panel.selectedResult ~= self.resultID and LFGListSearchPanel_SelectResult then
            LFGListSearchPanel_SelectResult(panel, self.resultID)
        end
        if panel.SignUpButton and panel.SignUpButton:IsEnabled() then
            autoSigning = true
            LFGListSearchPanel_SignUp(panel)
            autoSigning = false
        end
    end)

    hooksecurefunc("LFGListApplicationDialog_Show", function(dialog)
        if not autoSigning then return end
        if dialog then ApplyPreferredRoles(dialog) end
        if dialog and dialog.SignUpButton and dialog.SignUpButton:IsEnabled() then
            dialog.SignUpButton:Click()
        end
    end)
end

local SetMinimapShown
-- Liens affichés dans l'onglet « À propos » (modifie-les ici)
local LINK_GITHUB = "https://github.com/VreziTW/MPlusOverview"
local LINK_CURSE = "https://www.curseforge.com/wow/addons/m-overview"
-- Liens en bas de la fenêtre (remplis l'adresse ; une adresse vide cache le bouton)
local SOCIAL = {
    { "Twitch",  "https://www.twitch.tv/vrezitw", { 0.57, 0.27, 1.0 } },
    { "Discord", "https://discord.gg/3pRH4SaQHt", { 0.35, 0.40, 0.96 } },
    { "YouTube", "https://www.youtube.com/@VreziTW", { 0.95, 0.10, 0.10 } },
    { "Web",     "https://vrezi.fr/", { 1.0, 0.74, 0.18 } },
}
-- Noms de donjons traduits selon la langue de l'addon : [mapID] = { enUS = "...", frFR = "...", ... }
-- Sans entrée, le nom donné par le jeu est utilisé. /mpo ids affiche les ID de la saison.
local DUNGEON_NAMES = {
    [249] = { enUS = "Kings' Rest", frFR = "Repos des rois", deDE = "Die Königsruh", esES = "Reposo de los Reyes", ptBR = "Repouso do Rei" },
    [250] = { enUS = "Temple of Sethraliss", frFR = "Temple de Sephraliss", deDE = "Der Tempel von Sethraliss", esES = "Templo de Sethraliss", ptBR = "Templo de Sethraliss" },
    [399] = { enUS = "Ruby Life Pools", frFR = "Bassins de l'Essence rubis", deDE = "Rubinlebensbecken", esES = "Estanques de Vida Rubí", ptBR = "Poços da Vida Rubi" },
    [584] = { enUS = "The Blinding Vale", frFR = "Le val Aveuglant", deDE = "Das blendende Tal", esES = "Valle Cegador", ptBR = "O Vale Ofuscante" },
    [585] = { enUS = "Voidscar Arena", frFR = "Arène de la Cicatrice du Vide", deDE = "Arena der Leerennarbe", esES = "Arena Lacravacua", ptBR = "Arena da Chaga do Caos" },
    [586] = { enUS = "Den of Nalorakk", frFR = "Antre de Nalorakk", deDE = "Nalorakks Bau", esES = "Guarida de Nalorakk", ptBR = "Covil da Nalorakk" },
    [587] = { enUS = "Murder Row", frFR = "Allée du meurtre", deDE = "Mördergasse", esES = "Frontal de la Muerte", ptBR = "Travessa do Assassino" },
    [588] = { enUS = "Altar of Fangs", frFR = "Autel des crochets", deDE = "Altar der Fänge", esES = "Altar de los Colmillos", ptBR = "Altar das Presas" },
}
local function DungeonName(mapID)
    local names = DUNGEON_NAMES[mapID]
    return (names and names[Lang()]) or C_ChallengeMode.GetMapUIInfo(mapID) or "?"
end

local LINK_ISSUES = "https://github.com/VreziTW/MPlusOverview/issues"

StaticPopupDialogs["MPLUSOVERVIEW_RESET"] = {
    text = S.resetConfirm,
    button1 = YES,
    button2 = NO,
    OnAccept = function()
        for k in pairs(MPlusOverviewDB) do MPlusOverviewDB[k] = nil end
        ReloadUI()
    end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

local function GetAccent()
    if MPlusOverviewDB.accentClass then
        local col = RAID_CLASS_COLORS[select(2, UnitClass("player"))]
        if col then return { col.r, col.g, col.b } end
    end
    return MPlusOverviewDB.accent or { 1, 0.74, 0.18 }
end

-- Infos de debug : version, jeu, langue, réglages modifiés
local function DebugLines()
    local gameVersion, build, _, toc = GetBuildInfo()
    local lines = {
        "M+ Overview " .. (C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "?"),
        "WoW " .. gameVersion .. " (build " .. build .. ", interface " .. toc .. ")",
        "Locale: " .. GetLocale() .. " (addon: " .. Lang() .. ")",
    }
    local keys = {}
    for k, v in pairs(MPlusOverviewDB) do
        if type(v) ~= "table" and k ~= "welcomed" then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = k .. "=" .. tostring(MPlusOverviewDB[k]) end
    local accent = MPlusOverviewDB.accentClass and "class" or (MPlusOverviewDB.accent and "custom" or "default")
    lines[#lines + 1] = "Accent: " .. accent
    lines[#lines + 1] = "Settings: " .. (#parts > 0 and table.concat(parts, ", ") or "defaults")
    local n = 0
    for _ in pairs(MPlusOverviewDB.chars or {}) do n = n + 1 end
    lines[#lines + 1] = "Saved characters: " .. n
    return lines
end

-- Thèmes de la fenêtre de réglages (sombre / clair)
local PAL = {
    dark = {
        bg = { 0.06, 0.06, 0.075, 0.98 }, side = { 0.035, 0.035, 0.045 }, row = { 1, 1, 1, 0.035 },
        field = { 1, 1, 1, 0.06 }, btn = { 0.07, 0.07, 0.09 }, btnHover = { 0.17, 0.17, 0.2 },
        track = { 0.25, 0.25, 0.28 }, line = { 0.28, 0.28, 0.32 },
        text = { 0.92, 0.92, 0.94 }, sub = { 0.6, 0.6, 0.66 },
    },
    light = {
        bg = { 0.95, 0.95, 0.96, 0.98 }, side = { 0.87, 0.87, 0.9 }, row = { 0, 0, 0, 0.05 },
        field = { 0, 0, 0, 0.08 }, btn = { 0.98, 0.98, 0.99 }, btnHover = { 0.86, 0.86, 0.91 },
        track = { 0.7, 0.7, 0.74 }, line = { 0.7, 0.7, 0.74 },
        text = { 0.1, 0.1, 0.12 }, sub = { 0.38, 0.38, 0.42 },
    },
}
local function Pal() return PAL[MPlusOverviewDB.light and "light" or "dark"] end

local win

local function OpenSettings()
    if win then win:SetShown(not win:IsShown()) end
end

local function BuildSettings()
    if win then return end
    local saved = GetAccent()
    local GOLD = { saved[1], saved[2], saved[3] } -- couleur d'accent
    local tinted = {}
    local themed = {} -- éléments qui changent avec le thème
    local RECT_ROLES = {
        ["0.060,0.060,0.075"] = "bg", ["0.035,0.035,0.045"] = "side", ["0.070,0.070,0.090"] = "btn",
        ["0.250,0.250,0.280"] = "track", ["0.280,0.280,0.320"] = "line",
    }
    local TEXT_ROLES = { ["0.920,0.920,0.940"] = "text", ["0.600,0.600,0.660"] = "sub", ["0.500,0.500,0.550"] = "sub" }
    local function IsAccent(r, g, b) return r == GOLD[1] and g == GOLD[2] and b == GOLD[3] end

    local function Rect(p, r, g, b, a, layer)
        local t = p:CreateTexture(nil, layer or "BACKGROUND")
        t:SetColorTexture(r, g, b, a or 1)
        if IsAccent(r, g, b) then
            tinted[#tinted + 1] = function() t:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], a or 1) end
        end
        local role
        if r == 1 and g == 1 and b == 1 then
            role = (a == 0.035 and "row") or (a == 0.06 and "field") or nil
        else
            role = RECT_ROLES[string.format("%.3f,%.3f,%.3f", r, g, b)]
        end
        if role then
            themed[#themed + 1] = function()
                local c = Pal()[role]
                t:SetColorTexture(c[1], c[2], c[3], c[4] or a or 1)
            end
        end
        return t
    end
    local function Text(p, str, size, r, g, b)
        local fs = p:CreateFontString(nil, "OVERLAY")
        fs:SetFont(STANDARD_TEXT_FONT, size or 12, "")
        fs:SetTextColor(r or 0.92, g or 0.92, b or 0.94)
        fs:SetJustifyH("LEFT")
        fs:SetText(str)
        if IsAccent(r, g, b) then
            tinted[#tinted + 1] = function() fs:SetTextColor(GOLD[1], GOLD[2], GOLD[3]) end
        end
        local role = (r == nil and "text") or TEXT_ROLES[string.format("%.3f,%.3f,%.3f", r, g, b)]
        if role then
            themed[#themed + 1] = function()
                local c = Pal()[role]
                fs:SetTextColor(c[1], c[2], c[3])
            end
        end
        return fs
    end
    local function Button(p, label, w, onClick)
        local b = CreateFrame("Button", nil, p)
        b:SetSize(w, 28)
        Rect(b, GOLD[1], GOLD[2], GOLD[3], 0.6):SetAllPoints()
        local bg = Rect(b, 0.07, 0.07, 0.09, 1, "BORDER")
        bg:SetPoint("TOPLEFT", 1, -1)
        bg:SetPoint("BOTTOMRIGHT", -1, 1)
        Text(b, label):SetPoint("CENTER")
        b:SetScript("OnEnter", function() local c = Pal().btnHover; bg:SetColorTexture(c[1], c[2], c[3]) end)
        b:SetScript("OnLeave", function() local c = Pal().btn; bg:SetColorTexture(c[1], c[2], c[3]) end)
        b:SetScript("OnClick", onClick)
        return b
    end

    -- Fenêtre
    win = CreateFrame("Frame", "MPlusOverviewSettings", UIParent)
    win:Hide()
    win:SetSize(760, 540)
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetClampedToScreen(true)
    win:SetMovable(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    tinsert(UISpecialFrames, "MPlusOverviewSettings") -- Échap ferme la fenêtre
    local winBg = Rect(win, 0.06, 0.06, 0.075, 0.98)
    winBg:SetAllPoints()

    local side = Rect(win, 0.035, 0.035, 0.045, 1, "BORDER")
    side:SetPoint("TOPLEFT")
    side:SetPoint("BOTTOMRIGHT", win, "BOTTOMLEFT", 180, 0)
    Text(win, "M+ Overview", 18, GOLD[1], GOLD[2], GOLD[3]):SetPoint("TOPLEFT", 18, -22)
    local ver = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")
    Text(win, ver and ("v" .. ver) or "", 10, 0.5, 0.5, 0.55):SetPoint("BOTTOMLEFT", 18, 14)

    Button(win, "X", 28, function() win:Hide() end):SetPoint("TOPRIGHT", -12, -12)
    Button(win, "Reload UI", 130, function() ReloadUI() end):SetPoint("BOTTOMLEFT", 196, 12)
    Button(win, S.close, 130, function() win:Hide() end):SetPoint("BOTTOMRIGHT", -16, 12)

    local pages, tabs, refreshers, roleToggles = {}, {}, {}, {}
    local current = 1

    local function RefreshAll()
        for _, fn in ipairs(refreshers) do fn() end
    end
    local function ApplyOpacity()
        local c = Pal()
        local o = (MPlusOverviewDB.winOpacity or 100) / 100
        winBg:SetColorTexture(c.bg[1], c.bg[2], c.bg[3], o)
        side:SetColorTexture(c.side[1], c.side[2], c.side[3], o)
    end
    local function ApplyTheme()
        for _, fn in ipairs(themed) do fn() end
        ApplyOpacity()
        RefreshAll() -- redessine les interrupteurs
    end
    local function UpdatePreview()
        SetPreview(win:IsShown() and current == 3 and MPlusOverviewDB.noPreview ~= true)
    end
    local function ShowPage(i)
        current = i
        for k, page in ipairs(pages) do
            page:SetShown(k == i)
            tabs[k].sel:SetShown(k == i)
        end
        UpdatePreview()
    end

    local function Page(name, title)
        local i = #pages + 1
        local tab = CreateFrame("Button", nil, win)
        tab:SetSize(180, 36)
        tab:SetPoint("TOPLEFT", 0, -64 - (i - 1) * 38)
        tab.sel = Rect(tab, GOLD[1], GOLD[2], GOLD[3], 0.12, "ARTWORK")
        tab.sel:SetAllPoints()
        Text(tab, name, 13):SetPoint("LEFT", 18, 0)
        tab:SetScript("OnClick", function() ShowPage(i) end)
        tabs[i] = tab

        local page = CreateFrame("Frame", nil, win)
        page:SetPoint("TOPLEFT", 196, -16)
        page:SetPoint("BOTTOMRIGHT", -16, 52)
        Text(page, title, 20):SetPoint("TOPLEFT", 0, -6)
        pages[i] = page
        return page
    end

    local function Row(p, x, y, w, h, label)
        local row = CreateFrame("Frame", nil, p)
        row:SetPoint("TOPLEFT", x, y)
        row:SetSize(w, h)
        Rect(row, 1, 1, 1, 0.035):SetAllPoints()
        row.label = Text(row, label)
        return row
    end

    local function Toggle(p, x, y, w, label, get, set)
        local row = Row(p, x, y, w, 34, label)
        row.label:SetPoint("LEFT", 12, 0)
        row.label:SetWidth(w - 70)
        local b = CreateFrame("Button", nil, row)
        b:SetSize(38, 18)
        b:SetPoint("RIGHT", -10, 0)
        local track = Rect(b, 0.25, 0.25, 0.28)
        track:SetAllPoints()
        local knob = Rect(b, 1, 1, 1, 1, "ARTWORK")
        knob:SetSize(14, 14)
        local function draw()
            local on = get() and true or false
            if on then track:SetColorTexture(GOLD[1], GOLD[2], GOLD[3])
            else local c = Pal().track; track:SetColorTexture(c[1], c[2], c[3]) end
            knob:ClearAllPoints()
            knob:SetPoint("LEFT", on and 22 or 2, 0)
        end
        b:SetScript("OnClick", function() set(not get()); draw() end)
        refreshers[#refreshers + 1] = draw
        return b, row
    end

    local function DBToggle(p, y, label, key, desc)
        Toggle(p, 0, y, 548, label,
            function() return MPlusOverviewDB[key] end,
            function(v) MPlusOverviewDB[key] = v end)
        local d = Text(p, desc, 11, 0.6, 0.6, 0.66)
        d:SetPoint("TOPLEFT", 12, y - 40)
        d:SetWidth(520)
    end

    -- Page 1 : général
    local p = Page(S.general, S.general)
    Toggle(p, 0, -48, 548, T.barLabel,
        function() return MPlusOverviewDB.showBar ~= false end,
        function(v) MPlusOverviewDB.showBar = v; if bar then bar:SetShown(v) end end)
    Toggle(p, 0, -86, 548, T.minimapLabel,
        function() return not MPlusOverviewDB.minimapHide end,
        function(v) MPlusOverviewDB.minimapHide = not v; if SetMinimapShown then SetMinimapShown(v) end end)

    Toggle(p, 0, -124, 548, S.vaultToggle,
        function() return not MPlusOverviewDB.hideVault end,
        function(v) MPlusOverviewDB.hideVault = not v end)

    Toggle(p, 0, -162, 548, S.keyToggle,
        function() return not MPlusOverviewDB.hideKey end,
        function(v) MPlusOverviewDB.hideKey = not v end)

    -- Taille de la fenêtre
    local sizeRow = Row(p, 0, -208, 548, 36, S.winSize)
    sizeRow.label:SetPoint("LEFT", 12, 0)
    local sizeText = Text(sizeRow, "")
    sizeText:SetPoint("RIGHT", -50, 0)
    local function SetWindowScale(delta)
        local v = math.max(70, math.min(130, (MPlusOverviewDB.winScale or 100) + delta))
        MPlusOverviewDB.winScale = v
        win:SetScale(v / 100)
        sizeText:SetText(v .. "%")
    end
    Button(sizeRow, "-", 28, function() SetWindowScale(-10) end):SetPoint("RIGHT", -100, 0)
    Button(sizeRow, "+", 28, function() SetWindowScale(10) end):SetPoint("RIGHT", -10, 0)
    refreshers[#refreshers + 1] = function() SetWindowScale(0) end

    -- Couleur d'accent
    local colorRow = Row(p, 0, -248, 548, 36, S.accent)
    colorRow.label:SetPoint("LEFT", 12, 0)
    local cc = RAID_CLASS_COLORS[select(2, UnitClass("player"))]
    for i, c in ipairs({
        { cc and cc.r or 1, cc and cc.g or 1, cc and cc.b or 1, class = true },
        { 1, 0.74, 0.18 }, { 0, 0.8, 1 }, { 0.9, 0.25, 0.25 },
        { 0.25, 0.85, 0.45 }, { 0.65, 0.4, 1 }, { 1, 0.45, 0.7 },
    }) do
        local sw = CreateFrame("Button", nil, colorRow)
        sw:SetSize(22, 22)
        sw:SetPoint("RIGHT", -10 - (7 - i) * 30, 0)
        local t = sw:CreateTexture(nil, "ARTWORK")
        t:SetAllPoints()
        t:SetColorTexture(c[1], c[2], c[3])
        if c.class then
            local mark = Text(sw, "C", 12, 0, 0, 0)
            mark:SetPoint("CENTER")
        end
        sw:SetScript("OnClick", function()
            MPlusOverviewDB.accentClass = c.class
            MPlusOverviewDB.accent = (not c.class) and c or nil
            GOLD[1], GOLD[2], GOLD[3] = c[1], c[2], c[3]
            for _, fn in ipairs(tinted) do fn() end
            RefreshAll()
        end)
    end

    -- Langue : liste déroulante (s'applique après rechargement de l'interface)
    local langRow = Row(p, 0, -288, 548, 36, S.language)
    langRow.label:SetPoint("LEFT", 12, 0)
    local LANGS = {
        { nil, S.langAuto }, { "enUS", "English" }, { "frFR", "Français" },
        { "deDE", "Deutsch" }, { "esES", "Español" }, { "ptBR", "Português" },
    }
    local startLang = MPlusOverviewDB.lang
    local reloadBtn = Button(langRow, "Reload UI", 100, function() ReloadUI() end)
    reloadBtn:SetPoint("RIGHT", -224, 0)
    reloadBtn:Hide()

    local dropdown = CreateFrame("Button", nil, langRow)
    dropdown:SetSize(206, 26)
    dropdown:SetPoint("RIGHT", -10, 0)
    Rect(dropdown, 1, 1, 1, 0.06):SetAllPoints()
    local dropText = Text(dropdown, "", 12)
    dropText:SetPoint("LEFT", 10, 0)
    Text(dropdown, "v", 12, 0.6, 0.6, 0.66):SetPoint("RIGHT", -10, 0)

    -- zone invisible derrière la liste : un clic à côté la ferme
    local catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("FULLSCREEN_DIALOG")
    catcher:SetFrameLevel(100)
    catcher:Hide()

    local list = CreateFrame("Frame", nil, win)
    list:SetFrameStrata("FULLSCREEN_DIALOG")
    list:SetFrameLevel(110)
    list:SetSize(206, #LANGS * 28 + 8)
    list:SetPoint("TOPRIGHT", dropdown, "BOTTOMRIGHT", 0, -2)
    list:Hide()
    Rect(list, GOLD[1], GOLD[2], GOLD[3], 0.5):SetAllPoints()
    local listBg = Rect(list, 0.06, 0.06, 0.075, 1, "BORDER")
    listBg:SetPoint("TOPLEFT", 1, -1)
    listBg:SetPoint("BOTTOMRIGHT", -1, 1)
    list:SetScript("OnShow", function() catcher:Show() end)
    list:SetScript("OnHide", function() catcher:Hide() end)
    catcher:SetScript("OnClick", function() list:Hide() end)

    local entries = {}
    local function ShowLang()
        for i, l in ipairs(LANGS) do
            local on = (l[1] == MPlusOverviewDB.lang)
            entries[i].check:SetShown(on)
            if on then dropText:SetText(l[2]) end
        end
        reloadBtn:SetShown(MPlusOverviewDB.lang ~= startLang)
    end
    for i, l in ipairs(LANGS) do
        local e = CreateFrame("Button", nil, list)
        e:SetSize(198, 28)
        e:SetPoint("TOPLEFT", 4, -4 - (i - 1) * 28)
        local hover = Rect(e, 1, 1, 1, 0.06)
        hover:SetAllPoints()
        hover:Hide()
        local box = Rect(e, 1, 1, 1, 0.06, "ARTWORK")
        box:SetSize(16, 16)
        box:SetPoint("LEFT", 8, 0)
        e.check = Rect(e, GOLD[1], GOLD[2], GOLD[3], 1, "OVERLAY")
        e.check:SetSize(16, 16)
        e.check:SetPoint("LEFT", 8, 0)
        Text(e, l[2], 12):SetPoint("LEFT", 34, 0)
        e:SetScript("OnEnter", function() hover:Show() end)
        e:SetScript("OnLeave", function() hover:Hide() end)
        e:SetScript("OnClick", function()
            MPlusOverviewDB.lang = l[1]
            ShowLang()
            list:Hide()
        end)
        entries[i] = e
    end
    dropdown:SetScript("OnClick", function() list:SetShown(not list:IsShown()) end)
    refreshers[#refreshers + 1] = ShowLang

    -- Thème clair et opacité de la fenêtre
    Toggle(p, 0, -330, 548, S.lightTheme,
        function() return MPlusOverviewDB.light end,
        function(v) MPlusOverviewDB.light = v and true or nil; ApplyTheme() end)
    local opRow = Row(p, 0, -372, 548, 36, S.opacity)
    opRow.label:SetPoint("LEFT", 12, 0)
    local opText = Text(opRow, "")
    opText:SetPoint("RIGHT", -100, 0)
    Button(opRow, "-", 28, function()
        MPlusOverviewDB.winOpacity = math.max(40, (MPlusOverviewDB.winOpacity or 100) - 10)
        ApplyOpacity()
        opText:SetText(MPlusOverviewDB.winOpacity .. "%")
    end):SetPoint("RIGHT", -42, 0)
    Button(opRow, "+", 28, function()
        MPlusOverviewDB.winOpacity = math.min(100, (MPlusOverviewDB.winOpacity or 100) + 10)
        ApplyOpacity()
        opText:SetText(MPlusOverviewDB.winOpacity .. "%")
    end):SetPoint("RIGHT", -10, 0)
    refreshers[#refreshers + 1] = function() opText:SetText((MPlusOverviewDB.winOpacity or 100) .. "%") end

    -- Page 2 : automatisation
    p = Page(S.automation, S.automation)
    DBToggle(p, -48, T.signLabel, "autoSign", T.signDesc)
    DBToggle(p, -126, T.acceptLabel, "autoAccept", T.acceptDesc)
    DBToggle(p, -204, T.queueLabel, "autoQueue", T.queueDesc)
    Text(p, T.rolesHeader, 13, GOLD[1], GOLD[2], GOLD[3]):SetPoint("TOPLEFT", 0, -288)
    for i, key in ipairs({ "tank", "healer", "dps" }) do
        roleToggles[i] = Toggle(p, (i - 1) * 185, -310, 178, T[key],
            function() return MPlusOverviewDB.roles and MPlusOverviewDB.roles[key] end,
            function(v)
                MPlusOverviewDB.roles = MPlusOverviewDB.roles or {}
                MPlusOverviewDB.roles[key] = v
            end)
    end

    Toggle(p, 0, -354, 548, S.autoKey,
        function() return MPlusOverviewDB.autoKey end,
        function(v) MPlusOverviewDB.autoKey = v end)

    Toggle(p, 0, -392, 548, S.reminders,
        function() return not MPlusOverviewDB.noReminders end,
        function(v) MPlusOverviewDB.noReminders = not v end)

    -- Page 3 : apparence (aperçu en direct)
    p = Page(T.appearHeader, T.appearHeader)
    previewAnchor = CreateFrame("Frame", nil, p)
    previewAnchor:SetPoint("TOPLEFT", 0, -40)
    previewAnchor:SetPoint("TOPRIGHT", 0, -40)
    previewAnchor:SetHeight(1)
    previewAnchor.bg = Rect(previewAnchor, 0, 0, 0, 0.5)
    previewAnchor.bg:SetAllPoints()
    previewAnchor.bg:Hide()

    local body = CreateFrame("Frame", nil, p)
    body:SetPoint("TOPLEFT", previewAnchor, "BOTTOMLEFT", 0, -6)
    body:SetSize(548, 220)

    local function RefreshBar()
        ApplyLayout()
        if bar and bar.Refresh then bar:Refresh() end
    end

    local function Slider(x, y, label, key, minV, maxV, step, pct)
        local row = Row(body, x, y, 271, 44, label)
        row.label:SetPoint("TOPLEFT", 12, -6)
        local value = Text(row, "", 12, GOLD[1], GOLD[2], GOLD[3])
        value:SetPoint("TOPRIGHT", -12, -6)
        local sl = CreateFrame("Slider", nil, row)
        sl:SetOrientation("HORIZONTAL")
        sl:SetPoint("BOTTOMLEFT", 12, 6)
        sl:SetSize(247, 14)
        local line = Rect(sl, 0.28, 0.28, 0.32)
        line:SetPoint("LEFT")
        line:SetPoint("RIGHT")
        line:SetHeight(3)
        local thumb = Rect(sl, GOLD[1], GOLD[2], GOLD[3], 1, "ARTWORK")
        thumb:SetSize(10, 14)
        sl:SetThumbTexture(thumb)
        sl:SetMinMaxValues(minV, maxV)
        sl:SetValueStep(step)
        sl:SetObeyStepOnDrag(true)
        local function show(v)
            value:SetText(pct and (math.floor(v * 100 + 0.5) .. "%") or tostring(math.floor(v + 0.5)))
        end
        local silent = false
        sl:SetScript("OnValueChanged", function(_, v)
            if silent then return end
            v = math.floor(v / step + 0.5) * step
            MPlusOverviewDB[key] = v
            show(v)
            RefreshBar()
        end)
        refreshers[#refreshers + 1] = function()
            silent = true
            sl:SetValue(Get(key))
            show(Get(key))
            silent = false
        end
    end

    Slider(0,   0,   T.iconSize,  "iconSize",  24, 80, 2)
    Slider(277, 0,   T.levelSize, "levelSize", 12, 36, 1)
    Slider(0,   -50, T.yOffset,   "yOffset", -120, 20, 1)
    Slider(277, -50, T.bgAlpha,   "bgAlpha", 0, 1, 0.05, true)
    for i, info in ipairs({ { "showAbbr", T.showAbbr }, { "showScore", T.showScore } }) do
        Toggle(body, (i - 1) * 277, -100, 271, info[2],
            function() return Get(info[1]) end,
            function(v) MPlusOverviewDB[info[1]] = v; RefreshBar() end)
    end
    Toggle(body, 0, -138, 271, T.previewLabel,
        function() return MPlusOverviewDB.noPreview ~= true end,
        function(v) MPlusOverviewDB.noPreview = not v; UpdatePreview() end)
    Button(body, T.reset, 271, function()
        for k in pairs(DEFAULTS) do MPlusOverviewDB[k] = nil end
        RefreshAll()
        RefreshBar()
    end):SetPoint("TOPLEFT", 277, -141)

    win:SetScript("OnShow", function()
        RefreshAll()
        local avail = { UnitGetAvailableRoles("player") }
        for i, b in ipairs(roleToggles) do
            b:SetEnabled(avail[i] and true or false)
            b:SetAlpha(avail[i] and 1 or 0.35)
        end
        ShowPage(current)
    end)
    win:SetScript("OnHide", function() SetPreview(false) end)
    ApplyTheme()
    ShowPage(1)

    -- Page 4 : rerolls
    p = Page("Rerolls", "Rerolls")
    local head = {}
    for _, col in ipairs({ { S.colName, 12 }, { S.colScore, 208 }, { S.colDone, 268 }, { S.colKey, 340 } }) do
        local h = Text(p, col[1], 11, 0.6, 0.6, 0.66)
        h:SetPoint("TOPLEFT", col[2], -42)
        head[#head + 1] = h
    end
    local lines = {}
    for i = 0, 11 do
        local row = Row(p, 0, -62 - i * 32, 548, 30, "")
        row.label:SetPoint("LEFT", 12, 0)
        row.label:SetWidth(190)
        row.label:SetWordWrap(false)
        row.score = Text(row, "")
        row.score:SetPoint("LEFT", 208, 0)
        row.done = Text(row, "")
        row.done:SetPoint("LEFT", 268, 0)
        row.key = Text(row, "")
        row.key:SetPoint("LEFT", 340, 0)
        row.key:SetWidth(200)
        row.key:SetWordWrap(false)
        lines[i + 1] = row
    end
    refreshers[#refreshers + 1] = function()
        local list = {}
        for id, c in pairs(MPlusOverviewDB.chars or {}) do
            list[#list + 1] = { id = id, c = c }
        end
        table.sort(list, function(a, b) return a.c.score > b.c.score end)
        for i, row in ipairs(lines) do
            local e = list[i]
            row:SetShown(e ~= nil)
            if e then
                local c = e.c
                local fresh = (c.reset or 0) > GetServerTime() -- données de cette semaine
                local col = RAID_CLASS_COLORS[c.class]
                row.label:SetText(e.id)
                if col then row.label:SetTextColor(col.r, col.g, col.b) end
                row.score:SetText(c.score)
                local runs = fresh and c.runs or 0
                if runs and runs > 0 then
                    row.done:SetText("|cff40e060" .. runs .. "|r")
                else
                    row.done:SetText("|cffff5050" .. (c.runs == nil and fresh and "-" or "0") .. "|r")
                end
                local key = "-"
                if c.keyMap and fresh then
                    key = "+" .. c.keyLevel .. "  " .. DungeonName(c.keyMap)
                end
                row.key:SetText(key)
            end
        end
    end

    -- Page 5 : patch notes (ajoute les nouvelles versions en haut du texte)
    p = Page("Patch Notes", "Patch Notes")
    -- Zone défilante : le texte ne dépasse plus sur les boutons du bas
    local sf = CreateFrame("ScrollFrame", nil, p)
    sf:SetPoint("TOPLEFT", 0, -48)
    sf:SetPoint("BOTTOMRIGHT", 0, 6)
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(528, 10)
    sf:SetScrollChild(content)
    local notes = Text(content, [[
1.0.1.5

 - Remove the Patch 12.2 on the file
 - Remove the Mythic+ Season 3 dungeons are loaded automatically from the game

1.0.1

- Added support for patch 12.2 (Eclipse)
- Mythic+ Season 3 dungeons are loaded automatically from the game
- New settings window with tabs, toggles and live preview
- Click a dungeon icon to teleport (if unlocked, out of combat)
- New Rerolls tab: Mythic+ score and keystone for your characters
- Weekly Great Vault progress below the bar
- Auto-insert your keystone when the receptacle opens
- Your current keystone is shown below the bar
- Window size and accent color options (including your class color)
- New commands: /mpo key, /mpo vault, /mpo reroll, /mpo help
- Login reminder when Great Vault rewards are waiting, and an alert when a new slot unlocks
- Login reminder for rerolls whose keystone has not been run this week
- New About tab (version, GitHub, CurseForge and bug report links) and a Reset data button (with confirmation)
- Welcome window on first use (/mpo welcome to reopen it)
- Spanish, German and Portuguese translations
- Key binding to open the settings (Options > Key Bindings > AddOns)
- Debug info: /mpo debug and a Copy debug info button in the About tab
- Language setting (Auto, English, French, German, Spanish, Portuguese), applied after a UI reload
- Light theme and window opacity setting
- /mpov works as an alias of /mpo
- Social link buttons at the bottom of the settings window
- Rerolls tab shows if a key was run this week on each character
- Dungeon names follow the addon language (Season 2 dungeons)
- New Patch Notes tab]], 12)
    notes:SetPoint("TOPLEFT", 0, 0)
    notes:SetWidth(520)
    notes:SetSpacing(5)

    local thumb = Rect(sf, GOLD[1], GOLD[2], GOLD[3], 0.6, "OVERLAY")
    thumb:SetWidth(4)
    local function UpdateScroll()
        content:SetHeight(notes:GetStringHeight() + 20)
        local viewH, fullH = sf:GetHeight(), content:GetHeight()
        local max = math.max(0, fullH - viewH)
        if sf:GetVerticalScroll() > max then sf:SetVerticalScroll(max) end
        if max <= 0 then thumb:Hide() return end
        local h = math.max(24, viewH * viewH / fullH)
        thumb:SetHeight(h)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPRIGHT", sf, "TOPRIGHT", 0, -(sf:GetVerticalScroll() / max) * (viewH - h))
        thumb:Show()
    end
    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local max = math.max(0, content:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(max, self:GetVerticalScroll() - delta * 40)))
        UpdateScroll()
    end)
    sf:SetScript("OnShow", UpdateScroll)
    sf:SetScript("OnSizeChanged", UpdateScroll)

    -- Page 6 : à propos + remise à zéro
    p = Page(S.about, S.about)
    local meta = C_AddOns.GetAddOnMetadata
    Text(p, "M+ Overview  v" .. (meta(ADDON_NAME, "Version") or "?"), 14, GOLD[1], GOLD[2], GOLD[3]):SetPoint("TOPLEFT", 0, -48)
    Text(p, (S.author) .. (meta(ADDON_NAME, "Author") or "VreziTW"), 12):SetPoint("TOPLEFT", 0, -72)

    local function CopyField(y, label, url)
        Text(p, label, 12, 0.6, 0.6, 0.66):SetPoint("TOPLEFT", 0, y)
        local eb = CreateFrame("EditBox", nil, p)
        eb:SetPoint("TOPLEFT", 0, y - 18)
        eb:SetSize(420, 26)
        eb:SetFontObject(ChatFontNormal)
        eb:SetAutoFocus(false)
        eb:SetTextInsets(8, 8, 0, 0)
        Rect(eb, 1, 1, 1, 0.06):SetAllPoints()
        eb:SetText(url)
        eb:SetScript("OnTextChanged", function(self, user) if user then self:SetText(url) end end)
        eb:SetScript("OnEditFocusGained", eb.HighlightText)
        eb:SetScript("OnEscapePressed", eb.ClearFocus)
    end
    CopyField(-110, "GitHub", LINK_GITHUB)
    CopyField(-170, "CurseForge", LINK_CURSE)
    CopyField(-230, S.reportBug, LINK_ISSUES)
    Text(p, S.copyHint,
        11, 0.6, 0.6, 0.66):SetPoint("TOPLEFT", 0, -290)

    -- Fenêtre de copie des infos de debug
    local dbg
    local function ShowDebug()
        if not dbg then
            dbg = CreateFrame("Frame", "MPlusOverviewDebug", UIParent)
            dbg:SetSize(480, 270)
            dbg:SetPoint("CENTER")
            dbg:SetFrameStrata("FULLSCREEN_DIALOG")
            dbg:EnableMouse(true)
            tinsert(UISpecialFrames, "MPlusOverviewDebug")
            Rect(dbg, 0.06, 0.06, 0.075, 0.99):SetAllPoints()
            Text(dbg, S.debugTitle, 16, GOLD[1], GOLD[2], GOLD[3]):SetPoint("TOPLEFT", 20, -16)
            local hint = Text(dbg, S.debugHint, 11, 0.6, 0.6, 0.66)
            hint:SetPoint("TOPLEFT", 20, -42)
            hint:SetWidth(440)
            local eb = CreateFrame("EditBox", nil, dbg)
            eb:SetPoint("TOPLEFT", 20, -68)
            eb:SetSize(440, 150)
            eb:SetMultiLine(true)
            eb:SetFontObject(ChatFontNormal)
            eb:SetAutoFocus(false)
            eb:SetTextInsets(8, 8, 6, 6)
            Rect(eb, 1, 1, 1, 0.06):SetAllPoints()
            eb:SetScript("OnEscapePressed", function() dbg:Hide() end)
            eb:SetScript("OnTextChanged", function(self, user) if user then self:SetText(self.original) end end)
            Button(dbg, S.close, 120, function() dbg:Hide() end):SetPoint("BOTTOMRIGHT", -20, 16)
            dbg.eb = eb
            ApplyTheme()
        end
        local text = table.concat(DebugLines(), "\n")
        dbg.eb.original = text
        dbg.eb:SetText(text)
        dbg:Show()
        dbg.eb:SetFocus()
        dbg.eb:HighlightText()
    end
    Button(p, S.debugBtn, 220, ShowDebug):SetPoint("TOPLEFT", 0, -316)

    Text(p, S.data, 13, GOLD[1], GOLD[2], GOLD[3]):SetPoint("TOPLEFT", 0, -364)
    local rh = Text(p, S.resetHint, 11, 0.6, 0.6, 0.66)
    rh:SetPoint("TOPLEFT", 0, -386)
    rh:SetWidth(540)
    Button(p, S.resetBtn, 220, function()
        StaticPopupDialogs["MPLUSOVERVIEW_RESET"].text = S.resetConfirm
        StaticPopup_Show("MPLUSOVERVIEW_RESET")
    end):SetPoint("TOPLEFT", 0, -416)

    -- Liens en bas de la fenêtre (Twitch, Discord, YouTube, site)
    local linkWin
    local function ShowLink(name, url)
        if not linkWin then
            linkWin = CreateFrame("Frame", "MPlusOverviewLink", UIParent)
            linkWin:SetSize(440, 130)
            linkWin:SetPoint("CENTER")
            linkWin:SetFrameStrata("FULLSCREEN_DIALOG")
            linkWin:EnableMouse(true)
            tinsert(UISpecialFrames, "MPlusOverviewLink")
            Rect(linkWin, 0.06, 0.06, 0.075, 0.98):SetAllPoints()
            linkWin.title = Text(linkWin, "", 16, GOLD[1], GOLD[2], GOLD[3])
            linkWin.title:SetPoint("TOPLEFT", 20, -16)
            local hint = Text(linkWin, S.copyHint, 11, 0.6, 0.6, 0.66)
            hint:SetPoint("TOPLEFT", 20, -42)
            hint:SetWidth(400)
            local eb = CreateFrame("EditBox", nil, linkWin)
            eb:SetPoint("TOPLEFT", 20, -62)
            eb:SetSize(400, 26)
            eb:SetFontObject(ChatFontNormal)
            eb:SetAutoFocus(false)
            eb:SetTextInsets(8, 8, 0, 0)
            Rect(eb, 1, 1, 1, 0.06):SetAllPoints()
            eb:SetScript("OnTextChanged", function(self, user) if user then self:SetText(self.url) end end)
            eb:SetScript("OnEscapePressed", function() linkWin:Hide() end)
            Button(linkWin, S.close, 110, function() linkWin:Hide() end):SetPoint("BOTTOMRIGHT", -20, 14)
            linkWin.eb = eb
            ApplyTheme()
        end
        linkWin.title:SetText(name)
        linkWin.eb.url = url
        linkWin.eb:SetText(url)
        linkWin:Show()
        linkWin.eb:SetFocus()
        linkWin.eb:HighlightText()
    end

    local x = 340
    for _, info in ipairs(SOCIAL) do
        local name, url, c = info[1], info[2], info[3]
        if url ~= "" then
            local b = CreateFrame("Button", nil, win)
            b:SetSize(62, 28)
            b:SetPoint("BOTTOMLEFT", x, 12)
            x = x + 66
            local border = b:CreateTexture(nil, "BACKGROUND")
            border:SetAllPoints()
            border:SetColorTexture(c[1], c[2], c[3], 0.8)
            local fill = b:CreateTexture(nil, "BORDER")
            fill:SetPoint("TOPLEFT", 1, -1)
            fill:SetPoint("BOTTOMRIGHT", -1, 1)
            fill:SetColorTexture(c[1], c[2], c[3], 0.2)
            local label = Text(b, name, 11)
            label:SetPoint("CENTER")
            b:SetScript("OnEnter", function() fill:SetColorTexture(c[1], c[2], c[3], 0.4) end)
            b:SetScript("OnLeave", function() fill:SetColorTexture(c[1], c[2], c[3], 0.2) end)
            b:SetScript("OnClick", function() ShowLink(name, url) end)
        end
    end

    -- Entrée dans le menu Options de Blizzard : ouvre la fenêtre
    if Settings and Settings.RegisterCanvasLayoutCategory then
        local panel = CreateFrame("Frame")
        Button(panel, "/mpo config", 200, function() win:Show() end):SetPoint("TOPLEFT", 16, -16)
        Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(panel, "M+ Overview"))
    end
end

-- Bouton de minimap (compatible avec les collecteurs de boutons : nom "LibDBIcon10_...")
local ICON_PATH = "Interface\\Icons\\Achievement_ChallengeMode_Gold"
local mmButton

local function UpdateMinimapPosition()
    if not mmButton then return end
    local angle = math.rad(MPlusOverviewDB.minimapAngle or 215)
    local x, y = math.cos(angle), math.sin(angle)
    local w, h = Minimap:GetWidth() / 2 + 5, Minimap:GetHeight() / 2 + 5
    local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
    if shape == "SQUARE" then
        x = math.max(-1, math.min(1, x * 1.4142))
        y = math.max(-1, math.min(1, y * 1.4142))
    end
    mmButton:ClearAllPoints()
    mmButton:SetPoint("CENTER", Minimap, "CENTER", x * w, y * h)
end

local function ShowTooltip(anchor, side)
    GameTooltip:SetOwner(anchor, side or "ANCHOR_LEFT")
    GameTooltip:AddLine("M+ Overview", 1, 0.82, 0)
    GameTooltip:AddLine(T.mmLeft, 1, 1, 1)
    GameTooltip:AddLine(T.mmRight, 1, 1, 1)
    GameTooltip:AddLine(T.mmDrag, 0.6, 0.6, 0.6)
    GameTooltip:Show()
end

local function BuildMinimapButton()
    if mmButton or not Minimap then return end

    local b = CreateFrame("Button", "LibDBIcon10_MPlusOverview", Minimap)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:SetSize(31, 31)
    b:RegisterForClicks("AnyUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local overlay = b:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetPoint("TOPLEFT", 7, -5)

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(17, 17)
    icon:SetTexture(ICON_PATH)
    icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
    icon:SetPoint("TOPLEFT", 7, -6)
    b.icon = icon

    b:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            if bar then
                bar:SetShown(not bar:IsShown())
            end
        else
            OpenSettings()
        end
    end)
    b:SetScript("OnEnter", function(self) ShowTooltip(self) end)
    b:SetScript("OnLeave", GameTooltip_Hide)

    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local px, py = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            px, py = px / scale, py / scale
            MPlusOverviewDB.minimapAngle = math.deg(math.atan2(py - my, px - mx))
            UpdateMinimapPosition()
        end)
        GameTooltip:Hide()
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

    mmButton = b
    UpdateMinimapPosition()
    b:SetShown(not MPlusOverviewDB.minimapHide)
end

SetMinimapShown = function(show)
    if mmButton then mmButton:SetShown(show) end
end

-- Menu des addons (compartiment de la minimap)
function MPlusOverview_OnCompartmentClick()
    OpenSettings()
end
function MPlusOverview_OnCompartmentEnter(_, menuButtonFrame)
    ShowTooltip(menuButtonFrame or UIParent, "ANCHOR_LEFT")
end
function MPlusOverview_OnCompartmentLeave()
    GameTooltip:Hide()
end

local function InitDB()
    local db = MPlusOverviewDB
    if db.showBar == nil then db.showBar = true end
    if db.roles == nil then
        local role
        pcall(function()
            local getSpec = (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or GetSpecialization
            local getRole = (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationRole) or GetSpecializationRole
            role = getRole(getSpec())
        end)
        db.roles = { tank = role == "TANK", healer = role == "HEALER", dps = (role == "DAMAGER") or role == nil }
    end
end

local function Setup()
    InstallHooks()
    BuildSettings()
    BINDING_NAME_MPLUSOVERVIEW_SETTINGS = S.bindSettings
    BuildMinimapButton()
    BuildBar()
    if bar then
        bar.Refresh = Refresh
        if C_MythicPlus.RequestMapInfo then C_MythicPlus.RequestMapInfo() end
        Refresh()
    end
end

-- Auto-accept : accepte automatiquement l'invitation quand le chef de groupe
-- t'invite après ta candidature (groupes prédéfinis / Premade Groups)
local function TryAccept(searchResultID)
    if not MPlusOverviewDB.autoAccept then return end
    local dlg = LFGListInviteDialog
    if dlg and dlg:IsShown() and dlg.AcceptButton and dlg.AcceptButton:IsEnabled() then
        dlg.AcceptButton:Click()
    elseif searchResultID and C_LFGList.AcceptInvite then
        pcall(C_LFGList.AcceptInvite, searchResultID)
    end
end

-- Auto-accept des files LFG/LFR : accepte la fenêtre "Prêt" et la vérification de rôle
local function AcceptQueuePop()
    if not MPlusOverviewDB.autoQueue then return end
    local dlg = LFGDungeonReadyDialog
    local btn = dlg and dlg.enterButton or _G.LFGDungeonReadyDialogEnterDungeonButton
    if btn and btn:IsShown() and btn:IsEnabled() then
        btn:Click()
    elseif AcceptProposal then
        pcall(AcceptProposal)
    end
end

local function AcceptRoleCheck()
    if not MPlusOverviewDB.autoQueue then return end
    if CompleteLFGRoleCheck then pcall(CompleteLFGRoleCheck, true) end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("CHALLENGE_MODE_MAPS_UPDATE")
f:RegisterEvent("CHALLENGE_MODE_COMPLETED")
f:RegisterEvent("MYTHIC_PLUS_CURRENT_AFFIX_UPDATE")
f:RegisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")
f:RegisterEvent("LFG_PROPOSAL_SHOW")
f:RegisterEvent("LFG_ROLE_CHECK_SHOW")
f:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "PLAYER_LOGIN" then
        InitDB()
        Setup()
    elseif event == "ADDON_LOADED" then
        if arg1 == "Blizzard_GroupFinder" or arg1 == "Blizzard_ChallengesUI" then Setup() end
    elseif event == "LFG_LIST_APPLICATION_STATUS_UPDATED" then
        -- arg1 = searchResultID, arg2 = nouveau statut
        if arg2 == "invited" and MPlusOverviewDB.autoAccept then
            C_Timer.After(0.3, function() TryAccept(arg1) end)
        end
    elseif event == "LFG_PROPOSAL_SHOW" then
        if MPlusOverviewDB.autoQueue then C_Timer.After(0.5, AcceptQueuePop) end
    elseif event == "LFG_ROLE_CHECK_SHOW" then
        if MPlusOverviewDB.autoQueue then C_Timer.After(0.3, AcceptRoleCheck) end
    elseif bar then
        Refresh()
    end
end)

-- /mpov    : alias de /mpo
-- /mpo         : affiche / cache la barre
-- /mpo config  : ouvre les réglages
-- /mpo sign    : active / désactive l'inscription automatique au clic sur un groupe
-- /mpo queue   : active / désactive l'acceptation automatique des files LFG/LFR
-- /mpo key     : affiche ta clé actuelle
-- /mpo vault   : affiche la progression du Grand coffre
-- /mpo reroll  : affiche le score et la clé de tes rerolls
-- /mpo ids     : liste les ID et noms des donjons de la saison (pour les traductions)
-- /mpo debug   : affiche les infos de debug (à joindre à un rapport de bug)
-- /mpo help    : liste des commandes
-- /mpo welcome : fenêtre d'accueil
-- /mpo auto    : active / désactive l'acceptation automatique des invitations
local PREFIX = "|cffffd100M+ Overview|r : "
local PrintKey, PrintVault, PrintRerolls, PrintHelp, ShowWelcome
SLASH_MPLUSOVERVIEW1 = "/mpo"
SLASH_MPLUSOVERVIEW2 = "/mpov"
SlashCmdList["MPLUSOVERVIEW"] = function(msg)
    msg = (msg or ""):lower():match("^%s*(%S*)")
    if msg == "auto" then
        MPlusOverviewDB.autoAccept = not MPlusOverviewDB.autoAccept
        print("|cffffd100M+ Overview|r: " .. (MPlusOverviewDB.autoAccept and L.autoOn or L.autoOff))
    elseif msg == "queue" then
        MPlusOverviewDB.autoQueue = not MPlusOverviewDB.autoQueue
        print("|cffffd100M+ Overview|r: " .. (MPlusOverviewDB.autoQueue and L.queueOn or L.queueOff))
    elseif msg == "config" or msg == "options" then
        OpenSettings()
    elseif msg == "ids" then
        for _, id in ipairs(C_ChallengeMode.GetMapTable() or {}) do
            print(PREFIX .. id .. " = " .. (C_ChallengeMode.GetMapUIInfo(id) or "?"))
        end
    elseif msg == "debug" then
        for _, line in ipairs(DebugLines()) do print(PREFIX .. line) end
    elseif msg == "welcome" then
        ShowWelcome()
    elseif msg == "help" or msg == "?" then
        PrintHelp()
    elseif msg == "key" then
        PrintKey()
    elseif msg == "vault" then
        PrintVault()
    elseif msg == "reroll" or msg == "rerolls" then
        PrintRerolls()
    elseif msg == "sign" then
        MPlusOverviewDB.autoSign = not MPlusOverviewDB.autoSign
        print("|cffffd100M+ Overview|r: " .. (MPlusOverviewDB.autoSign and L.signOn or L.signOff))
    elseif bar then
        bar:SetShown(not bar:IsShown())
    end
end

-- Rerolls : chaque personnage est enregistré quand tu te connectes dessus
local function SaveCharacter()
    local score = C_ChallengeMode.GetOverallDungeonScore() or 0
    local keyMap = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
    local keyLevel = C_MythicPlus.GetOwnedKeystoneLevel()
    if score == 0 and not keyMap then return end
    local runs = 0
    for _, a in ipairs(C_WeeklyRewards.GetActivities(Enum.WeeklyRewardChestThresholdType.Activities) or {}) do
        runs = math.max(runs, a.progress)
    end
    MPlusOverviewDB.chars = MPlusOverviewDB.chars or {}
    MPlusOverviewDB.chars[UnitName("player") .. " - " .. GetRealmName()] = {
        class = select(2, UnitClass("player")),
        score = score, keyMap = keyMap, keyLevel = keyLevel, runs = runs,
        reset = GetServerTime() + C_DateAndTime.GetSecondsUntilWeeklyReset(),
    }
end

-- Téléportation : le sort est trouvé via le nom du donjon dans sa description.
-- Si un donjon n'est pas détecté, ajoute-le ici : [mapID] = spellID
local TELEPORTS = {}
local found, buttons = {}, {}

local function FindTeleport(mapID)
    if TELEPORTS[mapID] then
        return IsPlayerSpell(TELEPORTS[mapID]) and TELEPORTS[mapID]
    end
    if found[mapID] ~= nil then return found[mapID] end
    local name = C_ChallengeMode.GetMapUIInfo(mapID)
    if not name then return end
    name = name:lower():gsub("^the ", "")
    local complete = true
    for i = 1, GetNumFlyouts() do
        local flyout = GetFlyoutID(i)
        local _, _, slots, known = GetFlyoutInfo(flyout)
        if known then
            for slot = 1, slots do
                local spellID, _, isKnown = GetFlyoutSlotInfo(flyout, slot)
                if isKnown then
                    local desc = C_Spell.GetSpellDescription(spellID)
                    if not desc or desc == "" then
                        complete = false
                        C_Spell.RequestLoadSpellData(spellID)
                    elseif desc:lower():find(name, 1, true) then
                        found[mapID] = spellID
                        return spellID
                    end
                end
            end
        end
    end
    if complete then found[mapID] = false end
end

-- Les boutons sécurisés sont placés sur UIParent (sans ancrage à la barre)
-- pour ne pas bloquer la fenêtre Donjons & Raids en combat
local function TeleportButton(i)
    if buttons[i] then return buttons[i] end
    local b = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate")
    b:SetFrameStrata("HIGH")
    b:SetFrameLevel(100)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetAttribute("type", "spell")
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:SetScript("OnEnter", function(self)
        local cell = cells[i]
        if cell then cell:GetScript("OnEnter")(cell) end
    end)
    b:SetScript("OnLeave", GameTooltip_Hide)
    b:Hide()
    buttons[i] = b
    return b
end

local function SyncTeleports()
    if InCombatLockdown() then return end
    for i, cell in ipairs(cells) do
        local spell = not preview and cell:IsVisible() and cell.mapID and FindTeleport(cell.mapID)
        if spell and cell.icon:GetLeft() then
            local b = TeleportButton(i)
            local s = cell:GetEffectiveScale() / UIParent:GetEffectiveScale()
            b:SetAttribute("spell", spell)
            b:SetSize(cell.icon:GetWidth() * s, cell.icon:GetHeight() * s)
            b:ClearAllPoints()
            b:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", cell.icon:GetLeft() * s, cell.icon:GetBottom() * s)
            b:Show()
        elseif buttons[i] then
            buttons[i]:Hide()
        end
    end
end

C_Timer.NewTicker(0.1, SyncTeleports)

local extra = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "CHALLENGE_MODE_COMPLETED",
                     "CHALLENGE_MODE_MAPS_UPDATE", "SPELLS_CHANGED", "PLAYER_REGEN_DISABLED" }) do
    extra:RegisterEvent(e)
end
extra:SetScript("OnEvent", function(_, event)
    if event == "SPELLS_CHANGED" then
        wipe(found)
    elseif event == "PLAYER_REGEN_DISABLED" then
        for _, b in ipairs(buttons) do b:Hide() end
    else
        C_Timer.After(5, SaveCharacter)
    end
end)

-- Grand coffre : progression de la semaine, sous la barre
local vault

local function UpdateVault()
    if not (bar and bar:IsVisible() and C_WeeklyRewards) then return end
    if not vault then
        vault = CreateFrame("Frame", nil, bar)
        vault:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, -2)
        vault:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, -2)
        vault:SetHeight(22)
        vault.bg = vault:CreateTexture(nil, "BACKGROUND")
        vault.bg:SetAllPoints()
        vault.text = vault:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        vault.text:SetPoint("CENTER")
    end
    local types = Enum.WeeklyRewardChestThresholdType
    local parts = {}
    local c = GetAccent()
    local accent = string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255)

    -- Clé actuelle
    if not MPlusOverviewDB.hideKey then
        local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
        local level = C_MythicPlus.GetOwnedKeystoneLevel()
        local key = S.keyNone
        if mapID and level then
            key = DungeonName(mapID) .. " +" .. level
        end
        parts[#parts + 1] = accent .. (S.keyWord) .. "|r " .. key
    end

    local showVault = not MPlusOverviewDB.hideVault
    if showVault then
        parts[#parts + 1] = accent .. (S.vaultWord) .. "|r"
    end
    for _, info in ipairs({
        { types.Activities, "M+" },
        { types.Raid, "Raid" },
        { types.World, S.world },
    }) do
        local progress, max, slots, total = 0, 0, 0, 0
        for _, a in ipairs(C_WeeklyRewards.GetActivities(info[1]) or {}) do
            total = total + 1
            progress = math.max(progress, a.progress)
            max = math.max(max, a.threshold)
            if a.progress >= a.threshold then slots = slots + 1 end
        end
        if showVault and total > 0 then
            parts[#parts + 1] = string.format("%s %d/%d (%d/%d)", info[2], math.min(progress, max), max, slots, total)
        end
    end
    vault.bg:SetColorTexture(0.03, 0.03, 0.05, Get("bgAlpha"))
    vault.text:SetText(table.concat(parts, "   "))
    vault:SetShown(not preview and #parts > 0)
end

C_Timer.NewTicker(0.5, UpdateVault)

-- Insertion automatique de la clé à l'ouverture du réceptacle
local function SlotKey()
    if not MPlusOverviewDB.autoKey or C_ChallengeMode.HasSlottedKeystone() then return end
    for bag = 0, NUM_BAG_SLOTS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local itemID = C_Container.GetContainerItemID(bag, slot)
            if itemID and C_Item.IsItemKeystoneByID(itemID) then
                C_Container.PickupContainerItem(bag, slot)
                if CursorHasItem() then C_ChallengeMode.SlotKeystone() end
                return
            end
        end
    end
end

local keyFrame = CreateFrame("Frame")
keyFrame:RegisterEvent("CHALLENGE_MODE_KEYSTONE_RECEPTABLE_OPEN") -- orthographe de Blizzard
keyFrame:SetScript("OnEvent", SlotKey)

-- Commandes : /mpo key, /mpo vault, /mpo reroll
PrintKey = function()
    local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
    local level = C_MythicPlus.GetOwnedKeystoneLevel()
    if mapID and level then
        print(PREFIX .. DungeonName(mapID) .. " +" .. level)
    else
        print(PREFIX .. (S.noKeystone))
    end
end

PrintVault = function()
    local types = Enum.WeeklyRewardChestThresholdType
    for _, info in ipairs({
        { types.Activities, "M+" }, { types.Raid, "Raid" }, { types.World, S.world },
    }) do
        local acts = C_WeeklyRewards.GetActivities(info[1]) or {}
        table.sort(acts, function(a, b) return a.index < b.index end)
        local parts = {}
        for _, a in ipairs(acts) do
            parts[#parts + 1] = math.min(a.progress, a.threshold) .. "/" .. a.threshold
        end
        if #parts > 0 then print(PREFIX .. info[2] .. " : " .. table.concat(parts, "  ")) end
    end
end

PrintRerolls = function()
    local list = {}
    for id, c in pairs(MPlusOverviewDB.chars or {}) do list[#list + 1] = { id = id, c = c } end
    if #list == 0 then
        print(PREFIX .. (S.noChars))
        return
    end
    table.sort(list, function(a, b) return a.c.score > b.c.score end)
    for _, e in ipairs(list) do
        local key = ""
        if e.c.keyMap and (e.c.reset or 0) > GetServerTime() then
            key = "  +" .. e.c.keyLevel .. " " .. DungeonName(e.c.keyMap)
        end
        print(PREFIX .. e.id .. " : " .. e.c.score .. key)
    end
end

-- Rappels : récompenses du coffre, nouvelle case débloquée, clés de rerolls non faites
local loginTime = GetTime()

local function UnlockedSlots()
    local n, types = 0, Enum.WeeklyRewardChestThresholdType
    for _, t in ipairs({ types.Activities, types.Raid, types.World }) do
        for _, a in ipairs(C_WeeklyRewards.GetActivities(t) or {}) do
            if a.progress >= a.threshold then n = n + 1 end
        end
    end
    return n
end

local function Remind()
    if MPlusOverviewDB.noReminders then return end
    if C_WeeklyRewards.HasAvailableRewards() then
        print(PREFIX .. (S.vaultWaiting))
    end
    local me = UnitName("player") .. " - " .. GetRealmName()
    local waiting = {}
    for id, c in pairs(MPlusOverviewDB.chars or {}) do
        if id ~= me and c.keyMap and c.runs == 0 and (c.reset or 0) > GetServerTime() then
            waiting[#waiting + 1] = id .. " (+" .. c.keyLevel .. " " .. DungeonName(c.keyMap) .. ")"
        end
    end
    if #waiting > 0 then
        table.sort(waiting)
        print(PREFIX .. (S.keyNotRun) .. table.concat(waiting, ", "))
    end
end

local function CheckSlots()
    if MPlusOverviewDB.noReminders or GetTime() - loginTime < 10 then return end
    MPlusOverviewDB.vaultSlots = MPlusOverviewDB.vaultSlots or {}
    local me = UnitName("player") .. " - " .. GetRealmName()
    local n, old = UnlockedSlots(), MPlusOverviewDB.vaultSlots[me]
    MPlusOverviewDB.vaultSlots[me] = n
    if old and n > old then
        local text = S.slotUnlocked
        print(PREFIX .. text)
        UIErrorsFrame:AddMessage("M+ Overview : " .. text, 1, 0.82, 0)
        PlaySound(SOUNDKIT.IG_QUEST_LIST_COMPLETE)
    end
end

local remindFrame = CreateFrame("Frame")
remindFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
remindFrame:RegisterEvent("WEEKLY_REWARDS_UPDATE")
remindFrame:SetScript("OnEvent", function(_, event, initial, reload)
    if event == "WEEKLY_REWARDS_UPDATE" then
        CheckSlots()
    elseif initial or reload then
        C_MythicPlus.RequestRewards()
        C_Timer.After(8, function()
            Remind()
            MPlusOverviewDB.vaultSlots = MPlusOverviewDB.vaultSlots or {}
            MPlusOverviewDB.vaultSlots[UnitName("player") .. " - " .. GetRealmName()] = UnlockedSlots()
        end)
    end
end)

PrintHelp = function()
    print(PREFIX .. (S.commands))
    for _, line in ipairs({
        { "/mpo", S.helpBase },
        { "/mpo config", S.helpConfig },
        { "/mpo key", S.helpKey },
        { "/mpo vault", S.helpVault },
        { "/mpo reroll", S.helpReroll },
        { "/mpo sign", S.helpSign },
        { "/mpo queue", S.helpQueue },
        { "/mpo auto", S.helpAuto },
        { "/mpo debug", S.helpDebug },
        { "/mpo ids", S.helpIds },
        { "/mpo welcome", S.helpWelcome },
        { "/mpo help", S.helpHelp },
    }) do
        print("  |cffffd100" .. line[1] .. "|r - " .. line[2])
    end
end

-- Fenêtre d'accueil (première utilisation, ou /mpo welcome)
local welcome

ShowWelcome = function()
    if welcome then welcome:Show() return end
    local c = GetAccent()
    local hex = string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255)

    welcome = CreateFrame("Frame", "MPlusOverviewWelcome", UIParent)
    welcome:SetSize(480, 440)
    welcome:SetPoint("CENTER")
    welcome:SetFrameStrata("DIALOG")
    welcome:SetClampedToScreen(true)
    welcome:SetMovable(true)
    welcome:EnableMouse(true)
    welcome:RegisterForDrag("LeftButton")
    welcome:SetScript("OnDragStart", welcome.StartMoving)
    welcome:SetScript("OnDragStop", welcome.StopMovingOrSizing)
    tinsert(UISpecialFrames, "MPlusOverviewWelcome")
    local bg = welcome:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.06, 0.06, 0.075, 0.98)
    local edge = welcome:CreateTexture(nil, "BORDER")
    edge:SetPoint("TOPLEFT")
    edge:SetPoint("TOPRIGHT")
    edge:SetHeight(3)
    edge:SetColorTexture(c[1], c[2], c[3])

    local function Label(str, size, y, r, g, b)
        local fs = welcome:CreateFontString(nil, "OVERLAY")
        fs:SetFont(STANDARD_TEXT_FONT, size, "")
        fs:SetTextColor(r or 0.92, g or 0.92, b or 0.94)
        fs:SetJustifyH("LEFT")
        fs:SetPoint("TOPLEFT", 24, y)
        fs:SetWidth(432)
        fs:SetSpacing(4)
        fs:SetText(str)
        return fs
    end

    Label(S.welcomeTitle, 20, -24, c[1], c[2], c[3])
    Label(S.welcomeIntro, 12, -58, 0.7, 0.7, 0.74)

    Label(S.tabsHeader, 14, -108, c[1], c[2], c[3])
    Label(table.concat({
        hex .. S.general .. "|r - " .. S.tabGeneral,
        hex .. S.automation .. "|r - " .. S.tabAutomation,
        hex .. T.appearHeader .. "|r - " .. S.tabAppearance,
        hex .. "Rerolls|r - " .. S.tabRerolls,
        hex .. "Patch Notes|r - " .. S.tabNotes,
        hex .. S.about .. "|r - " .. S.tabAbout,
    }, "\n"), 12, -134)

    Label(S.commandsHeader, 14, -248, c[1], c[2], c[3])
    Label(table.concat({
        hex .. "/mpo|r - " .. S.helpBase,
        hex .. "/mpo config|r - " .. S.helpConfig,
        hex .. "/mpo key|r - " .. S.helpKey,
        hex .. "/mpo vault|r - " .. S.helpVault,
        hex .. "/mpo reroll|r - " .. S.helpReroll,
        hex .. "/mpo help|r - " .. S.helpHelp,
    }, "\n"), 12, -274)

    local function Btn(label, x, onClick)
        local b = CreateFrame("Button", nil, welcome)
        b:SetSize(210, 30)
        b:SetPoint("BOTTOMLEFT", x, 20)
        local border = b:CreateTexture(nil, "BACKGROUND")
        border:SetAllPoints()
        border:SetColorTexture(c[1], c[2], c[3], 0.6)
        local fill = b:CreateTexture(nil, "BORDER")
        fill:SetPoint("TOPLEFT", 1, -1)
        fill:SetPoint("BOTTOMRIGHT", -1, 1)
        fill:SetColorTexture(0.07, 0.07, 0.09)
        local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        fs:SetPoint("CENTER")
        fs:SetText(label)
        b:SetScript("OnClick", onClick)
    end
    Btn(S.openSettings, 24, function()
        welcome:Hide()
        OpenSettings()
    end)
    Btn(S.gotIt, 246, function() welcome:Hide() end)
end

local welcomeFrame = CreateFrame("Frame")
welcomeFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
welcomeFrame:SetScript("OnEvent", function(self, _, initial, reload)
    if not (initial or reload) then return end
    self:UnregisterAllEvents()
    C_Timer.After(4, function()
        if not MPlusOverviewDB.welcomed then
            MPlusOverviewDB.welcomed = true
            ShowWelcome()
        end
    end)
end)


-- Raccourci clavier : Options > Raccourcis clavier > M+ Overview
BINDING_HEADER_MPLUSOVERVIEW = "M+ Overview"
BINDING_CATEGORY_MPLUSOVERVIEW = "M+ Overview"
BINDING_NAME_MPLUSOVERVIEW_SETTINGS = S.bindSettings
function MPlusOverview_ToggleSettings()
    OpenSettings()
end