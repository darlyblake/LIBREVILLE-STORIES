# Acquisition et contrôle des données topographiques — Libreville Stories

Date : 1er décembre 2026  
Branche cible : `main`  
Statut : plan de collecte et de validation ; aucun jeu de données externe n'est déclaré intégré tant que son fichier, ses métadonnées et sa licence ne sont pas contrôlés.

## 1. Objectif

Établir une base topographique fiable de la **commune administrative de Libreville**, sans étendre automatiquement le monde à Akanda ou Owendo. La base doit permettre de distinguer :
- plaine littorale ;
- bas-fonds et zones hydromorphes ;
- vallées et talwegs ;
- versants ;
- collines ;
- crêtes et points hauts ;
- terrains artificialisés, remblais et plateformes ;
- chaussées, rampes et tabliers d'ouvrages.

Le relief naturel et les ouvrages routiers doivent rester deux couches distinctes.

## 2. Données globales à comparer

| Source | Type réel | Résolution | Atout | Limite pour notre usage |
|---|---|---:|---|---|
| SRTM1 déjà dans le dépôt | Modèle d'élévation radar, environ 1 seconde d'arc | ~30 m | Déjà disponible et intégré au monde | Résolution trop grossière pour rues, petits talus et ouvrages |
| Copernicus DEM GLO-30 | MNS/DSM mondial | ~30 m | Référence mondiale documentée ; précision verticale absolue annoncée < 4 m à 90 % | Inclut potentiellement bâtiments/végétation ; ce n'est pas un MNT urbain nu |
| ALOS AW3D30 v4.1 | MNS/DSM mondial dérivé d'images stéréoscopiques PRISM | ~30 m | Produit indépendant utile pour comparer les formes et anomalies | Inclut la surface observée ; couverture temporelle ancienne et détails urbains limités |
| INC BD TOPO / MNT / orthophoto | Données nationales/institutionnelles à demander | À confirmer par produit | Potentiellement le meilleur référentiel local, avec orographie, objets 3D, routes et hydrographie | Disponibilité, date, précision verticale, licence et prix non confirmés |

Sources officielles :
- Copernicus DEM : https://dataspace.copernicus.eu/explore-data/data-collections/copernicus-contributing-missions/collections-description/COP-DEM
- Documentation Copernicus : https://documentation.dataspace.copernicus.eu/Data/Others/CCM.html
- JAXA AW3D30 : https://eolp.jaxa.jp/research/ALOS_Global_DSM_dataset.html
- Catalogue Earth Engine AW3D30 v4.1 : https://developers.google.com/earth-engine/datasets/catalog/JAXA_ALOS_AW3D30_V4_1
- INC BD TOPO : https://incgabon.ga/108-expertises/241-nos-prestations/246-base-de-donnees-topographique/
- INC produits : https://incgabon.ga/nos-produits

### Attention à la terminologie
Copernicus GLO-30 et ALOS AW3D30 sont des **modèles numériques de surface (MNS/DSM)**, pas nécessairement des modèles de terrain nu. Ils peuvent contenir des effets de végétation et de constructions. Ne pas les fusionner naïvement avec SRTM en une seule altitude moyenne. Les comparer d'abord comme surfaces indépendantes, documenter les écarts et contrôler les zones suspectes avec orthophotos et données locales.

Copernicus annonce une précision verticale absolue inférieure à 4 m (erreur linéaire à 90 %) et une résolution d'environ 1 seconde d'arc. Ces chiffres sont des spécifications générales du produit, pas une garantie de précision pour chaque point de Libreville.

AW3D30 v4.1 est un MNS mondial d'environ 30 m. Son millésime source doit être considéré lors de la comparaison : une différence avec SRTM peut provenir du capteur, de la végétation, de bâtiments, d'un remplissage de lacune ou de changements du territoire.

## 3. Périmètre administratif : condition préalable

Les limites `data/osm/arrondissements.geojson` du dépôt sont des cellules d'approximation de gameplay, pas une limite administrative officielle. Le rectangle du DEM étendu couvre une zone plus vaste que la commune.

