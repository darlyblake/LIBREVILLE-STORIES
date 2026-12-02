# INSPIRATIONS_TECHNIQUES.md

> Document de référence pour le développement de **LIBREVILLE STORIES**.  
> Objectif : étudier des projets existants, retenir leurs meilleures méthodes et construire nos propres systèmes adaptés à Libreville et au Gabon.

- **Projet cible :** LIBREVILLE STORIES
- **Dépôt principal :** https://github.com/darlyblake/LIBREVILLE-STORIES
- **Branche de travail :** `main`
- **Moteur actuel :** Godot 4.3
- **Principe :** s'inspirer des systèmes et des méthodes, puis les adapter proprement à notre architecture. Ne pas copier aveuglément un projet ni importer des ressources sans vérifier leur licence.

---

## 1. Conduite et physique des véhicules — inspiration principale

### OSDS — Open Source Driving Simulator
- **Dépôt :** https://github.com/simcruisegame/osds
- **Rôle :** référence principale pour concevoir l'expérience de conduite de LIBREVILLE STORIES.
- **Éléments à étudier :**
  - comportement du véhicule sur route et terrain ;
  - suspension, amortisseurs et réactions aux irrégularités ;
  - pneus, adhérence, freinage et accélération ;
  - transmission et comportement moteur ;
  - direction progressive et retour du volant/manette ;
  - caméras de conduite : troisième personne, proche/lointaine et vue intérieure ;
  - gestion des véhicules et du terrain en zones chargées ;
  - routes, trottoirs, ponts et raccords de terrain ;
  - météo et effets sur la conduite, lorsqu'ils sont réellement implémentés.
- **À adapter dans notre jeu :** une conduite agréable à la manette et au clavier, avec des véhicules gabonais variés (taxis, berlines, 4x4, utilitaires, bus et motos).
- **Découverte importante pendant l'audit :** le dépôt actuel (`main`) est désormais sous Unreal Engine 5.8, mais le tag Git `godot-final` conserve l'ancien client Godot en GDScript. On peut donc étudier et adapter du vrai code Godot, notamment `game/CarSpec.gd`, `game/Powertrain.gd`, `game/CarSuspension.gd`, `game/CarBody.gd` et `game/Drive.gd`, au lieu de tout réécrire depuis le C++. Le README actuel précise qu'il n'y a pas de trafic mobile dans la version annoncée. Le code du tag `godot-final` porte une licence MIT ; les modèles, données, textures et dépendances conservent leurs licences propres.
- **Priorité d'étude :** très élevée.

### CARLA — Autonomous Driving Simulator
- **Dépôt :** https://github.com/carla-simulator/carla
- **Rôle :** référence complémentaire pour les comportements routiers et la circulation.
- **Éléments à étudier :**
  - véhicules circulant dans un réseau routier ;
  - voies, intersections, feux et signalisation ;
  - comportements de circulation et scénarios ;
  - conditions météorologiques et visibilité ;
  - organisation des routes et des environnements de conduite.
- **À adapter :** règles de circulation locales, taxis, carrefours, ronds-points, contrôles routiers et comportements réalistes à Libreville.
- **Limites :** simulateur orienté conduite autonome, pas un jeu d'aventure avec personnage à pied. Ne pas reprendre toute son infrastructure pour le jeu.
- **Priorité d'étude :** élevée pour le trafic et les routes.

---

## 2. Déplacement du personnage, caméra et interactions

### Free City — GTA-Inspired Game Mechanics
- **Dépôt :** https://github.com/KishorePaul0205/Free-City---GTA-Inspired-Game-Mechanics-in-Unreal-Engine-5
- **Rôle :** piste de référence pour les mécaniques de personnage dans un jeu urbain moderne.
- **Éléments à étudier et à vérifier dans le code :**
  - contrôleur du personnage ;
  - déplacement, accélération et décélération ;
  - caméra troisième personne et suivi du joueur ;
  - transitions entre déplacement à pied et conduite ;
  - entrée et sortie d'un véhicule ;
  - organisation des commandes clavier/manette.
