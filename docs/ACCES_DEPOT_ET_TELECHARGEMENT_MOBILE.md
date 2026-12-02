# Accéder à LIBREVILLE-STORIES depuis le téléphone

Tu peux consulter le dépôt depuis Android sans être devant ton ordinateur.

## 1. Ouvrir le dépôt

- Dépôt : https://github.com/darlyblake/LIBREVILLE-STORIES
- Branche de travail : `main`
- Dossier des scripts de comparaison : https://github.com/darlyblake/LIBREVILLE-STORIES/tree/main/tools/terrain
- Documentation topographique : https://github.com/darlyblake/LIBREVILLE-STORIES/blob/main/docs/ACQUISITION_CONTROLE_DONNEES_TOPOGRAPHIQUES.md

Dans l'application GitHub ou le navigateur du téléphone, ouvre le dépôt puis le fichier voulu. Il n'est pas nécessaire d'installer AWS ni de créer un compte AWS pour consulter ou télécharger le fichier public.

## 2. Quelle donnée télécharger ?

La donnée recherchée est le **GeoTIFF Copernicus DEM GLO-30 de la tuile N00_00_E009_00**, qui couvre Libreville.

Téléchargement direct :
https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N00_00_E009_00_DEM/Copernicus_DSM_COG_10_N00_00_E009_00_DEM.tif

Ce n'est pas AWS EC2. Il s'agit d'un fichier d'altitude public hébergé sur AWS S3. Le téléchargement direct dans le navigateur du téléphone peut fonctionner, mais le fichier est potentiellement volumineux : si le téléphone manque d'espace ou si le téléchargement est interrompu, attends d'être sur un Wi-Fi stable ou télécharge-le depuis le PC.

## 3. Ce que j'ai préparé dans le dépôt

- `tools/terrain/compare_dem_sources.py` : aligne le Copernicus sur la grille SRTM déjà présente et calcule les écarts.
- `tools/terrain/download_and_compare_copernicus.ps1` : télécharge le GeoTIFF et lance la comparaison sous Windows PowerShell.
- Les résultats seront créés dans `build/terrain-comparison/` : rasters comparables et statistiques JSON.

## 4. Quand tu seras devant le PC

Depuis le terminal PowerShell, à la racine du dépôt :

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\terrain\download_and_compare_copernicus.ps1
```

Le script installe `numpy` et `rasterio` dans l'environnement Python courant. Si tu préfères ne pas installer de dépendances dans ton Python global, crée d'abord un environnement virtuel.

## 5. État honnête

Les scripts et cette procédure sont enregistrés dans le dépôt. Le GeoTIFF Copernicus lui-même n'a pas encore été ajouté à Git : l'environnement de travail actuel ne parvient pas à résoudre l'adresse du serveur AWS, donc je ne peux pas confirmer le téléchargement. Le fichier ne sera pas ajouté au dépôt tant qu'il n'aura pas été récupéré et contrôlé. Le raster SRTM existant reste inchangé.

Important : Copernicus GLO-30 est un modèle numérique de surface (MNS), pas un modèle de terrain nu. On le compare au SRTM sans faire de moyenne automatique et sans l'utiliser directement comme altitude précise des chaussées.