Avant toute découpe définitive :
1. obtenir auprès de l'INC ou de l'administration la limite officielle géoréférencée de la commune ;
2. demander les limites officielles des arrondissements si elles sont disponibles ;
3. obtenir le système de coordonnées (CRS), la date et l'acte administratif de référence ;
4. comparer avec les limites utilisées dans les documents d'urbanisme ;
5. conserver les zones périphériques uniquement si elles appartiennent au périmètre de jeu validé.

Ne pas considérer un point de toponyme, un décret de délimitation partiel ou un polygone OSM comme preuve suffisante de toute la limite communale.

## 4. Demande de données à l'INC

### Produits à demander
1. Limite officielle de la commune de Libreville et limites d'arrondissements, formats SHP, GeoPackage ou GeoJSON.
2. BD TOPO 3D de Libreville : bâtiments, routes, hydrographie, végétation, orographie, ouvrages d'art, points cotés et toponymes.
3. MNT de terrain nu et MNS, si les deux existent, avec leurs métadonnées.
4. Courbes de niveau, points cotés, lignes de crête et talwegs.
5. Orthophotoplan le plus récent couvrant la commune.
6. Profils en long et en travers, plans topographiques et plans d'exécution des principaux axes, carrefours, ponts et échangeurs, selon disponibilité.
7. Données d'hydrologie urbaine : cours d'eau, bassins versants, zones humides, zones inondables, drainage et ouvrages d'assainissement, selon disponibilité.

### Métadonnées et droits à exiger
Pour chaque produit : année de production et de mise à jour, résolution ou échelle, précision planimétrique, précision altimétrique, méthode de levé, système de coordonnées horizontal, datum vertical, unités, format, couverture exacte, attributs disponibles, conditions d'accès, prix, licence et autorisation écrite de réutilisation dans un jeu vidéo distribué publiquement (commercial ou non commercial).

Ne pas assimiler une précision annoncée pour une carte urbaine à une précision verticale uniforme de tous les objets BD TOPO.

### Coordonnées de contact publiées
- Courriel : infos@incgabon.gouv.ga
- Téléphones : +241 61 00 39 04 ; +241 11 73 19 30 ; +241 61 00 39 07
- Adresse publiée : 375, rue Michel Bigoundou, Akémindjogoni (Camp de police), Libreville ; autre adresse indiquée : 650, rue Kringer, Batterie IV.

Page de contact : https://www.incgabon.ga/contacts

## 5. Courriel de demande — brouillon à envoyer

**Objet : Demande d'informations et d'accès aux données topographiques 3D de la commune de Libreville — projet de simulation urbaine**

Madame, Monsieur,

Je développe un projet de jeu vidéo et de simulation urbaine intitulé « Libreville Stories », dont l'objectif est de représenter Libreville de manière géographiquement fidèle, en particulier son relief, son réseau routier, ses bâtiments, son hydrographie et ses ouvrages d'art.

Après consultation des informations publiées par l'Institut National de Cartographie concernant la Base de Données Topographique (BD TOPO), les orthophotoplans et les plans urbains, je souhaiterais savoir quelles données couvrant la commune administrative de Libreville sont actuellement disponibles.

Je souhaiterais notamment obtenir des informations sur :
- la limite administrative officielle de la commune et les limites des arrondissements ;
- la BD TOPO 3D et ses couches relatives aux bâtiments, routes, ouvrages, hydrographie, végétation et orographie ;
- les modèles numériques de terrain (MNT), modèles numériques de surface (MNS), courbes de niveau et points cotés ;
- les orthophotoplans les plus récents ;
- les plans topographiques et profils en long/en travers des principaux axes, carrefours, ponts et échangeurs, lorsqu'ils sont communicables.

Pour chaque jeu de données, pourriez-vous préciser son millésime, sa couverture, son échelle ou sa résolution, sa précision planimétrique et altimétrique, son système de coordonnées, son datum vertical, son format de livraison, ainsi que les conditions financières et juridiques d'accès ?