- **À adapter :** commandes cohérentes, mouvements naturels, caméra qui ne lutte pas contre les mouvements du joueur et transitions propres entre marche et conduite.
- **Limites :** prototype éducatif, pas un jeu complet. Le fichier LICENSE du dépôt indique MIT, tandis que le README présente le projet comme un prototype éducatif non destiné à un produit commercial. Ne pas intégrer de contenu ou d'assets avant d'avoir vérifié les conditions et l'intention de l'auteur.
- **Priorité d'étude :** élevée.

### Slash — Third-Person Action RPG
- **Dépôt :** https://github.com/Th3RoadNotTaken/Slash
- **Rôle :** référence complémentaire pour la qualité du contrôleur de personnage et des animations en troisième personne.
- **Éléments à étudier :**
  - contrôleur et locomotion ;
  - transitions entre marche, course, saut et autres actions ;
  - synchronisation des animations avec la vitesse et la direction ;
  - caméra troisième personne ;
  - collisions et interactions avec l'environnement ;
  - organisation des états du personnage.
- **À adapter :** un personnage civil crédible, avec des mouvements naturels, sans reprendre l'identité médiévale du projet.
- **Limites :** projet Unreal Engine orienté RPG médiéval ; aucune conduite automobile moderne à en tirer. Aucun fichier LICENSE n'a été trouvé à l'emplacement standard lors de l'audit : considérer le code comme non réutilisable tant qu'une licence explicite n'est pas confirmée.
- **Priorité d'étude :** élevée pour le personnage.

---

## 3. Ville, trafic, foule et simulation urbaine

### Unreal Engine City Sample — The Matrix Awakens
- **Page officielle :** https://www.unrealengine.com/en-US/blog/city-sample-a-free-project-that-showcases-unreal-engine-5-systems
- **Accès au projet :** https://www.fab.com/
- **Rôle :** grande référence de conception d'une ville vivante et de ses systèmes.
- **Éléments à étudier :**
  - découpage et chargement d'un grand environnement urbain ;
  - circulation des véhicules ;
  - foule et personnages non joueurs ;
  - organisation des bâtiments et des rues ;
  - entrées et sorties de véhicules ;
  - gestion des détails selon la distance ;
  - organisation des données d'une ville.
- **À adapter :** circulation et foule de Libreville, quartiers, marchés, arrêts de taxis, commerces, administrations, écoles et hôpitaux.
- **Limites :** projet de démonstration Unreal très exigeant en ressources. Ce n'est pas une base à importer telle quelle dans Godot. Respecter les conditions de licence Epic et celles des éléments tiers.
- **Priorité d'étude :** très élevée pour l'architecture urbaine, le streaming, la foule et le trafic.

### GT-Caliber
- **Dépôt :** https://github.com/zigarwei/GT-caliber
- **Rôle :** référence d'architecture et d'organisation de systèmes ambitieux de jeu.
- **Éléments à étudier :**
  - séparation des systèmes ;
  - organisation du code et des modules ;
  - tests automatisés ;
  - conception des systèmes de jeu et de rendu ;
  - méthodes de validation avant intégration.
- **À adapter :** architecture modulaire de LIBREVILLE STORIES, tests reproductibles et séparation entre personnage, véhicules, monde, PNJ et interface.
- **Limites :** projet Unreal Engine 5 ; ressources principales annoncées dans un sous-module privé volumineux. Plusieurs systèmes sont encore incomplets. Le code et les ressources ont des conditions de licence distinctes : code MIT annoncé, ressources du projet CC BY 4.0 annoncées et licences tierces à contrôler.
- **Priorité d'étude :** moyenne à élevée pour l'architecture et les tests.

---

## 4. Routes, bâtiments, décors et implantation de la ville

