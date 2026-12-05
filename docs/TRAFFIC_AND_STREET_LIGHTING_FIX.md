# Correctif trafic et éclairage public

Branche : `fix/traffic-world-alignment-streetlights`

## Diagnostic confirmé dans le code

- La carte V01 et le joueur sont alignés sur `MAP_WORLD_ANCHOR = (-1790, -570)` dans `zone_world_root.gd`.
- `traffic_manager.gd` convertissait les coordonnées GPS OSM en mètres autour de `(0, 0)`, sans appliquer cet ancrage. Les routes pouvaient donc être chargées, mais se trouver à environ 1,9 km du joueur : aucune voiture n'était sélectionnée dans le rayon d'apparition de 520 m.
- Le catalogue des véhicules légers existe déjà dans `assets/models/vehicles/traffic/` avec berline, SUV, taxi, police, pickup, fourgon, bus et camions. Le problème principal constaté est donc leur placement, pas l'absence des fichiers GLB.

## Changements proposés

- Ajouter l'ancrage de la Baie des Rois à la conversion GPS → monde dans `traffic_manager.gd`.
- Ajouter `street_lighting_manager.gd`, chargé par `main.tscn`. Il recherche les objets dont le nom identifie un lampadaire, crée une lumière chaude au sommet de chaque objet reconnu et ne garde actives que les 32 lumières les plus proches du joueur, dans un rayon de 220 m.
- Les lumières s'allument entre 18 h et 6 h selon l'horloge du jeu. Les ombres des petites sources sont désactivées pour limiter le coût GPU.

## Limite à vérifier dans Godot

Le GLB de la Baie des Rois doit exposer les poteaux/lampadaires sous des noms reconnaissables (par exemple `Lampadaire_01`, `StreetLight_01` ou `Lamp_01`). Au lancement, le script affiche le nombre de lampadaires détectés. S'il affiche zéro, il faudra auditer les noms réels des nœuds du GLB et ajouter leur convention exacte ; le script ne fabrique pas de poteaux qui n'existent pas dans la scène.

## Validation requise

- Lancer la scène à 12 h : aucune lumière de lampadaire ne doit être active.
- Régler l'horloge à 19 h : les lampadaires détectés proches du joueur doivent s'allumer.
- Vérifier que les voitures apparaissent sur les routes proches du joueur et suivent les tronçons OSM.
- Vérifier les logs : nombre de routes, véhicules créés et lampadaires détectés.
- Tester sur la configuration graphique faible (GT 730 / UHD 620) et vérifier les performances.

Ce correctif n'est pas fusionné dans `main`. Aucune validation d'exécution Godot n'est revendiquée à ce stade.
