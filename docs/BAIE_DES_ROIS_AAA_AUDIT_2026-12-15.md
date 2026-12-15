# Audit de démarrage AAA — Baie des Rois
Date : 15 décembre 2026
Dépôt : `darlyblake/LIBREVILLE-STORIES`
Branche auditée : `main`

## Objet
Établir l'état vérifiable avant la finalisation AAA. Cet audit est documentaire et fondé sur les fichiers présents dans `main`. Il ne constitue pas une validation visuelle de la scène en cours d'exécution.

## 1. Socle cartographique et ressources existantes

- La source cartographique de référence est `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb`.
- L'inventaire V01 existant rapporte 513 objets, dont 462 maillages, 1 161 949 sommets et 528 564 polygones Blender. Les textures référencées sont empaquetées dans le GLB.
- L'emprise locale rapportée est d'environ 1 400 × 1 300 m. L'inventaire précise expressément que cela ne valide pas le géoréférencement réel.
- Le chargeur `game/scripts/zone_world_root.gd` instancie V01, centre sa boîte englobante sur `MAP_WORLD_ANCHOR = Vector3(-1790, 0, -570)`, puis ajoute végétation, herbe interactive, sable et collision. Ce recentrage n'est pas un recalage GPS objet par objet.
- La source V01 ne doit pas être écrasée. Les futures améliorations cartographiques doivent être livrées séparément.

## 2. Implantation GPS déjà documentée

Le document `docs/BAIE_DES_ROIS_IMPLANTATION_GPS.md` et `game/scripts/baie_des_rois_survey.gd` contiennent trois points GPS communiqués pour deux rangées de kiosques :

- P1 : latitude 0.40392567507842964, longitude 9.431029723961437.
- P2 : latitude 0.4038486056410187, longitude 9.430125017741204.
- P3 : latitude 0.403847888849537, longitude 9.431017268453365.

La distance P1–P2 est estimée à 101,1 m ; l'écart indicatif entre rangées est d'environ 8,51 m. Les reculs de 6,5 m et 4,5 m sont documentés comme hypothèses de représentation et non comme mesures topographiques. Le document signale aussi des surfaces végétalisées OSM à conserver selon leurs contours, sans les remplacer par des rectangles décoratifs.

**Conséquence :** aucune nouvelle implantation de kiosque, restaurant, aire de jeux ou chantier ne doit être inventée à partir de l'ancre historique seule. Il faut utiliser les données OSM, les références visuelles et les emplacements validés.

## 3. Systèmes de gameplay déjà présents dans le code

- `game/scripts/baie_des_rois_kiosk.gd` : kiosque interactif, stock, produits, gérant PNJ, menu d'achat et collision.
- `game/scripts/baie_des_rois_restaurant.gd` : menu de restauration, stock, commande, paiement, effet sur la faim et gérant PNJ.
- `game/scenes/baie_des_rois_restaurant.tscn` : scène de restaurant qui référence un modèle GLB généré.
- `game/scripts/ambient_population.gd` : piétons ambiants, réseau piéton, destinations et écoute des changements d'activité de la simulation.
- `game/scripts/life_simulation_manager.gd` et `population_manager.gd` : simulation des activités et données de résidents.
- `tools/test_baie_des_rois_gameplay.gd` : test smoke qui vérifie la création des nœuds de kiosque/restaurant, du gérant, des collisions et des interfaces.

Ces fichiers montrent que des fondations existent. Ils ne prouvent pas encore que les restaurants sont correctement placés dans le quartier, que le joueur peut traverser tous leurs intérieurs, ni que les activités de loisir et de chantier disposent d'acteurs animés complets.

## 4. Génération Blender déjà préparée — mais livrables GLB à produire

Le dépôt contient les générateurs suivants :

- `tools/blender/build_baie_des_rois_assets.py`
- `create_baie_des_rois_kiosk.py`
- `create_baie_des_rois_kiosk_type_b.py`
- `create_baie_des_rois_restaurants.py`
- `create_baie_des_rois_props.py`
- `create_baie_des_rois_missing_assets.py`