### Vilnius 3D Game
- **Dépôt :** https://github.com/bolivian-peru/vilnius-3d-game
- **Rôle :** référence de reconstruction d'une ville réelle en environnement 3D.
- **Éléments à étudier :**
  - passage de données géographiques à une scène 3D ;
  - implantation des bâtiments ;
  - proportions et alignement des rues ;
  - cohérence entre routes, bâtiments et terrain ;
  - organisation des données géographiques.
- **À adapter :** méthode de reconstruction de Libreville à partir de données géographiques fiables, dans le périmètre validé du projet.
- **Limites :** ce n'est pas un jeu complet ni une banque d'assets prête à intégrer. Vérifier les sources de données et licences.
- **Priorité d'étude :** élevée pour la ville et la géométrie urbaine.

### OpenCity
- **Dépôt :** https://github.com/webgl-games/opencity
- **Rôle :** référence complémentaire côté Godot pour l'organisation d'un environnement urbain.
- **Éléments à étudier :**
  - structure des scènes et des zones ;
  - organisation des éléments urbains ;
  - méthodes de placement et de gestion des objets ;
  - compatibilité des approches avec Godot.
- **À adapter :** organisation des quartiers et des éléments de décor dans notre projet Godot.
- **Limites :** prototype avec placeholders, pas une ville réaliste terminée. Ne pas prendre son apparence comme objectif graphique.
- **Priorité d'étude :** moyenne.

### Defy
- **Dépôt :** https://github.com/openfw-game/defy
- **Rôle :** piste secondaire pour examiner des choix d'organisation d'un projet de jeu Godot.
- **Éléments à étudier :** uniquement les systèmes réellement présents, leur structure et les solutions réutilisables après inspection.
- **Limites :** projet embryonnaire ; ne pas le considérer comme une base de jeu terminée.
- **Priorité d'étude :** faible, à réévaluer après audit.

---

## 5. Références visuelles et qualité des ressources

Pour les routes, bâtiments, façades, sols, végétation, mobilier, véhicules et textures, nous comparerons plusieurs références plutôt que de dépendre d'un seul dépôt :

1. **City Sample** : densité urbaine, variété des façades, mobilier, rues, signalisation, circulation et niveau de détail.
2. **Vilnius 3D Game** : cohérence géographique, proportions et implantation des bâtiments.
3. **OSDS** : routes, trottoirs, terrains et raccords utiles à la conduite.
4. **CARLA** : marquages, voies, intersections, signalisation et lisibilité du réseau routier.
5. **OpenCity** : organisation des scènes urbaines sous Godot, sans reprendre ses placeholders comme ressources finales.

### Règles pour nos ressources
- Chercher des modèles et textures de qualité de production, avec une licence claire.
- Privilégier les formats transférables (GLB/glTF, FBX, PNG, JPG, WAV/OGG), après vérification des matériaux, squelettes et animations.
- Ne pas supposer qu'un asset visible dans une démo est librement réutilisable.
- Ne pas extraire les ressources d'un jeu commercial ou d'une démo sans autorisation.
- Contrôler l'échelle, les collisions, les niveaux de détail (LOD), les matériaux et les performances avant intégration.
- Créer ou adapter les ressources qui donnent son identité à Libreville : architecture locale, marchés, commerces, panneaux, taxis, mobilier, végétation et détails de rue.

---

## 6. Identité de LIBREVILLE STORIES : ce qui ne doit pas être copié

Les dépôts servent de références techniques et visuelles. Le jeu final doit conserver sa propre identité :

- **Lieu :** Libreville et les zones du périmètre géographique validé du projet. Ne pas ajouter de routes, ponts ou échangeurs hors de ce périmètre sans validation.
- **Population :** personnages majoritairement gabonais et africains, avec diversité de morphologies, de visages, de vêtements et d'origines.
- **Transports :** taxis de Libreville rouge/blanc, taxis d'Akanda vert/blanc, taxis d'Owendo bleu/blanc, clandos, bus, motos et véhicules privés.
- **Ville :** quartiers, marchés, commerces, plages, administrations, établissements scolaires, hôpitaux, postes de police et casernes adaptés au contexte local.
- **Simulation :** routines des habitants, emplois, familles, commerces, circulation, météo, calendrier et événements selon les systèmes prévus dans le projet.
- **Histoire :** récit original de LIBREVILLE STORIES ; ne pas reprendre les personnages, missions, dialogues ou marques d'autres jeux.

