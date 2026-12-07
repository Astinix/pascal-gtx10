# Pack GTX10 — larp 1.2.3 sur cartes NVIDIA GTX 10 (Pascal)

*[English](README.en.md)*

Un pack pour [larp](https://github.com/gamingwithhomie/larp) 1.2.3 qui rend le jeu jouable sur les **GTX 1050 à 1080 Ti**, cartes sans mesh shaders ni ray tracing matériel : émulation des mesh shaders, rayons qui ratent proprement, lumière indirecte de substitution réglable en direct, exposition douce, réglages graphiques adaptés, lanceur AZERTY/QWERTY et français/anglais.

Testé sur une GTX 1080 8 Go : **15 à 22 img/s** en rendu 0.4 (768x432 remonté en 1920x1080 par FSR 3.1). Jour et nuit, intérieurs et extérieurs réglés.

> Rien du jeu n'est fourni ni modifié. Les pipelines (shaders compilés) ne sont pas partagés : ce sont des dérivés du jeu, propres à chaque carte et pilote. larp les compile au premier lancement.

## Jouer (sans rien compiler)

1. Télécharger **`larp-v1.2.3-windows-FULL.zip`** depuis [les releases de larp](https://github.com/gamingwithhomie/larp/releases/tag/v1.2.3) et l'extraire dans `C:\` (le zip contient déjà un dossier `Larp` → `C:\Larp`). Pas dans un dossier synchronisé OneDrive.
2. Télécharger le zip du pack dans les **Releases** de ce dépôt et l'extraire **dans `C:\Larp`** (remplacer les fichiers : `bin\larp.exe` est remplacé).
3. Lancer **`Jouer-GTX10.cmd`**. Au premier lancement :
   - dossier du jeu (celui qui contient `game_scarlett_master.exe`) ;
   - clavier : **A**ZERTY (défaut) ou **Q**WERTY ;
   - langue de larp : **F**rançais (défaut) ou **E**nglish.

   Réponses gardées dans `config-gtx10.cmd` (le supprimer pour reposer les questions).
4. Premier lancement : larp compile les pipelines de ta carte (des dizaines de milliers ; compte **jusqu'à une heure**, une seule fois, puis après chaque mise à jour du pilote), puis écran « Sélecteur de profil » → Entrée. Les gels en jeu disparaissent une fois les décors vus.

Manette PlayStation (DualShock 4 / DualSense) : ajouter `SDL3.dll` ([SDL 3](https://github.com/libsdl-org/SDL/releases), licence zlib) dans `bin\`. Manette Xbox et clavier/souris : rien à faire.

**En jeu** : `F10` menu de larp (puis `F6` pour rendre la souris au jeu), `F9` panneau de performance. La lumière se règle sans relancer dans `ambient-live.txt` : voir [docs/REGLAGES.md](docs/REGLAGES.md).

Processeur avec AVX2 requis.

### Touches (profil clavier + souris)

| Action | AZERTY | QWERTY |
|---|---|---|
| Se déplacer | Z Q S D | W A S D |
| Viser / tirer | clic droit (ou W) / clic gauche | clic droit (ou Z) / clic gauche |
| Sauter / escalader | Maj | Maj |
| Courir | Ctrl | Ctrl |
| Mêlée | Espace | Espace |
| S'accroupir | R | R |
| Couverture | A | Q |
| Monter / ouvrir | F | F |
| Klaxon / phares | G / H | G / H |

Modifiables dans `controls-azerty.ini` / `controls-qwerty.ini` ou en jeu (F10 > Controls).

## Ce que fait le pack

| Fichier | Rôle |
|---|---|
| `bin\larp.exe` | larp 1.2.3 + patch GTX10 (sources : [`larp/`](larp), 2e commit) |
| `bin\d3d12.dll`, `bin\meshemu\` | patch mesh shaders (sources : [`meshemu/`](meshemu)) |
| `bin\fsr\` | AMD FSR 3.1 à la place du FSR4 du jeu (image noire sinon) |
| `Jouer-GTX10.cmd` | lanceur : carte, clavier, langue, programmes écartés, réglages |
| `settings-gtx10.ini` | réglages graphiques conseillés, posés au premier lancement |
| `ambient-live-defaut.txt` | réglages de lumière validés |

Détail des mesures, défauts connus et plantages : [docs/NOTES.md](docs/NOTES.md).

## Compiler soi-même

Voir [docs/COMPILER.md](docs/COMPILER.md). En bref : Rust + VS Build Tools + Windows SDK, puis `outils\compiler-larp.ps1` et `outils\compiler-meshemu.ps1`.

## Faire évoluer le pack avec Claude

[CLAUDE.md](CLAUDE.md) décrit la méthode suivie (réglages en direct, bancs A/B sur vue fixe, captures, règles de sécurité). Avec Claude Code : cloner, ouvrir le dossier, et décrire ce qui ne va pas dans le jeu.

## Licences

larp et meshemu : GPL-3.0 ([larp/LICENSE](larp/LICENSE), [meshemu/LICENSE](meshemu/LICENSE)). Le pack (lanceur, scripts, docs) : GPL-3.0 aussi. FSR 3.1 : licence AMD. Projets dont on a repris des idées ou du code : larp, VIctory-Hydra (lumière de substitution), AMRIATO (liste des programmes mesh écartés), meshemu (JamieTheAnything).
