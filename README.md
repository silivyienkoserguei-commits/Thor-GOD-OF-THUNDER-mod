# ⚡ THOR — GOD OF THUNDER (GTA VI Mod)

A full Thor transformation mod for GTA VI: Mjolnir, real thunderstorms, flight, lightning powers and a "THUNDER POWER" meter that changes the weather and unlocks a Super Charge.

---

## 🇬🇧 English

### Features
- **Transformation** — hold **END** for 1 second: arms to the sky, a *real* thunderstorm rolls in (weather + wind), you launch, the screen blacks out and you land as Thor on "THUNDER". Mjolnir (the Sledgehammer) stays in your hand; guns are locked away while you are Thor. You are immortal, no ragdoll, and faster on foot.
- **THUNDER POWER meter** — every 10% charged = +10% to everything. At 100%: **60 s SUPER CHARGE** (everything ×2.25, NPCs/vehicles/animals electrocuted). The weather follows the bar: sun → wind → fog → rain → thunder.
- **Mjolnir**
  - Melee hit (**R**): lightning strikes exactly when the swing lands.
  - **Charged throw** (hold LMB/RT, release): the hammer flies, chains lightning through nearby enemies (up to 4), then returns to your hand.
  - **The Great Cleanup**: while the hammer is out, it continuously sweeps **80 m around the hammer AND around Thor** (front, behind, sides). Every enemy in range is struck repeatedly (every 0.6 s) and blown away — a clear-out of everything around you.
  - **Lock-on boxes** (Iron Man style): corner brackets appear on every current and future hammer target so you always know what the hammer will hit.
  - **Sky throw**: hurl the hammer upward for a devastating blast around Thor (radius, target count and damage all scale with the power meter).
  - **Beam** (hold aim + click): lightning pours out of the hammer as long as you hold.
- **Flight** — jump then hold **SPACE** (SHIFT = boost, release = hover). Powered by the meter; it refills on the ground. In the air: click/R = charge into the ground (boom), tap SPACE = ground slam.
- **Divine Burst** (R3 / D-pad up): circular electrical shockwave around Thor.
- **Vortex** (D-pad down): pulls everything in, then everything explodes.
- **Lightning teleport** (D-pad left): teleport to the active GPS waypoint.
- **Chaos of Asgard** (B, 20 s cooldown): every NPC nearby (80 m) turns on the others.
- **Capture Bolt** (Y): lightning "handcuffs" every nearby NPC (100 m, up to 25 at a time) — they are frozen/neutralized and levitate 2 m above the ground.
- **Force Field** (automatic): charges up while you fight and repels cars and NPCs around you (stronger as the meter grows).
- **Storm of Asgard** (tap END, 20 s cooldown): everyone goes up, then the sky falls.
- **Keys panel** (PAGE UP): every move + live cooldowns. **Menu** (PAGE DOWN): every key is rebindable + settings.

### Controls
| Action | Key (default) |
|---|---|
| Become Thor / become human again | HOLD **END** |
| Storm of Asgard (ultimate) | TAP **END** |
| Hammer melee (lightning on hit) | **R** (game melee) |
| Charged hammer throw | HOLD **LMB / RT**, release to throw |
| Sky throw (blast around Thor) | aim UP + throw |
| Lightning beam | HOLD **RMB / LT** (aim) + click |
| Fly | JUMP + HOLD **SPACE** (**SHIFT** = boost, release = hover) |
| Charge into the ground (in air) | **CLICK / R** |
| Ground slam (in air) | TAP **SPACE** |
| Divine Burst (shockwave) | **R3 / D-pad UP** |
| Vortex (pull + explode) | **D-pad DOWN** |
| Lightning teleport to GPS waypoint | **D-pad LEFT** |
| Chaos of Asgard (NPCs fight) | **B** |
| Capture Bolt (handcuff + levitate NPCs) | **Y** |
| Keys panel (toggle) | **PAGE UP / Home** |
| Menu (rebind every key + settings) | **PAGE DOWN** |

*All keys can be changed in the in-game menu (PAGE DOWN). In the menu: **LB / RB** (gamepad) or **Q / E** (keyboard) switch tabs; **B** or Backspace closes it.*