Je souhaiterais également savoir si une licence ou une autorisation permettrait d'intégrer et d'adapter ces données dans un jeu vidéo diffusé au public, y compris dans une éventuelle version commerciale, avec mention de la source selon vos exigences.

Je peux fournir une carte de l'emprise géographique souhaitée afin de faciliter l'identification des données correspondant strictement à la commune de Libreville, sans confusion avec l'ensemble du Grand Libreville.

Je vous remercie pour votre attention et reste disponible pour toute information complémentaire.

Cordialement,

Darly Freid MOUEMBANZA LOUNDOU  
Développeur — projet Libreville Stories

**Note :** ce courriel est un brouillon enregistré dans le dépôt ; il n'a pas été envoyé.

## 6. Protocole de comparaison des MNS/MNT

### Préparation
- récupérer les tuiles qui couvrent l'emprise officielle de la commune et une petite marge technique ;
- conserver les fichiers originaux, métadonnées et licences ;
- reprojeter les copies de travail dans un CRS métrique adapté à Libreville, en conservant les originaux ;
- harmoniser les unités verticales et vérifier les datums avant comparaison ;
- masquer la mer et les valeurs NoData sans les remplacer par zéro ;
- découper seulement après validation de la limite administrative.

### Mesures à produire
Pour chaque raster et pour les points de contrôle :
- minimum, maximum, médiane, moyenne et percentiles d'altitude ;
- différence raster par raster (SRTM–Copernicus, SRTM–ALOS, Copernicus–ALOS) ;
- profils sur les mêmes lignes topographiques ;
- pentes, orientations, courbure et ombrage ;
- points hauts, points bas, crêtes et talwegs ;
- cartes des écarts et des zones à faible confiance.

Ne pas interpréter chaque différence comme une erreur : les produits n'ont pas la même date, le même capteur ni le même type de surface. Les écarts importants doivent être signalés et contrôlés, pas corrigés automatiquement.

### Profils prioritaires
- un profil ouest-est traversant la zone littorale et les hauteurs de l'est ;
- des profils passant par Mont-Bouët et Nkol-Ogoum ;
- des profils autour de Bisségué, après validation de sa position dans la commune ;
- des profils dans les bassins d'Avéa/Nzeng-Ayong et les secteurs humides ;
- des profils le long des corridors routiers PK0, PK5, Awendjé, IAI, Lalala et Pont Nomba, après vérification de chaque point dans le périmètre.

### Mesure de pente
Pour deux points distants horizontalement de (d) mètres, avec une différence d'altitude (Delta h) :
`pente_percent = 100 * delta_h / d`

Calculer les pentes sur des profils suffisamment longs et documenter la distance ; ne pas calculer une pente routière à partir de deux pixels isolés de 30 m.

## 7. Test TerraPrinter : ce qui est vérifié et ce qui ne l'est pas

Page du modèle : https://terraprinter.com/fr/maps/libreville/

La page annonce :
- une maquette imprimable de Libreville ;
- bâtiments, rues et eau depuis OpenStreetMap ;
- hauteurs réelles de bâtiments lorsqu'elles sont renseignées ;
- relief depuis Copernicus GLO-30, avec Mapzen Terrain Tiles comme solution de repli ;
- exports GLB, OBJ, STL et 3MF ;
- une zone de modèle annoncée comme environ 3 km de large, centrée vers 0,3924° N et 9,4536° E.

La FAQ indique que GLB est destiné à la visualisation 3D/AR et OBJ à l'utilisation dans d'autres logiciels 3D : https://www.terraprinter.com/fr/faq/

**Vérification non effectuée :** aucun fichier GLB/OBJ n'a encore été téléchargé, ouvert dans Blender, inspecté, géoréférencé ou testé dans Godot. Il ne faut donc pas dire que l'export a été validé. La zone annoncée doit être comparée au périmètre de jeu avant même de tenter une intégration.