---

## 7. Méthode de travail obligatoire

Aucun système ne doit être intégré au projet principal simplement parce qu'il paraît intéressant dans une vidéo ou une capture d'écran.

Pour chaque système :

1. **Auditer la référence** : ouvrir le dépôt, lire le README, examiner le code et identifier ce qui fonctionne réellement.
2. **Vérifier la licence** : distinguer code, modèles 3D, textures, sons, animations et dépendances.
3. **Documenter le comportement** : commandes, états, paramètres, dépendances, limites et performances.
4. **Faire un prototype isolé dans Godot 4.3** : ne pas casser les systèmes actuels du jeu.
5. **Tester** : clavier, manette, collisions, fluidité, stabilité et performances.
6. **Comparer** : vérifier que le prototype améliore réellement l'expérience.
7. **Intégrer dans `main`** : seulement après validation et avec une sauvegarde/commit clair.
8. **Vérifier le projet complet** : lancer le jeu, contrôler les erreurs et vérifier les systèmes déjà fonctionnels.

### Ordre de priorité proposé

| Ordre | Système | Référence principale |
|---:|---|---|
| 1 | Déplacement du joueur et caméra | Free City + Slash (références de conception ; code à vérifier/licence) |
| 2 | Conduite et physique des véhicules | OSDS |
| 3 | Routes, intersections et circulation | CARLA + City Sample |
| 4 | Ville, bâtiments et streaming | City Sample + Vilnius 3D Game |
| 5 | PNJ, foule et routines | City Sample, puis systèmes propres |
| 6 | Textures, matériaux, végétation et éclairage | Comparaison des références visuelles |
| 7 | Eau, météo et effets environnementaux | Étude ciblée des systèmes réellement disponibles |
| 8 | Optimisation et tests | GT-Caliber + outils Godot |

---

## 8. Fiche d'audit à remplir pour chaque dépôt

Avant de retenir un élément, compléter :

- **Dépôt / fichier / scène :**
- **Système étudié :**
- **Fonctionnalité réellement opérationnelle :**
- **Moteur et version :**
- **Code réutilisable directement :** oui / non / partiellement
- **Adaptation nécessaire pour Godot :**
- **Assets disponibles et formats :**
- **Licence du code :**
- **Licence des assets et dépendances :**
- **Performances observées / matériel de test :**
- **Prototype à réaliser :**
- **Résultat des tests :**
- **Décision :** retenir / adapter / abandonner

---

## 9. Règle finale

**Nous ne cherchons pas à transformer LIBREVILLE STORIES en copie d'un autre jeu.** Nous étudions les meilleures solutions de plusieurs projets spécialisés : OSDS pour la conduite, Free City et Slash pour le personnage, City Sample pour la ville vivante, CARLA pour les règles de circulation, Vilnius 3D Game pour la reconstruction urbaine et GT-Caliber pour l'organisation technique.

Les dépôts Unreal ne sont pas directement convertibles en projets Godot. Le code devra généralement être réécrit ou adapté ; certains modèles, textures, sons et animations peuvent être transférables si leurs formats et leurs licences le permettent.

Chaque amélioration doit être testée séparément, puis intégrée au jeu seulement si elle apporte un gain réel sans dégrader les fonctionnalités existantes.


---

## 10. Premier audit technique — personnage et conduite (30 novembre 2026)

Cet audit porte sur les fichiers consultés dans la branche `main` de LIBREVILLE STORIES et sur les fichiers de référence accessibles. Il s'agit d'une inspection statique du code : les projets n'ont pas encore été exécutés côte à côte sur le PC cible.

### 10.1 Déplacement du personnage — état actuel

**Fichier cible :** `game/scripts/player.gd`  
**Entrées :** `game/scripts/input_config.gd` et `project.godot`

