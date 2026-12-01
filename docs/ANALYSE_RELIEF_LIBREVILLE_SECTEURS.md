# Analyse topographique de Libreville — secteurs de relief

**Statut :** synthèse documentaire de travail, à confronter aux rasters et aux limites administratives officielles avant intégration définitive dans le jeu.  
**Périmètre :** commune de Libreville uniquement. Le Grand Libreville (Libreville, Akanda, Owendo et autres secteurs périphériques) ne doit pas être confondu avec la commune.

## 1. Conclusion géomorphologique

Libreville n'est pas une plaine uniforme et ne doit pas être modélisée comme une surface plate. La ville est installée sur une ancienne pénéplaine littorale disséquée par l'érosion et les petits bassins versants. Le paysage alterne :
- une plaine côtière basse, localement très humide ;
- des vallées et bas-fonds marécageux ;
- des collines peu élevées mais parfois à versants raides ;
- des crêtes et interfluves qui séparent les bassins versants ;
- quelques points hauts bien identifiés à l'est et au nord-est.

Les publications décrivent généralement des pentes de l'ordre de 2 à 10 % à l'échelle des bassins versants. Cela ne signifie pas que chaque rue possède cette pente : les valeurs doivent être mesurées localement.

## 2. Reliefs hauts et collines identifiés

| Secteur / relief | Indication documentaire | Interprétation pour le jeu | Confiance |
|---|---|---|---|
| Mont-Bouët | Point haut cité autour de 126 m dans plusieurs études | Colline/point haut réel, à représenter avec ses pentes et ses raccordements aux vallons voisins ; ne pas transformer tout le quartier en montagne | Élevée pour l'existence du relief ; moyenne pour l'altitude exacte |
| Nkol-Ogoum / Nkolngoum | Point haut cité autour de 126 m ; profil publié depuis le secteur de Sibang vers la côte avec sommet proche de 119 m sur le profil | Crête/colline majeure ; conserver une montée puis une descente progressive, avec les vallées adjacentes | Élevée pour le relief ; moyenne pour l'altitude exacte |
| Bisségué | Point haut cité autour de 104 m | Colline secondaire ; vérifier sa position précise dans la limite communale avant de la placer | Moyenne |
| Montagnes | Les sources décrivent surtout des collines et des crêtes, pas une chaîne de hautes montagnes | Employer « collines », « points hauts », « crêtes » et « versants » dans les données du jeu ; éviter de qualifier Libreville de région montagneuse | Élevée |

## 3. Secteurs bas, vallées et zones humides

### Plaine littorale et façade ouest
- Les altitudes de la zone côtière sont généralement décrites comme inférieures à 10 m dans les études consultées.
- La côte, les estuaires, les mangroves et les terrains remblayés ne doivent pas être confondus avec le relief naturel.
- Les remblais, digues, quais, plateformes portuaires et chaussées peuvent être à une altitude différente du terrain naturel.
- Ne pas extrapoler l'altitude de l'aéroport ou d'un quai à tous les carrefours voisins.

### Bassins versants et vallées
- Les bassins versants urbains d'Ogombié et d'Indongui illustrent l'alternance entre collines basses et vallées marécageuses.
- Le bassin de Gué-Gué et les autres petits bassins côtiers doivent être traités comme des systèmes de drainage, pas comme de simples surfaces décoratives.
- Le secteur d'Avéa, près de Nzeng-Ayong, est signalé comme vulnérable aux inondations dans la littérature consultée.
- Les bas-fonds, marécages et cours d'eau doivent influencer la végétation, les sols, les fossés, les buses, les ponts et les zones de ralentissement de l'eau.

## 4. Lecture des grands secteurs du projet

Les descriptions ci-dessous sont des orientations de recherche, pas des attributions d'altitude à chaque carrefour. Chaque point doit être confirmé par extraction du DEM, profil longitudinal et contrôle cartographique.

| Secteur de travail | Forme à rechercher | Vérification nécessaire |
|---|---|---|
| Bord de mer / centre côtier | Plaine littorale, remblais, petits talus, zones estuariennes | Séparer sol naturel, remblais, quais et chaussées |
| Aéroport / Hassan II | Terrain bas à proximité du littoral, plateformes artificialisées | Ne pas utiliser l'altitude de l'aire de trafic comme altitude de toutes les routes |
| Boulevard Triomphal et abords | Alternance locale de faibles ondulations et de secteurs aménagés | Profils de chaque branche de carrefour et vérification des ouvrages |
| Mont-Bouët | Colline/point haut et versants | Extraire crêtes, lignes de pente et vallons ; vérifier le positionnement exact |
| Nkol-Ogoum / Sibang | Colline/crête et transition vers la plaine côtière | Reproduire le profil est-ouest publié et le comparer au DEM du projet |
| Charbonnages / Démocratie / Nzeng-Ayong | Relief ondulé de l'est, petits bassins et vallons | Ne pas attribuer automatiquement l'altitude maximale de la commune à tout ce corridor |
| Avéa / Nzeng-Ayong | Vallée, cours d'eau et bas-fonds inondables | Cartographier le lit, les berges, les zones humides et les points bas |
| PK5 / Awendjé / IAI / Lalala / Pont Nomba | Mélange possible de terrain naturel, remblais routiers, vallées et ouvrages | Vérifier chaque échangeur, pont et approche ; les tags OSM « bridge » ne donnent pas la hauteur du tablier |
| PK0 / STFO / PK8 / Hôpital Militaire / PK12 | Succession locale de replats, pentes et points bas à mesurer | Établir un profil continu de la route et des profils secondaires aux carrefours |

