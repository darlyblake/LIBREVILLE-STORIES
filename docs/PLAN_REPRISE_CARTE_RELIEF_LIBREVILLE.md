# Plan de reprise de la carte et du relief — Libreville Stories

Date de l'audit : 1er décembre 2026

## Objectif

Stabiliser une carte de référence qui couvre toute la commune administrative de Libreville, avant de détailler les carrefours, échangeurs et routes. Il s'agit d'étendre et corriger l'existant, pas de jeter le monde déjà construit.

## État constaté dans le dépôt

- L'extraction OSM de gameplay est plus petite que l'emprise nécessaire pour la partie nord.
- L'extraction OSM étendue couvre une emprise régionale plus large, mais ne constitue pas une limite administrative.
- Un DEM SRTM1 étendu est déjà présent et prioritaire dans `game/scripts/world_map.gd`.
- Les anciennes cellules de quartiers et les regroupements d'arrondissements restent des limites de gameplay approximatives, non des limites officielles.
- Le DEM étendu est une grille d'environ 30 m : adapté au relief général, insuffisant pour les pentes de chaussée et les tabliers d'échangeurs.

## Modèle de relief déjà disponible

| Modèle | Dimensions | Emprise | Valeurs déclarées |
|---|---:|---|---|
| Ancien SRTM1 | 357 × 338 | 0.354461–0.445539 N ; 9.399461–9.495539 E | -9.28 à 122.49 m |
| SRTM1 étendu | 668 × 743 | 0.299766–0.500000 N ; 9.370000–9.550026 E | -10.45 à 120.28 m |

Source du DEM étendu : NASA/NGA SRTM1, tuile N00E009, miroir AWS elevation-tiles-prod. Pas de grille annoncé : 30 m. Le fichier `world_map.gd` charge déjà ce DEM étendu en priorité et crée les chunks de terrain à la demande.

## Sources à privilégier

1. **INC Gabon** : BD TOPO 3D, MNT/MDT, courbes de niveau, points cotés, orthophotoplan, limites administratives. L'INC annonce des données topographiques structurées en 3D, ainsi qu'une précision cartographique de l'ordre de 0,5 m pour certains travaux urbains. Il faut obtenir le millésime, la précision verticale, le système de référence et la licence avant intégration.
2. **NASA/NGA SRTM1** : modèle de base déjà présent, résolution environ 30 m.
3. **Copernicus DEM GLO-30** : deuxième modèle indépendant à comparer, résolution environ 30 m.
4. **JAXA AW3D30 v4.1** : troisième modèle indépendant, résolution environ 30 m.
5. **Études universitaires** : profils et bassins versants publiés sur Libreville, utiles pour contrôler les tendances, pas pour inventer des altitudes de carrefours.

## Synthèse du relief par secteur

| Secteur | Connaissance disponible | Travail restant |
|---|---|---|
| Aéroport et littoral Hassan II / Bantu / Léon-Mba | Plaines littorales basses ; une étude situe la majorité des altitudes côtières sous 10 m. L'altitude de 9 m ASECNA concerne l'aire de trafic, pas les ronds-points. | Altitudes de chaque nœud et profils des accès à extraire du DEM puis contrôler avec INC.
| Gigi / Cité des Ailes / Lycée d'État | L'emprise du DEM étendu couvre la zone géographique. L'appartenance communale de certains points nord doit être vérifiée. | Limite administrative, coordonnées OSM précises, altitudes de chaque branche.
| Charbonnages / Démocratie / Nzeng-Ayong | Libreville-Est présente des collines et vallées ; Mont-Bouët et Nkol-Ogoum sont donnés à environ 126 m. Les secteurs de la rivière Avéa et des bas-fonds de Nzeng-Ayong demandent une attention particulière. | Séparer les nœuds exacts des quartiers voisins ; calculer pentes, talwegs et profils.
| PK5 / Awendjé / IAI / Lalala / Pont Nomba | Le réseau OSM documente plusieurs ouvrages mais ne renseigne pas leur hauteur. | Mesurer sol, chaussée, tablier, rampes et drainage séparément.
| RN / PK0 / STFO / PK8 / Hôpital Militaire / PK12 | Morphologie urbaine alternant collines, vallées et bas-fonds. | Échantillons altimétriques et profils propres à chaque carrefour.

Aucune altitude ponctuelle n'est attribuée dans ce document sans extraction géographique contrôlée.

## Fiche altimétrique obligatoire par carrefour

- coordonnées et identifiant OSM ;
- altitude terrain issue du DEM, résolution, source et date ;
- altitude chaussée uniquement si donnée fiable ;
- profil longitudinal par branche ;
- pente longitudinale et dévers si mesurés ;
- point bas, écoulement, cours d'eau et zone humide proche ;
- altitude du tablier et hauteur libre si échangeur ;
- système horizontal, datum vertical et niveau de confiance.

Le DEM 30 m ne sert pas à construire les rampes ou tabliers d'échangeurs. Il sert à comprendre le terrain général et à repérer les secteurs qui nécessitent un levé plus précis.

## Ordre d'exécution