Constats vérifiés dans le code :
- Le personnage utilise `CharacterBody3D` et `move_and_slide()`.
- Le déplacement est calculé par rapport au yaw de la caméra, puis le corps tourne vers la direction du déplacement.
- Le stick gauche est lu par `Input.get_vector()`, avec une seconde lecture directe des manettes connectées comme secours.
- Le stick droit est traduit en actions `camera_look_*` dans `input_config.gd`.
- `_update_gamepad_camera()` modifie `_camera_orbit_offset`, mais ne met pas immédiatement à jour `_camera_yaw` ni le yaw du pivot. La synchronisation horizontale se fait ailleurs, notamment au recentrage lorsque le joueur ne bouge plus. Cela peut donner une réponse retardée ou incohérente du stick droit pendant le déplacement.
- Le script gère dans le même fichier locomotion, caméra, escalade, combat, rechargement, interactions, effets de pluie et transition vers les véhicules. Cette concentration rend les régressions difficiles à isoler.
- Le freinage horizontal à l'arrêt utilise `acceleration * 1.35`, alors que l'accélération au déplacement utilise `acceleration`. Cette décélération forte mérite une mesure et un réglage séparés.
- Les animations sont choisies à partir de la vitesse et de plusieurs drapeaux, mais il faut vérifier en jeu la synchronisation réelle entre vitesse, direction, rotation du corps et animation.

**Décision provisoire :**
- Ne pas remplacer tout le contrôleur d'un seul coup.
- Séparer à terme locomotion, caméra, animation et interaction véhicule.
- Corriger et tester d'abord la réponse du stick droit et la relation caméra/déplacement.
- Définir une locomotion avec accélération, décélération, rotation, contrôle aérien et transitions d'animation testables séparément.

### 10.2 Référence personnage — Free City et Slash

**Free City** documente un prototype Blueprint avec déplacement troisième personne, caméra de suivi, changement d'état à pied/véhicule et entrée/sortie de voiture. C'est une référence de structure de gameplay, mais son README indique des meshes et animations placeholders : ce n'est pas une référence de qualité finale des animations.

**Slash** documente Enhanced Input, Inverse Kinematics, IK Rig, Animation Blueprints/Montages, navigation et états d'IA. Ces méthodes sont pertinentes pour étudier la locomotion et les transitions d'animation, mais le projet est sous Unreal Engine 5.1 et ne fournit pas de contrôleur Godot directement réutilisable. En l'absence de licence explicite confirmée, ne pas copier son code ou ses assets.

**Conclusion personnage :** ces deux dépôts servent à comparer l'architecture et les comportements. Il faut chercher ou créer un prototype Godot 4 propre pour valider le ressenti à la manette, avec priorité au contrôle caméra indépendant du mouvement.

### 10.3 Conduite — état actuel

**Fichier cible :** `game/scripts/vehicle_controller.gd`  
**Profils :** `game/scripts/vehicles/vehicle_profile_database.gd` et `data/vehicles/vehicle_profiles.json`

Constats vérifiés dans le code :
- Le véhicule hérite de `VehicleBody3D`.
- Les roues physiques `VehicleWheel3D` sont configurées selon l'essieu directeur et l'essieu moteur du profil.
- Les profils stockent masse, centre de gravité, vitesse maximale, accélération, freinage, empattement, voie, angle de braquage, adhérence et paramètres de suspension.
- L'accélération et le freinage sont principalement pilotés par des valeurs globales converties en force moteur/frein ; ce n'est pas encore un groupe motopropulseur complet avec courbe de couple, boîte, différentiel et modèle de pneu détaillé.
- L'angle de braquage diminue avec la vitesse et évolue progressivement.
- Les roues visuelles sont détectées dans le modèle et classées par position. Cette détection automatique doit rester contrôlée : un GLB dont les roues sont fusionnées ou mal nommées peut encore produire une classification incorrecte.
- Quatre modes de caméra sont prévus : extérieur proche, extérieur éloigné, cockpit et cinématique.
- L'audio moteur est actuellement construit à partir de tonalités synthétiques simples liées à la vitesse et à l'accélérateur ; il ne représente pas encore un modèle sonore moteur détaillé.
- Les effets de pluie sur les roues, la carrosserie et le pare-brise existent comme premières couches visuelles ; ils ne constituent pas un modèle physique complet de l'eau sur les surfaces.