## 5. Données déjà présentes dans le dépôt

Les rasters SRTM1 existants sont des données de relief régional :
- `data/terrain/libreville_dem_f32.bin` et `libreville_dem.json` : emprise approximative 0.354461–0.445539°N et 9.399461–9.495539°E, grille 357 × 338, résolution nominale proche de 30 m.
- `data/terrain/libreville_dem_extended_f32.bin` et `libreville_dem_extended.json` : emprise approximative 0.299766–0.500000°N et 9.370000–9.550026°E, grille 668 × 743, résolution nominale proche de 30 m.

Le raster étendu couvre une zone plus vaste que la commune et ne constitue donc pas une limite administrative. Il faut découper les analyses de jeu avec la limite communale officielle dès qu'elle est obtenue.

### Limites importantes
- 30 m ne décrit pas précisément un trottoir, un caniveau, une chaussée, un petit talus ou une berge.
- Un MNT/DEM peut lisser les petits reliefs urbains ; un MNS peut inclure les toits et la végétation.
- Les ponts, remblais, trémies, murs de soutènement et échangeurs nécessitent des données spécifiques ou des relevés.
- L'altitude absolue doit être vérifiée avec le système de référence vertical et les métadonnées de chaque source.

## 6. Méthode obligatoire avant de fixer le relief d'un carrefour

Pour chaque carrefour et échangeur du périmètre :
1. Extraire au minimum cinq échantillons du DEM : centre et quatre approches.
2. Générer un profil longitudinal sur chaque branche principale.
3. Relever les points hauts, points bas, talwegs, crêtes et lignes de ruissellement proches.
4. Vérifier l'hydrographie, les zones humides et les éventuels ouvrages.
5. Distinguer terrain naturel, chaussée, remblai, tablier de pont et plateforme aménagée.
6. Enregistrer la source, la date, la résolution, le SCR, le datum vertical et le niveau de confiance.
7. Ne modifier la géométrie du terrain que si les données confirment le relief ; ne pas « fabriquer » des montagnes par exagération verticale.

Champs à conserver dans les données de référence :
- `ground_elevation_dem_m`
- `road_surface_elevation_m`
- `road_grade_percent`
- `crossfall_percent`
- `bridge_deck_elevation_m`
- `vertical_clearance_m`
- `low_point_elevation_m`
- `drainage_direction`
- `watercourse_or_floodplain`
- `source_name`, `source_date`, `resolution_m`, `crs`, `vertical_datum`, `confidence`

## 7. Sources documentaires

1. Backita Moussounda et al. (2024), *Rainfall Dynamics and Landslides in Urban Areas of Gabon: The Case of Libreville-Est*. DOI : 10.4236/gep.2024.128013.  
   https://www.scirp.org/journal/paperinformation?paperid=135631  
   L'étude décrit les collines de Mont-Bouët et Nkol-Ogoum, les basses altitudes côtières, les bassins versants et les risques liés aux vallées humides. Sa figure de profil est utile pour la transition Nkol-Ogoum–plaine côtière.

2. Menié Ovono & Pottier, *Le risque inondation dans les petits bassins-versants côtiers urbains de Libreville : exemple d'Ogombié et d'Indongui*.  
   https://cahiers-nantais.fr/index.php?id=1166&lang=fr  
   Décrit l'alternance collines basses / vallées marécageuses et les pentes des petits bassins côtiers.

3. Banque africaine de développement, programme eau et assainissement de Libreville.  
   https://www.afdb.org/fileadmin/uploads/afdb/Documents/Environmental-and-Social-Assessments/Gabon_-_Programme_de_de%CC%81veloppement_du_secteur_de_l%E2%80%99eau_et_de_l%E2%80%99assainissement_au_Gabon_%E2%80%93_Premier_sous_programme_inte%CC%80gre_pour_l%E2%80%99alimentation_en_eau_potable_et_l_assainissement_de_Libreville_-_volet_eau_potabl-FR.pdf  
   Mentionne Mont-Bouët (126 m), Nkol-Ogoum (126 m), Bisségué (104 m), les bassins versants et les zones hydromorphes.

4. Institut National de Cartographie du Gabon — Base de Données Topographique.  
   https://incgabon.ga/108-expertises/241-nos-prestations/246-base-de-donnees-topographique/  
   La BD TOPO est présentée comme une base vectorielle 3D structurée couvrant notamment routes, hydrographie, bâtiments, végétation, orographie et limites administratives. Disponibilité, millésime, précision verticale, licence et coût restent à demander à l'INC.

5. INC — produits numériques et plans urbains.  
   https://incgabon.ga/nos-produits  
   L'INC annonce des orthophotoplans, plans de villes à différentes échelles et spatiocartes de Libreville. Demander les emprises et millésimes exacts.

## 8. Prochaine étape de production

1. Obtenir la limite officielle de la commune et les limites d'arrondissements.
2. Comparer le SRTM1 actuel avec Copernicus GLO-30, ALOS AW3D30 et, si l'INC le permet, un MNT/levé plus fin.
3. Extraire les profils et les points hauts/bas uniquement à l'intérieur du périmètre validé.
4. Construire une carte de classes : plaine littorale, bas-fond humide, vallée, versant, colline, crête et point haut.
5. Ensuite seulement, ajuster le maillage du monde et les routes ; garder une séparation explicite entre terrain naturel et ouvrages routiers.

**Règle de production :** le jeu doit restituer une Libreville vallonnée et humide, sans inventer des montagnes, sans aplatir les collines et sans faire passer une maquette régionale ou un modèle imprimable pour une donnée topographique officielle.
