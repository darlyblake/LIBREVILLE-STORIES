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

Le build central attend 13 fichiers GLB : deux kiosques, trois variantes de restaurants, un palmier, un banc, un lampadaire, un pavillon, une aire de jeux, une table de pique-nique, une fontaine et un massif tropical.

**Constat important au moment de cet audit :** l'arborescence de `main` ne contient pas encore de fichiers sous `assets/models/baie_des_rois/`, alors que plusieurs scènes/scripts Godot les référencent. Le workflow `.github/workflows/build-baie-des-rois-assets.yml` est conçu pour lancer Blender 5.3, produire ces assets, exécuter le smoke test Godot 4.3, puis committer les GLB sur `main`. Le workflow est déclenché par modification des scripts générateurs ou manuellement depuis GitHub Actions.

## 5. Risques et priorités

### P0 — Construire et intégrer les assets attendus
1. Exécuter le workflow de génération Blender existant.
2. Vérifier la présence et la taille des 13 GLB attendus.
3. Importer les GLB dans Godot 4.3 et exécuter le test smoke.
4. Corriger toute erreur d'export, d'import ou de ressource manquante avant d'activer le placement.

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