### Dependencies
- **GTA VI** — version **1.0.2.1**.
- **VISE script loader** for GTA VI (Luau scripts, VISE C ABI 1.1), installed with the ViceHook/vodka setup.
- No other dependency. The mod is a single self-contained script (`thor.luau`).

### Optional files
- `fonts/bahnschrift.ttf` — UI font (included). Without it, the default font is used.
- Voice lines (not included, add your own): `scripts/sounds/voice_summon.wav`, `voice_arrive.wav`, `voice_flight.wav`, `voice_storm.wav`, `voice_finish.wav`, `voice_leave.wav`. Missing files are simply not played.

### Installation
1. Install the VISE loader for GTA VI 1.0.2.1.
2. Copy the content of `scripts/` (`thor.luau` + `sounds/`) into the game's VISE scripts folder.
3. Optional: copy `fonts/` the same way.
4. **Start (or fully restart) the game.** Scripts do not hot-reload: a full game restart is required after installing or updating.

---

## 🇪🇸 Español

### Funciones
- **Transformación** — mantén **END** 1 segundo: brazos al cielo, una *verdadera* tormenta eléctrica llega (clima + viento), despegas, la pantalla se oscurece y aterrizas como Thor sobre "THUNDER". Mjolnir (el martillo) se queda en tu mano; las armas se bloquean mientras eres Thor. Eres inmortal, sin ragdoll y más rápido a pie.
- **Barra PODER TRUENO** — cada 10% cargado = +10% a todo. Al 100%: **SUPER CARGA de 60 s** (todo ×2.25, PNJ/vehículos/animales electrocutados). El clima sigue la barra: sol → viento → niebla → lluvia → tormenta.
- **Mjolnir**
  - Golpe cuerpo a cuerpo (**R**): rayos en el exacto instante del impacto.
  - **Lanzamiento cargado** (mantén LMB/RT, suelta): el martillo vuela, encadena rayos entre enemigos cercanos (hasta 4) y vuelve a tu mano.
  - **La Gran Limpieza**: mientras el martillo está fuera, barre sin parar **80 m alrededor del martillo Y alrededor de Thor** (delante, detrás, a los lados). Cada enemigo en rango recibe rayos repetidamente (cada 0,6 s) y sale volando — limpieza total a tu alrededor.
  - **Cajas de bloqueo** (estilo Iron Man): corchetes en las esquinas sobre cada objetivo actual y futuro del martillo.
  - **Lanzamiento aéreo**: lanza el martillo hacia arriba para una explosión devastadora a tu alrededor (radio, número de objetivos y daño escalan con la barra).
  - **Rayo continuo** (mantén apuntar + clic): la electricidad brota del martillo mientras mantienes.
- **Vuelo** — salta y mantén **SPACE** (SHIFT = impulso, suelta = flotar). Funciona con la barra; se recarga en el suelo. En el aire: clic/R = picado cargado (boom), toca SPACE = golpeo al suelo.
- **Ráfaga divina** (R3 / cruz direccional arriba): onda de choque eléctrica circular.
- **Vórtice** (cruz abajo): atrae todo y luego todo explota.
- **Teletransporte relámpago** (cruz izquierda): teleport al waypoint GPS activo.
- **Caos de Asgard** (B, 20 s): todos los PNJ cercanos (80 m) se vuelven contra los demás.
- **Rayo de Captura** (Y): "esposas" de relámpago a todos los PNJ cercanos (100 m, hasta 25 a la vez) — quedan neutralizados/congelados y levitan 2 m sobre el suelo.
- **Campo de fuerza** (automático): se carga al pelear y repele coches y PNJ (más fuerte según la barra).
- **Tormenta de Asgard** (toca END, 20 s): todos suben y luego cae el cielo.
- **Panel de teclas** (PAGE UP): todos los movimientos + enfriamientos en vivo. **Menú** (PAGE DOWN): todas las teclas reasignables + ajustes.