L’ancien build central attendait 15 fichiers GLB, alors que le besoin initial énumérait 13 éléments. Il prévoyait en plus un restaurant intérieur et des équipements de chantier, et son contrôle comportait une incohérence de comptage (15 dans le code, 13 dans le message d’erreur). Cette génération fixe ne prouvait pas que les éléments étaient absents de la carte V01 ou des bibliothèques déjà présentes.

**Décision corrective du 15 décembre :** le workflow `.github/workflows/build-baie-des-rois-assets.yml` a été remplacé par un audit Blender 4.3.2 en lecture seule. Il inventorie les objets, matériaux, textures embarquées dans V01 et les fichiers de modèles déjà présents dans `assets/models/`. Il publie un rapport comme artefact GitHub Actions et ne crée, ne déplace ni ne commit aucun GLB. Le générateur historique `tools/blender/build_baie_des_rois_assets.py` est désormais désactivé pour éviter toute génération aveugle.

## 5. Risques et priorités

### P0 — Inventorier avant toute création
1. Exécuter le workflow d’audit Blender en lecture seule.
2. Examiner les objets candidats par catégorie et leurs dimensions dans le rapport.
3. Comparer visuellement les candidats à la scène V01 et aux photos de référence.
4. N’autoriser une génération que pour un manque confirmé ou un objet existant jugé insuffisant, en réutilisant d’abord les matériaux et textures déjà disponibles.

### P1 — Éviter les doublons et placements fictifs
1. Vérifier si `game/scripts/baie_des_rois.gd` est réellement instancié dans la scène jouée.
2. Comparer ses anciennes géométries de promenade/eau/pelouses avec V01 et les données OSM : ce script contient des formes décoratives paramétriques et ne doit pas être activé aveuglément sur V01.
3. Confirmer les points d'attache des restaurants et loisirs à partir des bâtiments/espaces effectivement présents.
4. Conserver les huit kiosques GPS documentés uniquement après contrôle visuel des reculs et accès.

### P2 — Rendre les espaces vivants
1. Faire évoluer les gérants de kiosques/restaurants au-delà d'un simple mouvement d'attente : service, préparation, échanges et pauses.
2. Ajouter les clients et les files d'attente avec limites de densité.
3. Ajouter des activités de chantier liées à des postes de travail et des animations adaptées.
4. Ajouter des activités de parc et de promenade : jeux, ballon, sport, bancs, discussions et familles.
5. Relier les acteurs à la simulation de vie existante sans instancier toute la population globale dans cette seule zone.

### P3 — Validation visuelle et performances
- Captures de revue Blender et Godot pour l'ensemble de la zone.
- Contrôle des portes, accès, collisions, sols, navigation et limites littorales.
- Mesures de FPS, mémoire et nombre d'acteurs actifs sur le PC cible.
- LOD, instancing et désactivation des animations à distance selon mesures réelles.

## 6. Limites de cet audit

- Aucun rendu Godot en temps réel n'a été exécuté dans cette session.
- Aucun fichier Blender n'a été ouvert ou modifié dans un processus Blender local.
- Le nombre d'assets GLB générés n'est pas déclaré comme acquis.
- Les restaurants, kiosques et loisirs ne sont pas déclarés comme entièrement jouables.
- Les emplacements non confirmés restent à vérifier ; aucune coordonnée nouvelle n'est inventée.

## Décision
Commencer par le workflow Blender déjà présent, car il produit les ressources exactes attendues par le code existant. Ensuite seulement, contrôler les scènes Godot et corriger les points d'intégration avant d'ajouter de nouvelles fonctionnalités.


## Mise à jour corrective — 15 décembre 2026

Le workflow de génération automatique a été remplacé. Le nouvel audit `tools/blender/audit_baie_des_rois_existing_assets.py` ne modifie jamais le GLB source. Il inventorie aussi les modèles existants sous `assets/models/` et la bibliothèque de textures. La détection par mots-clés sert uniquement à repérer des candidats : une validation visuelle reste obligatoire. Aucun élément de la liste initiale n’est déclaré manquant sur la seule base de l’absence d’un nom correspondant.
