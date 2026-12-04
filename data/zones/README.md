# Cartes du monde — zones indépendantes

L'ancienne génération globale Libreville (DEM + couches OSM complètes) est désactivée dans la scène active. Les données historiques restent dans le dépôt comme références et ne sont pas supprimées.

## Zones prévues

- `baie_des_rois/`
- `jeanne_ebori/`
- `louis/`
- `sainte_marie/`
- `port_mole/`

## Règles d'intégration

1. Chaque carte fournie doit être rangée dans son dossier de zone.
2. Chaque zone doit préciser son emprise GPS WGS84 (latitude/longitude), son origine locale, son unité (mètres), son système vertical et la date/source des données.
3. Les zones doivent partager la même origine géographique et le même référentiel d'altitude pour éviter les décalages aux raccordements.
4. Ne pas inventer de routes ou de ponts aux frontières. Les bords doivent être raccordés à partir des données réelles.
5. Les assets communs (joueur, véhicules, PNJ, météo, textures et modèles réutilisables) restent dans leurs dossiers actuels.

Formats acceptés à définir à la réception de chaque carte : GeoPackage/GeoJSON pour les vecteurs, GeoTIFF/DEM pour le relief, et GLB/glTF pour les modèles 3D. Ne pas convertir ni supprimer les fichiers sources avant validation.

## État actuel

Aucune nouvelle zone cartographique n'est encore installée. La scène principale conserve un petit sol provisoire de 600 m × 600 m autour du point de départ afin que le joueur et le véhicule ne tombent pas dans le vide pendant la préparation des premières cartes.