### Controles
| Acción | Tecla (por defecto) |
|---|---|
| Convertirse en Thor / volver a ser humano | MANTENER **END** |
| Tormenta de Asgard (definitiva) | TOCAR **END** |
| Golpe de martillo (rayos al impacto) | **R** (cuerpo a cuerpo del juego) |
| Lanzamiento cargado del martillo | MANTENER **LMB / RT**, soltar para lanzar |
| Lanzamiento aéreo (explosión alrededor) | apuntar ARRIBA + lanzar |
| Rayo continuo | MANTENER **RMB / LT** (apuntar) + clic |
| Volar | SALTO + MANTENER **SPACE** (**SHIFT** = impulso, soltar = flotar) |
| Picado al suelo (en el aire) | **CLIC / R** |
| Golpeo al suelo (en el aire) | TOCAR **SPACE** |
| Ráfaga divina (onda de choque) | **R3 / cruz ARRIBA** |
| Vórtice (atraer + explotar) | **cruz ABAJO** |
| Teletransporte al waypoint GPS | **cruz IZQUIERDA** |
| Caos de Asgard (PNJ se pelean) | **B** |
| Rayo de Captura (esposas + levitar PNJ) | **Y** |
| Panel de teclas (mostrar/ocultar) | **PAGE UP / Home** |
| Menú (reasignar teclas + ajustes) | **PAGE DOWN** |

*Todas las teclas se pueden cambiar en el menú del juego (PAGE DOWN). En el menú: **LB / RB** (mando) o **Q / E** (teclado) cambian de pestaña; **B** o Retroceso lo cierra.*

### Dependencias
- **GTA VI** — versión **1.0.2.1**.
- **Cargador de scripts VISE** para GTA VI (scripts Luau, VISE C ABI 1.1), instalado con el setup ViceHook/vodka.
- Sin otras dependencias. El mod es un único script autocontenido (`thor.luau`).

### Archivos opcionales
- `fonts/bahnschrift.ttf` — fuente de la interfaz (incluida). Sin ella se usa la fuente por defecto.
- Líneas de voz (no incluidas, añade las tuyas): `scripts/sounds/voice_summon.wav`, `voice_arrive.wav`, `voice_flight.wav`, `voice_storm.wav`, `voice_finish.wav`, `voice_leave.wav`. Los archivos que falten simplemente no se reproducen.

### Instalación
1. Instala el cargador VISE para GTA VI 1.0.2.1.
2. Copia el contenido de `scripts/` (`thor.luau` + `sounds/`) a la carpeta de scripts VISE del juego.
3. Opcional: copia `fonts/` de la misma manera.
4. **Inicia (o reinicia completamente) el juego.** Los scripts no se recargan en caliente: hace falta reiniciar el juego por completo tras instalar o actualizar.

---

## 🇫🇷 Français