### Fiche de contrôle du futur export
- emprise réelle et coordonnées des quatre coins ;
- unité, orientation, origine et échelle ;
- altitude minimale/maximale et facteur d'exagération verticale ;
- séparation des objets terrain/eau/routes/bâtiments ;
- qualité et densité du maillage ;
- matériaux et textures ;
- bâtiments manquants ou hauteurs inventées/génériques ;
- géoréférencement par rapport aux données du projet ;
- licence et droits de réutilisation ;
- performances Blender/Godot et taille mémoire.

## 8. Règles de décision pour l'intégration dans Godot

- Garder SRTM actuel comme référence provisoire tant qu'une comparaison reproductible n'a pas démontré qu'une autre source est meilleure.
- Ne pas remplacer le relief par une moyenne de trois rasters.
- Ne pas exagérer verticalement les collines pour masquer une résolution insuffisante.
- Ne pas générer les altitudes des routes à partir du seul DEM 30 m.
- Les ponts et échangeurs doivent posséder leur propre géométrie de chaussée, leurs rampes, leur tablier et leurs collisions.
- Les zones humides doivent être définies par hydrographie, imagerie et terrain, pas par une simple altitude basse.
- Chaque donnée intégrée doit conserver source, millésime, licence, CRS, datum vertical et confiance.
- Aucun élément hors du périmètre officiel validé ne doit être ajouté au monde jouable.

## 9. État des travaux

| Élément | État |
|---|---|
| SRTM existant dans le dépôt | Disponible, provisoire |
| Inventaire TerraPrinter | Page et caractéristiques annoncées vérifiées |
| Export TerraPrinter GLB/OBJ | À télécharger et inspecter |
| Copernicus GLO-30 | Source et spécifications vérifiées ; tuile Libreville non encore téléchargée |
| ALOS AW3D30 v4.1 | Source et spécifications vérifiées ; tuile Libreville non encore téléchargée |
| Limite officielle de la commune | À obtenir |
| Données INC | Demande à envoyer ; disponibilité et licence non confirmées |
| Comparaison numérique des rasters | À effectuer après acquisition |
| Intégration dans Godot | Aucune nouvelle donnée externe intégrée à ce stade |


## 10. Complément de vérification — limites légales et accès aux MNS (1er décembre 2026)

### Texte administratif retrouvé

Le Journal officiel gabonais n°183 du 24 novembre 2013 publie le décret n°0864/PR/MISPID du 28 octobre 2013, qui modifie les périmètres des 1er, 5e et 6e arrondissements de la commune de Libreville. Le décret renvoie également aux textes de 1974 fixant les limites des cinq arrondissements et du périmètre urbain de Libreville.

Source officielle : https://journal-officiel.ga/2218-0864-pr-mispid/

Le décret donne des descriptions de limites et des coordonnées WGS84 pour des points de délimitation. C'est une source juridique précieuse pour reconstruire/contrôler certaines limites, mais elle ne remplace pas encore un polygone SIG officiel complet : les limites des autres arrondissements, les tronçons décrits par cours d'eau, routes ou mangroves et les éventuelles modifications ultérieures doivent être vérifiés. Demander à l'INC le contour vectoriel consolidé en vigueur.

### Diagnostic urbain de la BAD

Le rapport « Études de diagnostic urbain de Libreville, Gabon » (BAD / UMDF, août 2021) contient une carte distinguant explicitement la commune de Libreville, les limites d'arrondissement et les communes voisines, ainsi qu'une cartographie des bas-fonds et espaces humides. Il constitue une référence de contrôle visuel et d'orientation, mais le rapport précise que ses conclusions et données ne sont pas garanties comme exactes ou complètes ; il ne remplace pas une limite administrative officielle vectorielle.

Source : https://www.afdb.org/sites/default/files/2022/05/13/libreville_city_diagnostic_action_plan_-_umdf_-_2021.pdf

### Accès Copernicus GLO-30 — mise à jour importante

La page officielle Copernicus confirme que GLO-30 est un **MNS/DSM** (surface incluant bâtiments, infrastructures et végétation), et non un MNT de terrain nu. Elle indique que les utilisateurs enregistrés du grand public peuvent télécharger GLO-30 et GLO-90. Depuis la mise à jour d'accès du 25 août 2026, l'accès au service de visualisation GLO-30 nécessite aussi que le profil utilisateur soit enregistré comme utilisateur des données Copernicus Contributing Missions (CCM).

