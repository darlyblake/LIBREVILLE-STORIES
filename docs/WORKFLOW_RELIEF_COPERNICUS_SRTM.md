# Préparation automatique des données de relief

## Ce qui se passe automatiquement

Le workflow GitHub Actions `Compare Copernicus and SRTM terrain` télécharge, sur un runner Linux GitHub, la tuile Copernicus GLO-30 couvrant Libreville. Il la reprojette sur la grille SRTM étendue déjà versionnée dans le dépôt et produit :

- `data/terrain/copernicus_srtm_comparison.json` : rapport numérique conservé dans `main` ;
- trois GeoTIFF de comparaison : Copernicus aligné, SRTM de référence et différence Copernicus moins SRTM ;
- la tuile GeoTIFF Copernicus d'origine.

Les GeoTIFF volumineux restent dans l'artefact Actions (conservation 30 jours) et ne sont pas ajoutés à l'historique Git. Le rapport JSON, léger, est lui ajouté au dépôt par le workflow.

## Pourquoi le MNS Copernicus ne remplace pas automatiquement le SRTM

Copernicus GLO-30 est un modèle numérique de surface (MNS/DSM). Les bâtiments et la végétation peuvent donc influencer les altitudes. Le SRTM est lui aussi un produit radar avec ses propres limites. Une différence entre les deux n'est pas automatiquement une erreur et les deux grilles ne doivent pas être moyennées sans analyse.

Le jeu continue donc à utiliser le DEM SRTM déjà intégré tant que la comparaison, les contrôles de datum vertical et la validation du périmètre n'ont pas justifié une autre décision. Cette précaution évite de déplacer artificiellement les routes, les ponts et le niveau de la mer.

## Où récupérer les résultats

Dans GitHub : dépôt → **Actions** → workflow **Compare Copernicus and SRTM terrain** → dernière exécution réussie → **Artifacts** → `libreville-copernicus-srtm-comparison`.

Le rapport synthétique est aussi versionné dans `data/terrain/copernicus_srtm_comparison.json` après la réussite du workflow.

## Lancer le projet pour les tests

Le téléchargement du dépôt contient déjà le DEM SRTM utilisé par le jeu (`data/terrain/libreville_dem_extended_f32.bin` et son JSON). Aucun compte AWS, AWS CLI ou serveur EC2 n'est nécessaire pour ouvrir le projet dans Godot.

1. Récupérer/cloner `main`.
2. Ouvrir le dossier dans Godot 4.3.
3. Laisser Godot importer les ressources.
4. Lancer le projet avec F6/F5.

Le workflow de comparaison est indépendant du lancement du jeu : son échec éventuel ne bloque pas le chargement du DEM SRTM existant.

## Limites de validation

Le workflow vérifie l'accès à la tuile, la présence d'une zone de recouvrement et la production des rasters et statistiques. Il ne certifie ni la limite administrative de la commune, ni l'altitude de chaque chaussée, ni les tabliers des ponts, ni les pentes de carrefours. Ces éléments doivent être contrôlés avec des données locales plus précises et dans Godot/QGIS.