### Fonctionnalités
- **Transformation** — maintiens **END** 1 seconde : bras au ciel, un *vrai* orage arrive (météo + vent), tu décolles, l'écran noircit et tu atterris en Thor sur "THUNDER". Mjolnir (le maillet) reste dans ta main ; les armes sont verrouillées tant que tu es Thor. Tu es immortel, pas de ragdoll, et plus rapide à pied.
- **Jauge PUISSANCE DU FOUDRE** — chaque 10% chargé = +10% sur tout. À 100% : **SURCHARGE de 60 s** (tout ×2,25, PNJ/véhicules/animaux électrocutés). La météo suit la barre : soleil → vent → brouillard → pluie → orage.
- **Mjolnir**
  - Coup de corps à corps (**R**) : la foudre frappe à l'instant exact de l'impact.
  - **Lanceur chargé** (maintiens CGB/RT, relâche) : le marteau vole, enchaîne la foudre entre les ennemis proches (jusqu'à 4) puis revient dans ta main.
  - **Le Grand Ménage** : tant que le marteau est envoyé, il balaie en continu **80 m autour du marteau ET autour de Thor** (devant, derrière, sur les côtés). Chaque ennemi dans la zone prend la foudre encore et encore (toutes les 0,6 s) et est projeté — nettoyage total autour de toi.
  - **Box de verrouillage** (style Iron Man) : des coins s'affichent sur chaque cible actuelle et future du marteau.
  - **Lance aérien** : envoie le marteau vers le haut pour une explosion dévastatrice autour de Thor (rayon, nombre de cibles et dégâts dépendent de la jauge).
  - **Rayon de foudre** (maintiens viser + clic) : la foudre coule du marteau tant que tu maintiens.
- **Vol** — saute puis maintiens **SPACE** (SHIFT = boost, relâche = flottement). Alimenté par la jauge ; elle se recharge au sol. Dans les airs : clic/R = piqué chargé (boum), touche SPACE = fracassage au sol.
- **Rafale divine** (R3 / croix directionnelle haut) : onde de choc électrique circulaire.
- **Vortex** (croix bas) : attire tout, puis tout explose.
- **Téléport de la foudre** (croix gauche) : téléportation au waypoint GPS actif.
- **Chaos d'Asgard** (B, 20 s) : tous les PNJ proches (80 m) se retournent les uns contre les autres.
- **Éclair de Capture** (Y) : "menottes" de foudre sur tous les PNJ proches (100 m, jusqu'à 25 à la fois) — ils sont neutralisés/congelés et lévitent à 2 m du sol.
- **Champ de force** (automatique) : se charge au combat et repousse voitures et PNJ (plus fort quand la jauge monte).
- **Tempête d'Asgard** (touche END, 20 s) : tout le monde monte, puis le ciel tombe.
- **Panneau de touches** (PAGE UP) : tous les mouvements + temps de recharge en direct. **Menu** (PAGE DOWN) : toutes les touches réassignables + réglages.

### Touches
| Action | Touche (par défaut) |
|---|---|
| Devenir Thor / redevenir humain | MAINTENIR **END** |
| Tempête d'Asgard (ultime) | APPUI BRIEF SUR **END** |
| Coup de marteau (foudre à l'impact) | **R** (corps à corps du jeu) |
| Lanceur chargé de marteau | MAINTENIR **CGB / RT**, relâcher pour lancer |
| Lance aérien (explosion autour de Thor) | viser HAUT + lancer |
| Rayon de foudre | MAINTENIR **CDD / LT** (viser) + clic |
| Voler | SAUT + MAINTENIR **SPACE** (**SHIFT** = boost, relâcher = flotter) |
| Piqué au sol (dans les airs) | **CLIC / R** |
| Fracassage au sol (dans les airs) | APPUI BRIEF SUR **SPACE** |
| Rafale divine (onde de choc) | **R3 / croix HAUT** |
| Vortex (attirer + exploser) | **croix BAS** |
| Téléport au waypoint GPS | **croix GAUCHE** |
| Chaos d'Asgard (PNJ se battent) | **B** |
| Éclair de Capture (menottes + lévitation PNJ) | **Y** |
| Panneau de touches (afficher/masquer) | **PAGE UP / Home** |
| Menu (réassigner les touches + réglages) | **PAGE DOWN** |

*Toutes les touches sont modifiables dans le menu du jeu (PAGE DOWN). Dans le menu : **LB / RB** (manette) ou **Q / E** (clavier) changent d'onglet ; **B** ou Retour arrière le ferme.*

### Dépendances
- **GTA VI** — version **1.0.2.1**.
- **Chargeur de scripts VISE** pour GTA VI (scripts Luau, VISE C ABI 1.1), installé avec le setup ViceHook/vodka.
- Aucune autre dépendance. Le mod est un script unique et autonome (`thor.luau`).

### Fichiers optionnels
- `fonts/bahnschrift.ttf` — police de l'interface (incluse). Sans elle, la police par défaut est utilisée.
- Phrases vocales (non incluses, ajoute les tiennes) : `scripts/sounds/voice_summon.wav`, `voice_arrive.wav`, `voice_flight.wav`, `voice_storm.wav`, `voice_finish.wav`, `voice_leave.wav`. Un fichier manquant n'est tout simplement pas joué.

### Installation
1. Installe le chargeur VISE pour GTA VI 1.0.2.1.
2. Copie le contenu de `scripts/` (`thor.luau` + `sounds/`) dans le dossier de scripts VISE du jeu.
3. Optionnel : copie `fonts/` de la même façon.
4. **Lance (ou redémarre complètement) le jeu.** Les scripts ne se rechargent pas à chaud : un redémarrage complet du jeu est nécessaire après l'installation ou une mise à jour.