Procédure pratique : créer/ouvrir un compte Copernicus Data Space Ecosystem, puis dans le profil activer l'intérêt pour l'accès aux données CCM et sélectionner la catégorie « Public » si elle est proposée. Attendre la confirmation d'accès avant de conclure que la donnée est indisponible.

Sources :
- https://dataspace.copernicus.eu/explore-data/data-collections/copernicus-contributing-missions/collections-description/COP-DEM
- https://dataspace.copernicus.eu/news/2026-8-25-copernicus-dem-30m-view-service-update
- https://documentation.dataspace.copernicus.eu/Data/Others/CCM.html

### Accès ALOS AW3D30

La page officielle JAXA confirme une résolution d'environ 1 seconde d'arc (~30 m), un format GeoTIFF, la gratuité et l'accès après inscription au programme ALOS Research and Application Project. La version 4.1 est annoncée comme disponible depuis avril 2024.

Source : https://eolp.jaxa.jp/research/ALOS_Global_DSM_dataset.html

### TerraPrinter — clarification de la couverture

La page actuelle confirme que la maquette par défaut est une zone d'environ 3 km de large, centrée à 0,3924° N, 9,4536° E. Elle annonce des exportations GLB et OBJ, mais le modèle par défaut est une maquette imprimable construite à partir d'OSM et d'un MNS de 30 m, sur un socle. Cette position centrale ne garantit pas que la zone recouvre nos carrefours prioritaires ou l'intégralité du périmètre du jeu.

La page d'accueil indique que le service permet de générer des modèles de terrain et de ville, mais les droits spécifiques de réutilisation des données sources OSM/Copernicus et du fichier généré doivent être vérifiés avant distribution. Ne pas confondre « outil gratuit » avec absence de conditions de licence des sources.

Sources :
- https://terraprinter.com/fr/maps/libreville/
- https://terraprinter.com/fr/faq/
- https://terraprinter.com/fr/landing/

**État mis à jour au 1er décembre 2026 :** aucun GLB TerraPrinter ni GeoTIFF ALOS n'a été téléchargé. La tuile Copernicus GLO-30 a depuis été téléchargée automatiquement par GitHub Actions et comparée à la grille SRTM du dépôt ; elle n'a pas été fusionnée au relief du jeu.


## 11. Tuile Copernicus GLO-30 identifiée pour Libreville (1er décembre 2026)

La recherche du catalogue de tuiles a permis d'identifier explicitement la tuile qui couvre Libreville :

- Identifiant : `Copernicus_DSM_COG_10_N00_00_E009_00_DEM`
- Résolution nominale : 1 seconde d'arc (environ 30 m à l'équateur ; le `10` du nom correspond à 10 secondes d'arc selon la convention du produit ? **Non** : le catalogue Copernicus utilise `10` pour le produit GLO-30, et non pour 10 secondes d'arc.)
- Bucket public : `copernicus-dem-30m`
- Région AWS : `eu-central-1`
- Fichier COG :
  https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N00_00_E009_00_DEM/Copernicus_DSM_COG_10_N00_00_E009_00_DEM.tif
- Répertoire de tuile :
  https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N00_00_E009_00_DEM/

Le catalogue CEOS/VITO répertorie explicitement les tuiles N00_00_E006_00, N00_00_E009_00 et N00_00_E010_00, ce qui confirme le nom de la tuile couvrant la longitude de Libreville. Le registre AWS précise que le bucket est accessible sans compte AWS avec une requête anonyme.

Sources :
- Catalogue de tuiles Copernicus sur AWS : https://copernicus-dem-30m.s3.amazonaws.com/readme.html
- Registre Open Data AWS : https://registry.opendata.aws/copernicus-dem/
- Catalogue CEOS/VITO : https://fedeo.ceos.org/series/eo%3AorganisationName/VITO/urn%3Aeop%3AVITO%3ACOP_DEM_GLO_30M_COG?httpAccept=text%2Fhtml

