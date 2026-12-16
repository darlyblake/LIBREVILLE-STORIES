# LIBREVILLE STORIES

Jeu 3D en monde ouvert inspiré de Libreville, au Gabon.

## Vision

Créer progressivement une ville explorable en 3D, avec une ambiance semi-réaliste et une carte inspirée des quartiers de Libreville. Le développement commence par l'exploration à pied ; véhicules, missions et activités viendront ensuite.

## Technologie et cible

- **Moteur :** Godot 4.3 (version de référence actuelle)
- **Rendu actuel :** Compatibility (OpenGL), avec une architecture de qualité graphique réglable
- **Plateformes visées :** Windows, Linux, PlayStation 4/5 et Xbox One/Series X|S
- **Mode de lancement :** solo hors ligne
- **Multijoueur :** prévu pour une version ultérieure ; aucune dépendance réseau obligatoire au lancement
- **Qualité par défaut :** élevée ; profils Performance, Équilibrée, Élevée et Ultra
- **Affichage :** résolution de fenêtre 1280 × 720 par défaut, plein écran configurable
- **Carte :** géométries OpenStreetMap converties en meshes 3D regroupés
- **Graphismes :** options indépendantes pour ombres, bâtiments, végétation et textures de routes
- **Objectif visuel :** conserver les assets et textures de haute qualité ; les joueurs choisissent le niveau adapté à leur matériel

**Note portage console :** les versions PlayStation et Xbox nécessitent l'approbation des constructeurs, les SDK/devkits et un portage Godot sous licence. La disponibilité de Godot 4 pour PS4 et Xbox One doit être confirmée avec un prestataire avant de garantir ces versions. Voir [l'architecture multiplateforme](docs/MULTIPLATFORM_ARCHITECTURE.md).

## Première zone prévue

Centre-ville, Louis, Glass, Nombakélé, Mont-Bouët, Nkembo et Akébé.

Ces noms définissent le périmètre de travail. La zone technique actuelle est une emprise rectangulaire provisoire autour de Libreville ; elle ne constitue pas une limite administrative officielle ni une reproduction certifiée des quartiers.

## État du projet

- [x] Dépôt Godot initialisé
- [x] Contrôles de déplacement et caméra de troisième personne
- [x] Première extraction OpenStreetMap contrôlée : 4 503 voies et 49 359 empreintes de bâtiments
- [x] Générateur Godot des routes et bâtiments 3D ajouté
- [x] Fichiers GeoJSON vérifiés et intégrés dans le dépôt : 4 503 voies, 49 359 bâtiments, 2 595 POI et 256 éléments environnementaux
- [x] Couche dédiée aux noms OSM de localités/quartiers (localities.geojson) ajoutée au moteur ; extraction fraîche en cours après fusion
- [x] Attribution OpenStreetMap affichée dans la scène
- [x] Première passe de détails de façades (fenêtres et portes stylisées) regroupés en meshes ; validation Godot CI en cours sur la PR dédiée
- [x] Liste de contrôle de finalisation de la carte : [docs/MAP_COMPLETION_CHECKLIST.md](docs/MAP_COMPLETION_CHECKLIST.md)
- [x] Validation Godot 4.3 sous OpenGL Compatibility (Mesa/llvmpipe) : scène chargée et 4 503 routes + 49 359 bâtiments générés
- [x] Première découpe de gameplay intégrée : 72 secteurs de quartiers et 6 regroupements d'arrondissement ; 13 frontières communes alignées sur des routes OSM et 2 sur des éléments naturels
- [x] Référentiel des quartiers confronté à la loi n°020/2025 du 27 juin 2025 ; huit rattachements corrigés et registre des noms manquants créé dans data/osm/REFERENTIEL_QUARTIERS_2025.json
- [ ] Compléter les points et polygones des quartiers cités par le référentiel 2025 mais absents des 72 secteurs OSM actuels ; les listes officielles ne constituent pas des géométries SIG
- [x] Téléporteurs contrôlés par les polygones de gameplay : exclusion du repère « Libreville », vérification de l'appartenance au quartier, marge de sécurité dans la carte et conversion du repère local vers le repère global
- [ ] Vérification visuelle des contours dans QGIS et Godot sur le PC cible ; les limites restent provisoires et non officielles
- [ ] Test de déplacement/atterrissage après téléportation et mesure des performances dans Godot sur le PC cible
- [x] Relief régional SRTM1 étendu intégré au monde 3D : grille 668 × 743 à environ 30 m, chargement en blocs avec collision et ombrage topographique ; le relief naturel n'est pas aplati
- [x] Tuile Copernicus GLO-30 téléchargée et comparée automatiquement au SRTM ; rapport conservé dans [data/terrain/copernicus_srtm_comparison.json](data/terrain/copernicus_srtm_comparison.json) ; les rasters de comparaison et la source sont disponibles dans l'[artefact GitHub Actions](https://github.com/darlyblake/LIBREVILLE-STORIES/actions/runs/46687897412)
- [ ] Validation de précision des pentes de chaussées, carrefours, ponts et tabliers, niveaux d'eau, limites administratives officielles, surface océan/mer et mobilier urbain détaillé
- [ ] Chargement par secteurs et optimisation avancée
- [x] Architecture cible multiplateforme documentée : [docs/MULTIPLATFORM_ARCHITECTURE.md](docs/MULTIPLATFORM_ARCHITECTURE.md)