**Décision provisoire :**
- Conserver les profils et l'intégration des véhicules comme base de données/presentation, mais ne pas considérer la physique actuelle comme une conduite réaliste finalisée.
- Évaluer un prototype indépendant basé sur les principes de la version Godot historique d'OSDS.
- Comparer les résultats à la conduite actuelle avant de décider d'une migration du contrôleur.

### 10.4 Référence conduite — OSDS, code Godot historique

**Dépôt :** https://github.com/simcruisegame/osds  
**Référence de code :** https://github.com/simcruisegame/osds/tree/godot-final  
**Licence du code au tag :** MIT

Fichiers Godot examinés :
- `game/CarSpec.gd` : paramètres physiques par véhicule, unités SI, masse, géométrie, pneus, direction, freinage, moteur, transmission et suspension.
- `game/Powertrain.gd` : corps rigide, contacts de roues, forces des pneus, motricité, boîte, embrayage, freinage et aides électroniques.
- `game/CarSuspension.gd` : ressorts, barres antiroulis, amortisseurs et répartition de couple du différentiel.
- `game/CarBody.gd` : montage du modèle, pivots de roues, roues directrices, feux stop et présentation du véhicule.
- `docs/cars.md` et `docs/controls.md` : méthode de calibration, commandes et réglages manette.

Méthodes à reprendre dans un prototype :
- un fichier de données par véhicule, sans dupliquer le code physique ;
- séparation entre physique, données du véhicule et présentation visuelle ;
- contacts par roue et sous-pas physiques ;
- suspension indépendante, amortissement et barre antiroulis ;
- courbes de couple, rapports de boîte et différentiel ;
- glissement longitudinal et latéral des pneus ;
- commandes analogiques avec zone morte, courbe de réponse et retour progressif du braquage ;
- calibration par essais reproductibles : accélération, freinage, adhérence latérale et stabilité.

**Important :** OSDS a migré son client principal vers Unreal Engine. Le tag `godot-final` est une référence historique conservée sur Git ; il faut vérifier la compatibilité exacte avec Godot 4.3 et les dépendances avant de reprendre des scripts. Le code MIT n'annule pas les licences propres aux modèles, textures, données et autres ressources.

### 10.5 Plan de prototypes et critères d'acceptation

| Prototype | Contenu | Critères de validation |
|---|---|---|
| P1 — caméra/personnage | scène vide, personnage simple, caméra troisième personne, stick gauche et droit | le stick droit tourne la caméra immédiatement ; le stick gauche déplace dans la direction attendue ; pas de rotation caméra parasite ; arrêt et changement de direction fluides |
| P2 — locomotion | accélération/décélération, rotation, saut, pentes et animations | vitesse stable ; transitions propres ; pas de glissement excessif ; pas de vibration au sol ; collisions fiables |
| V1 — conduite | un véhicule de test, données séparées, quatre roues indépendantes | direction progressive ; freinage prévisible ; accélération contrôlable à la gâchette ; roues avant directrices et roues motrices conformes au profil |
| V2 — physique OSDS adaptée | suspension, pneus, transmission et différentiel | comparaison répétable des distances de freinage, accélération, tenue de route et stabilité |
| V3 — présentation | cockpit, caméras, feux, audio et pluie | aucun élément visuel ne pilote la physique ; caméra et sons restent synchronisés avec le véhicule |

**Règle de fusion :** aucun prototype ne remplace les scripts actuels tant que les tests clavier/manette, collisions, stabilité, performances et transitions à pied/véhicule ne sont pas validés sur une scène de test et sur le projet complet.
