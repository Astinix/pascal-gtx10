# Notes techniques (ce qu'on a mesuré)

Tout a été mesuré sur une GTX 1080 8 Go, larp 1.2.3, sortie 1920x1080, rendu FSR 3.1 à 0.4. Les chiffres d'img/s viennent du panneau de larp (F9) ou de son log.

## Performance

- **La carte est le plafond** : la ligne du log « the card about N% busy » est à 95–100 % et suit les img/s. ~41–50 ms de GPU par image → 15–22 img/s.
- Les img/s suivent le **nombre de draws**, pas les pixels : ~20 % seulement du temps dépend de la résolution interne. Échelle 0.333 : +3 % (feuillage en blocs) ; 0.5 : −8 %.
- L'émulation des mesh shaders (d3d12.dll) prend 1/3 à 40 % du temps GPU. `meshemu\wave-reads-all.txt` fait passer ~950 paires de la voie lente (compute + barrière + draw) à la voie « corner » (un draw) : +23 % chez Jason. `bin\meshemu-corner-maj.ps1` (lancé par le lanceur) convertit les paires vues aux parties précédentes.
- Réglages F10 « bas » : chacun ±1–7 %. Ensemble : ~+4 %.
- Le zip larp 1.2.3 FULL livre l'Agility SDK 1.620 (`bin\D3D12\D3D12Core.dll`). Avec lui, sur une GTX 1080 + meshemu, le jeu plante ~5 s après l'entrée en jeu : « a host command list did not close (0x80004005) ». Avec la couche de debug D3D12, plus de plantage (elle masque le problème). Le lanceur v1.0 mettait `LARP_AGILITY=0` (runtime D3D12 de Windows), comme une installation sans `bin\D3D12`. Écartés en cherchant : langue, sauvegarde, réglages, caches, `msvcp140/vcruntime140` du zip, exe et d3d12.dll.
  - Retour des joueurs (issues #1, #2, #3, #5) : sous **Windows 10**, le runtime de Windows n'a pas les barrières « enhanced » (SDK 602, ou 4 sur un vieux Windows 10) → larp ne crée aucun périphérique, le jeu ne démarre pas. Avec l'Agility SDK, ils retombent sur le plantage ; la couche de debug le masque (22 à 30 img/s sur 1080 Ti).
  - Cause (trouvée le 8/12, pack v1.1) : meshemu. Avec l'Agility SDK 1.620, chaque command list reçoit sa propre vtable, sur le tas, remplie pour le GPU : DispatchMesh y pointe vers un bout de code « non supporté » qui fait échouer le `Close` (E_FAIL) sur une carte sans mesh shaders. meshemu accrochait ses hooks vtable par vtable, avec 8 places : au-delà de 8 listes, les suivantes n'étaient plus accrochées et leurs DispatchMesh partaient tels quels. La couche de debug et DRED enveloppent les listes (une seule vtable), d'où le masquage. Correctif (`meshemu/proxy/proxy.cpp`, `HookSlot`/`OrigFor`) : une vtable est rangée par « sorte » (QueryInterface et GetType, slots 0 et 8) et par original ; une vtable de même sorte est accrochée sans nouvelle place, et son original est celui de sa sorte. Vérifié : 6 min en jeu avec l'Agility 1.620, sans couche de debug, plus de 7 millions de draws émulés.
  - Fausse piste : les barrières `SyncAfter = NONE` corrigées dans larp 1.2.5 (#2389) ne changeaient rien à ce plantage. Pour retrouver une liste refusée : build `diagnostics` + `LARP_GTX10_NOTES=1`, le log liste ses commandes et le module de son DispatchMesh (`D3D12Core.dll` = liste non accrochée).
- larp 1.2.6 arrête le jeu (code 78) sur une carte sans `SV_Barycentrics`. Le patch continue quand meshemu est chargé, comme en 1.2.3 (les ~19 pixel shaders qui en ont besoin sont refusés un par un).
- `LARP_PRELOAD_THREADS` au-delà de 2 : le pilote (nvwgf2umx.dll) plantait parfois en compilant (4 et 12 testés en jeu, sur un PC dont la RAM était instable à ce moment-là). Le premier lancement à 2 threads prend ~2 h 20 (~430 pipelines/min sur un Ryzen 7 3700X). D'où `LARP_PRELOAD_THREADS_MENU` (ajouté par le patch) : `GTX10_THREADS_MENU` threads (6) pendant l'attente au menu, 2 en jeu.
- Chaque changement F10 marqué « (reset) » recrée les cibles de rendu : la VRAM monte (5,2 → 7,3 Go après ~20) puis 3 img/s. Relancer après une dizaine de changements.

## Image

- **Grain blanc / parquet blanc / tee-shirt bizarre en intérieur** : 3 programmes d'éclairage indirect parcourent des structures RT que rien ne construit et lisent n'importe quoi. Sautés par le lanceur (`LARP_SKIP_PIPELINES=f22a…,b58e…,f607…`), mêmes img/s.
- **Diffusion sous-surface** medium = grain blanc en bas des vêtements en mouvement ; low = propre.
- **Intérieurs noirs** sans RT : lumière de substitution (`ambient.rs`, portée de VIctory-Hydra), voir [REGLAGES.md](REGLAGES.md).
- **Éclairage dehors qui suivait l'écran en roulant** : le plancher (6 × l'estimation) passait au-dessus de la lumière du ciel du jeu. `knee` n'abaisse plus que ce plancher.
- **Bas d'écran noir / vue plongeante noire** : le plafond `most=4` écrasait la lumière du jeu quand l'écran est sombre. `most=12`.
- **Coins noirs la nuit sans lampe** : l'estimation y est quasi nulle (rien à l'écran pour l'alimenter) ; ni `most` ni `least` n'y font rien. Plancher absolu `night=0.05`.
- **Exposition** : l'EV de larp multipliait l'image finie puis coupait → blanc brûlé à +0.5. Épaule douce (`evsoft`).

## Défauts connus (non corrigés)

- **Parquet brillant de jour** (voile blanc granuleux) : reflet du ciel par les rayons de reflet qui ratent tous sans RT. Ni `most`, ni `ambient`, ni `raymiss`, ni `specular` n'y changent rien. Sauter au lancement `6d7fe7745ab9c6d8` (RaytraceVBuffer) + `3592426e3e9142d8` (Primary_Gather) rend le parquet mat **mais abîme l'eau** (plaques sombres bavées) : l'eau passe aussi par ces programmes. `17e736204a05a105` (PrefilterRadianceMips) : aucun effet. Piste : décider par pixel dedans/dehors dans un hook de reflets.
- **Lumière de jour dans la maison** (toujours là avec le pack v1.1, vu le 8/12) : intérieur de jour encore faux ; à reprendre avec le parquet ci-dessus.
- **Téléphone invisible en pleine journée** (8/12, pack v1.1) : le téléphone du personnage ne s'affiche pas de jour, s'affiche la nuit. Non étudié (piste : exposition / substitut de jour, ou un programme refusé).
- **Arbres et palmiers sans feuilles** (issues #7 et #8, packs v1.0 et v1.1) : **voulu** : `LARP_LEAVE_OUT` du lanceur reprend le préréglage « cars » d'AMRIATO (feuillages, traces de feu et leurs ombres, brume de chaleur : 34 programmes mesh). Mesuré avec AMRIATO sur la 1080 : les arbres coûtent ~20 ms par image. Les remettre = option à mesurer (img/s contre qualité).
- **Sol qui scintille** (issue #8, GTX 1080) : non reproduit ici.
- **Saccades d'une demi-seconde** (issue #8, GTX 1080 + i9-11900K) : absentes selon lui avec un autre patch « sans mesh » ; non étudié (pistes : `LARP_ASYNC_MESH`, compilation de pipelines en jeu).
- **Points violets / bleus / verts sur la végétation aux jumelles** : présents avec tous les substituts coupés (ambient, specular, raymiss, night à 0) → rendu du jeu traduit, pas nos réglages.
- **Blocs sur l'eau par intermittence** : programmes 64 voies sur des vagues de 32 voies dans le traducteur ; VIctory-Hydra corrige ça (`VICTORY_LOOPS_WAVE`), pas encore porté.
- Transitoire ~1 s sombre + points lumineux après une désocclusion (accumulation du jeu).
- Compresseurs de textures BC1/BC3 (`CS_CompressBC1Mip0`, `CS_CompressBC3Mip0`) refusés par le compilateur NVIDIA en 1.2.3.

## Plantages vus

- **1070 Ti, pack v1.1** (issue #4) : `DEVICE_HUNG` au premier vol de voiture du prologue ; avec `dred`, rien en 30 min (dred ralentit et peut masquer le problème). En attente du log d'un plantage sans dred.
- `DXGI_ERROR_DEVICE_HUNG` (0x887A0006) + nvlddmkm 13/153 avec VRAM ~6,9 Go : larp ≥ 1.1.12 baisse le budget de streaming sur les cartes < 10 Go. Si ça revient : `Jouer-GTX10.cmd dred` (le log nomme la commande fautive ; −25 % d'img/s).
- Xid 13 « TEX LAYOUT » : un shader lit une texture avec un descripteur de mauvaise dimension.
- Sortie 1280x720 + FSR4 du jeu : division par zéro. Le pack force 1920x1080 et FSR 3.1.

## À faire (lanceur)

- **Choix « manette » au premier lancement** (issue #9) : à côté d'AZERTY / QWERTY ; avec la manette, ne pas poser `LARP_CONTROLS=mnk`, `LARP_CONTROLS_INI`, `LARP_PROMPTS=keys`, `LARP_MOUSE_CAMERA=direct`, `LARP_KEYBOARD_DRIVING=1`. Règle aussi les touches PC affichées avec une manette PS5 (issue #8). À tester en jeu avec une manette.

## Comparatif avec darner-nomesh-patch (8/12)

Leur patch (cgz12345/darner-nomesh-patch : émulation mesh dans larp, repli sans barycentriques) appliqué sur le même larp que le nôtre et compilé avec les mêmes options. Même sauvegarde (balcon de Jason, visée W tenue, 30 s), même lanceur (sortie 1920x1080, FSR 3.1, mêmes programmes écartés), échelle imposée aux deux, essais alternés. img/s :

| Essai | Nous | Eux |
|---|---|---|
| 0.4, sans arbres (lanceur actuel) | 21,2 / 21,3 / 20,6 | 20,5 / 19,9 / 20,5 |
| 0.4, rotation de caméra 20 s | 19,3 (p99 115 ms) | 17,5 (p99 260 ms) |
| 0.4, arbres remis | 18,7 puis 19,1 | 19,0 |
| 0.4, arbres, rotation | 15,4 (gel de 3,5 s la 1re fois) puis 17,2 (p99 86 ms) | 16,3 (p99 90 ms) |
| 0.5 | 18,4 (19,7 l'après-midi) | 19,3 |
| 1 (natif) | 13,3 | 13,0 |
| 0.4, ombres lointaines sautées (`LARP_SKIP_SHADOW_MESH=far`) | option absente | 21,3 (sans arbres), 20,4 (avec) |
| 0.4, sans leurs lots de draws | — | 9,1 |
| VRAM | 4,7–5,3 Go | 5,4–6,2 Go |
| Plantages | 1 sur 9 lancements (pilote, nvwgf2umx, écriture à 0x80010, au chargement) | 0 sur 11 |

- Performances à égalité (±5 %) : leurs lots de 32 draws compensent l'écriture des sommets en mémoire ; sans les lots, 9 img/s.
- Saccades : chez nous, un pipeline mesh jamais vu est converti par meshemu pendant le jeu (gel de 8 s au chargement et de 3,5 s en tournant, la 1re fois avec les arbres) ; rien de tel chez eux.
- Image : arbres identiques une fois remis ; traînées colorées du natif dans les deux. Téléphone : bug confirmé chez nous (écran gris de jour) ; chez eux la flèche haut ouvre l'appli de scan, non vérifié.
- Leur saut des ombres lointaines : +4 à 7 %, transposable chez nous.

## Lossless Scaling (génération d'images sur une 2e carte)

Profil qui marche : LSFG 3, adaptatif 30, flow scale 100, capture DXGI, génération sur la 2e carte. À 15–22 img/s de base, les mouvements rapides de caméra déforment (il faut 30–40 vraies images/s pour bien faire). Essais possibles : Queue target 1, ou X2 fixe.