## Lancer le projet

1. Installer Godot 4.3 ou une version 4.x compatible.
2. Cloner le dépôt.
3. Ouvrir le dossier du projet dans Godot.
4. Lancer la scène principale avec F6/F5.

Le DEM SRTM utilisé par le jeu est déjà versionné dans `data/terrain/` : aucun téléchargement AWS ou compte EC2 n'est nécessaire pour tester la scène. La comparaison Copernicus est automatisée et documentée dans [docs/WORKFLOW_RELIEF_COPERNICUS_SRTM.md](docs/WORKFLOW_RELIEF_COPERNICUS_SRTM.md).

Les données cartographiques doivent être présentes dans data/osm/roads.geojson, data/osm/buildings.geojson, data/osm/pois.geojson, data/osm/environment.geojson et data/osm/localities.geojson. Si elles ne sont pas encore dans le dépôt, télécharger l'artefact « libreville-osm-extraction » depuis l'onglet Actions du dépôt et placer les fichiers dans data/osm/.

## Attribution et licence des données

Les géométries de base proviennent d'OpenStreetMap et sont soumises à l'ODbL 1.0. Attribution à afficher dans le jeu et ses crédits : **© OpenStreetMap contributors**. Les données OSM ne fournissent pas systématiquement les hauteurs, les niveaux, les détails de façade ni les limites exactes des quartiers. Les hauteurs générées dans le prototype sont des estimations visuelles, pas des mesures réelles.

## Contributions

Les changements sont réalisés sur main avec des commits ciblés. Toute version de carte doit être vérifiée dans Godot avant d'être déclarée jouable.

## Maquette de l'échangeur du PK5

La référence historique et la première lecture des niveaux sont classées dans [data/maquettes/pk5/README.md](data/maquettes/pk5/README.md), avec le schéma de travail [implantation_pk5.json](data/maquettes/pk5/implantation_pk5.json). La première phase concerne uniquement les chaussées, les bretelles, les talus et les espaces libres. Les bâtiments seront implantés après validation de la voirie.


## Organisation des ressources

Les ressources du jeu sont classées dans `assets/` par catégorie et usage :

- `assets/models/characters/` : personnages, avec `workers/` pour les modèles de métiers.
- `assets/models/baie_des_rois/construction/` : engins et équipements de chantier.
- `assets/models/baie_des_rois/skatepark/` : skateurs et modules de skate.
- `assets/models/baie_des_rois/activities/` : modèles de terrains et activités.
- `assets/models/baie_des_rois/cranes/` : grues de chantier.
- `assets/textures/` : textures PBR et cartes associées.
- `assets/vegetation/source/` : sources Blender de végétation.
- `game/scripts/` : logique du jeu ; les scripts de mouvement restent dans `game/scripts/vehicles/` et les profils humanoïdes dans `game/scripts/`.
- `game/` : scènes, scripts et shaders Godot.
- `data/`, `docs/`, `tools/` : données, documentation et outils de production.

Les ressources référencées par les scènes et scripts ne doivent pas être supprimées sans audit des dépendances. Les archives de travail ne sont pas considérées comme des ressources de jeu actives.