### Téléchargement depuis un ordinateur avec AWS CLI

Après installation de l'AWS CLI, la commande de téléchargement ciblée est :

```powershell
aws s3 cp s3://copernicus-dem-30m/Copernicus_DSM_COG_10_N00_00_E009_00_DEM/Copernicus_DSM_COG_10_N00_00_E009_00_DEM.tif .\Copernicus_Libreville_GLO30.tif --no-sign-request --region eu-central-1
```

Alternative : ouvrir le GeoTIFF distant dans QGIS/GDAL via son URL HTTPS, si la version de GDAL prend en charge les COG et les requêtes HTTP Range. Il est préférable de télécharger le fichier une fois, puis de travailler sur une copie locale pour conserver une entrée reproductible.

### Découpe de travail provisoire

Notre raster SRTM étendu couvre actuellement environ 9,37–9,55° E et 0,30–0,50° N. Cette emprise est une **zone régionale de travail**, pas la limite administrative validée de Libreville. Pour une première comparaison technique uniquement, on peut découper la tuile Copernicus sur cette même emprise, puis appliquer le masque de la commune uniquement après obtention du polygone officiel.

### Précautions d'interprétation

- Copernicus GLO-30 est un MNS/DSM : bâtiments et végétation peuvent élever localement la surface par rapport au SRTM ou à un MNT nu.
- Ne pas fusionner les deux rasters par moyenne avant d'avoir comparé leurs dates, leurs valeurs NoData, leur datum vertical et leurs différences spatiales.
- Le nom de tuile, le téléchargement du GeoTIFF et son ouverture par Rasterio dans le workflow automatisé sont confirmés ; aucune inspection visuelle QGIS n'a encore été faite.
- Cette tuile ne donne pas une altitude de chaussée précise. Les profils routiers, ponts, rampes, trottoirs et ouvrages doivent rester des données distinctes.



## 12. Résultat réel de la comparaison Copernicus–SRTM (1er décembre 2026)

Le workflow GitHub Actions `Compare Copernicus and SRTM terrain` a terminé avec succès (run [46687897412](https://github.com/darlyblake/LIBREVILLE-STORIES/actions/runs/46687897412)). Il a téléchargé le GeoTIFF public Copernicus, l'a reprojeté sur la grille du DEM SRTM étendu du dépôt et a validé le rapport.

- Grille de comparaison : 668 colonnes × 743 lignes, EPSG:4326.
- Cellules valides communes : 496 324.
- Différence calculée : Copernicus GLO-30 moins SRTM.
- Médiane : -1,16 m.
- Moyenne : -1,45 m.
- Écart absolu moyen : 3,06 m.
- 5e percentile : -7,97 m ; 95e percentile : +3,62 m.
- Minimum observé : -39,37 m ; maximum : +19,05 m.

Le rapport reproductible est versionné dans `data/terrain/copernicus_srtm_comparison.json`. Les deux surfaces alignées et le raster de différence, ainsi que le GeoTIFF Copernicus source, sont conservés dans l'artefact Actions `libreville-copernicus-srtm-comparison` (30 jours) : [ouvrir l'exécution et récupérer l'artefact](https://github.com/darlyblake/LIBREVILLE-STORIES/actions/runs/46687897412).

### Interprétation et décision

Les valeurs centrales montrent un écart de quelques mètres, mais les extrêmes restent importants. Cela ne prouve pas que l'un des deux modèles est « faux » : GLO-30 est un MNS influencé par les bâtiments et la végétation, et les différences peuvent aussi venir des dates d'acquisition, du remplissage des vides, du datum vertical ou des capteurs.

**Décision pour le jeu :** conserver le SRTM étendu actuellement utilisé par `world_map.gd`. Ne pas moyenner les deux modèles et ne pas remplacer automatiquement le sol. Les altitudes de chaussées, pentes de carrefours, tabliers de ponts, rampes, trottoirs et niveaux d'eau nécessitent des données et contrôles spécifiques.