1. Obtenir une limite officielle ou une géométrie administrative fiable de la commune.
2. Vérifier l'emprise actuelle de l'OSM étendu et du DEM contre cette limite.
3. Comparer SRTM, Copernicus et ALOS.
4. Solliciter l'INC pour les données métriques et les courbes de niveau.
5. Produire les profils des grands axes.
6. Compléter les fiches carrefour/échangeur avec les coordonnées et altitudes sourcées.
7. Corriger la maquette dans QGIS puis valider dans Godot, en conservant l'ancien état pour comparaison.

## Contacts et références

- INC : infos@incgabon.gouv.ga ; +241 61 00 39 04 ; +241 11 73 19 30.
- INC BD TOPO : https://incgabon.ga/108-expertises/241-nos-prestations/246-base-de-donnees-topographique/.
- INC précision et cartes urbaines : https://www.incgabon.ga/pourquoi-nous-choisir.
- INC produits numériques : https://incgabon.ga/nos-produits.
- NASA SRTM Quick Guide : https://www.earthdata.nasa.gov/s3fs-public/2025-05/SRTM_Quick_Guide.pdf.
- Copernicus GLO-30 : https://catalog.data.gov/dataset/copernicus-glo-30-digital-elevation-model.
- JAXA AW3D30 v4.1 : https://developers.google.com/earth-engine/datasets/catalog/JAXA_ALOS_AW3D30_V4_1.
- Backita Moussounda et al. (2024), DOI 10.4236/gep.2024.128013 : https://www.scirp.org/journal/paperinformation?paperid=135631.
- Étude des bassins versants Ogombié et Indongui : https://cahiers-nantais.fr/index.php?id=1166&lang=fr.

## Limites et statut

Ce plan est un audit documentaire. La donnée INC n'a pas encore été obtenue ; les comparaisons raster SRTM/Copernicus/ALOS et les altitudes ponctuelles de carrefours restent à faire. Aucune validation visuelle dans QGIS ou Godot n'est revendiquée ici.

## Mise à jour du rendu du relief dans Godot — 1er décembre 2026

Le script `game/scripts/world_map.gd` charge déjà le DEM SRTM1 étendu et construit le terrain en chunks autour du joueur. Une amélioration vient d'être intégrée sur `main` :

- coloration par bandes d'altitude pour différencier les secteurs littoraux bas, les plaines humides, les collines et les hauteurs intérieures ;
- ombrage topographique calculé à partir des différences d'altitude entre cellules voisines du DEM ;
- aucune exagération verticale : les hauteurs du SRTM ne sont pas artificiellement multipliées ;
- la géométrie et les collisions continuent d'utiliser le même relief interpolé, sans ajouter de collines fictives.

Cette amélioration rend les versants plus lisibles, mais elle ne remplace pas une comparaison de MNT. La grille SRTM reste à environ 30 m : elle décrit le relief général, pas les détails de talus, de chaussées ou de tabliers. Le résultat doit encore être contrôlé visuellement dans Godot et comparé à Copernicus GLO-30 et ALOS AW3D30.

### Zones de relief à traiter comme des secteurs distincts

- **Bord de mer / Aéroport / Hassan II** : plaine littorale basse ; conserver des transitions progressives entre plage, remblais, routes et zones urbanisées. Ne pas étendre l'altitude de l'aérodrome à tous les carrefours voisins.
- **Centre / Batterie IV / Gros Bouquet / Bas de Gué-Gué** : ne pas supposer une altitude uniforme parce que ces secteurs sont proches du littoral ; contrôler les descentes et les ruptures de pente rue par rue.
- **Charbonnages / Mont-Bouët / Nkol-Ogoum** : secteur intérieur à relief marqué ; les publications citent des points hauts proches de 126 m, valeur à comparer aux autres MNT car le SRTM local plafonne autour de 120 m.
- **Nzeng-Ayong / Avéa / vallées et bas-fonds** : traiter les talwegs, zones hydromorphes et écoulements comme des éléments structurants ; ne pas remblayer visuellement les vallées pour uniformiser la ville.
- **PK5 / Awendjé / IAI / Lalala / Pont Nomba** : distinguer le terrain naturel, les remblais routiers, les chaussées au sol et les tabliers des ouvrages. Le DEM 30 m ne donne pas la hauteur des ponts.

### Contrôle avant de figer une zone

1. Afficher le MNT avec ombrage et courbes de niveau dans QGIS.
2. Comparer SRTM, Copernicus et ALOS sur les mêmes coordonnées et le même système vertical, en notant les écarts.
3. Contrôler les crêtes, cols, fonds de vallées, zones marécageuses et ruptures de pente avec orthophoto et sources locales.
4. Extraire les profils longitudinaux des grands axes, puis les profils de chaque branche de carrefour.
5. Ne créer les talus, murs de soutènement, remblais et rampes d'échangeur qu'après cette vérification.
6. Faire un passage en jeu à pied et en véhicule pour repérer les pentes visuellement trop faibles, les ruptures brutales et les collisions incohérentes.

**État :** ombrage topographique intégré au code ; contrôle visuel Godot, comparaison multi-MNT et relevés altimétriques précis encore à réaliser.
