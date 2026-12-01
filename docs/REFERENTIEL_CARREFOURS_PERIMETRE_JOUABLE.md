# Référentiel des carrefours du périmètre jouable — LIBREVILLE STORIES

**Version :** 1.0 — contrôle de périmètre et cadrage relief, 1er décembre 2026  
**Dépôt :** `darlyblake/LIBREVILLE-STORIES`, branche `main`  
**Document de référence pour la suite :** chaque carrefour recevra un identifiant stable `LS-CF-XXX`. Les fiches serviront ensuite de base aux relevés, à la modélisation Blender et à l'intégration Godot.

> **Règle de périmètre :** seules les localisations dont le point de référence tombe dans l'union des 72 polygones de `data/osm/neighbourhoods.geojson` sont admissibles. Le rectangle d'extraction OSM n'est pas la limite de jeu. Un site situé juste à côté, même connu et visible depuis une route, est exclu si son point de référence est hors des polygones.

## 1. Vérification du périmètre réellement utilisé

Le fichier `data/osm/neighbourhoods.geojson` a été lu directement sur `main`. Il contient 72 polygones de secteurs jouables, chacun avec `game_zone=true`. L'union de leurs géométries a une enveloppe calculée de :

| Limite | Coordonnée |
|---|---:|
| Ouest | 9.4229029° E |
| Est | 9.4961116° E |
| Sud | 0.3569500° N |
| Nord | 0.4382212° N |

**Cette enveloppe n'est pas un polygone rectangulaire jouable.** Le test d'inclusion doit se faire dans les 72 géométries. Des zones d'eau, des vides et des espaces hors polygones peuvent se trouver dans l'enveloppe.

### Qualité connue des limites

Les métadonnées de `neighbourhoods.geojson` indiquent :
- 72 cellules générées à partir de 72 points de localité OSM ;
- partition de Voronoï en projection métrique, avec alignement de certaines frontières sur routes, cours d'eau et côte ;
- 187 frontières partagées analysées, 13 alignées sur des routes et 2 sur des éléments naturels ;
- `confidence=low`, `official_boundaries=false` ;
- `validation_status=geometry_checks_passed_visual_review_pending`.

Donc le périmètre est la **limite de gameplay actuellement définie par le dépôt**, mais sa validation visuelle QGIS/Godot reste nécessaire. Ce document ne le présente pas comme une limite administrative officielle.

Sources internes : `data/osm/neighbourhoods.geojson`, `data/osm/README_LIMITES_GAMEPLAY.md`, `data/osm/extended/extraction-report.json`.

## 2. Sites à exclure de la première phase

Ces sites étaient cités dans l'ancien atlas ou dans des sources de travaux, mais ne doivent pas être traités comme carrefours de la zone jouable actuelle :

| Site | Motif |
|---|---|
| Carrefour Gigi | Le repère de contrôle situé au nord de Charbonnages est au-delà de la limite nord des polygones ; à réexaminer uniquement si le périmètre évolue. |
| Échangeur de l'Aéroport | Le repère OSM est vers 0.4417° N, au nord de l'enveloppe actuelle (0.43822° N). |
| Rond-point PK12 | Très au sud de l'emprise actuelle (environ 0.3428° N dans les données du pont Nomba / corridor PK12) ; extension future seulement. |
| Pont Nomba | Les ways OSM sont vers 0.3428° N, sous la limite sud actuelle (0.35695° N). |
| Carrefour 9 Provinces / Abaga / Okala nord | Pas de géométrie de carrefour démontrée dans l'union actuelle des 72 cellules ; ne pas intégrer à cette phase. |

**Important :** ces sites ne sont pas supprimés de l'historique du projet. Ils sont simplement exclus de la liste de travail de la version actuelle.

## 3. Référentiel des carrefours admissibles

Les coordonnées ci-dessous sont des points de repérage, pas des points d'implantation d'assets. Les coordonnées qualifiées « approximatives » doivent être affinées avec la géométrie des routes et une photo aérienne. Les références OSM de ponts sont plus robustes pour localiser les ouvrages nommés.

| ID | Site / alias à conserver | Secteur de gameplay | Référence de localisation | Statut |
|---|---|---|---|---|
| LS-CF-001 | Affaires étrangères / Bord de mer | Vallée Sainte-Marie / front de mer | Point de contrôle approximatif dans la cellule Vallée Sainte-Marie ; centre exact à relever sur la route | Dans le périmètre, point précis à fixer |
| LS-CF-002 | Batterie IV / Batterie 4 | Montagne Sainte / secteur Batterie 4 | Cellule Montagne Sainte ; point exact à relever sur la jonction routière | Dans le périmètre, point précis à fixer |
| LS-CF-003 | Géant CK2 / PK 0 | Vallée Sainte-Marie | Carrefour routier du repère commercial, à géocoder précisément | Dans le périmètre, point précis à fixer |
| LS-CF-004 | CHU Mère-Enfant Jeanne Ebori / descente de Louis / boulevard de la Nation | Vallée Sainte-Marie | Intersection à proximité du CHU, point routier à préciser | Dans le périmètre, point précis à fixer |
| LS-CF-005 | STFO | Sorbonne / 3e arrondissement gameplay | Carrefour cité par L'Union ; centre à géocoder sur les routes OSM | Dans le périmètre, point précis à fixer |
| LS-CF-006 | Rio / feux de La Peyrie | Venez-Voir / RIO | Repère routier du Carrefour Rio ; géométrie exacte à extraire | Dans le périmètre, point précis à fixer |
| LS-CF-007 | ACAE | Cité Damas / 5e arrondissement gameplay | Carrefour ACAE ; point à confirmer sur les routes OSM | Dans le périmètre, point précis à fixer |
| LS-CF-008 | Échangeur des Charbonnages | Charbonnages | Centre des ways OSM 1443840889 et 1443840890 ; repère approx. 0.4365° N, 9.4409° E | OSM nommé, dans le périmètre |
| LS-CF-009 | Échangeur / carrefour Cité de la Démocratie | Sotega / Cité de la Démocratie | Repère d'étude : 0°25′33″ N, 9°27′24″ E (env. 0.42583, 9.45667) ; ways OSM 448337123 et 448836549 | Coordonnée publiée + OSM, dans le périmètre |
| LS-CF-010 | Échangeur Nzeng-Ayong | Cité de la Caisse / Nzeng-Ayong | Ways OSM 169184393 et 169184394 ; repère approx. 0.4212° N, 9.4658° E | OSM nommé, dans le périmètre |
| LS-CF-011 | Échangeur PK5 | PK5 | Way OSM polygonal 1435847292 ; repère approx. 0.4079° N, 9.4691° E | OSM nommé, dans le périmètre |
| LS-CF-012 | Échangeur / Carrefour Awendjé | Awendjé | Repère d'étude : 0°23′12″ N, 9°28′26″ E (env. 0.38667, 9.47389) ; pont OSM 1435825401 | Coordonnée publiée + OSM, dans le périmètre |
| LS-CF-013 | Échangeur IAI | Lalala-Gauche / IAI-Golf | Ways OSM 170924097 et 170924101 ; repère approx. 0.3709° N, 9.4761° E | OSM nommé, dans le périmètre |
| LS-CF-014 | Échangeur / carrefour Lalala | Lalala-Droite / Lalala-Gauche | Repère de secteur Lalala et zone de travaux Voie Express ; centre exact à fixer dans les routes OSM | Dans le périmètre, point précis à fixer |
| LS-CF-015 | Carrefour Sogatol | Zone Industrielle d'Oloumi / Sogatol | Repère d'étude : 0°22′38″ N, 9°28′19″ E (env. 0.37722, 9.47194) | Coordonnée publiée, dans le périmètre |
| LS-CF-016 | Carrefour / secteur Oloumi | Plaine Niger / Oloumi | Repère d'étude : 0°22′26″ N, 9°27′49″ E (env. 0.37389, 9.46361) | Coordonnée publiée, dans le périmètre |
| LS-CF-017 | Carrefour des Marins | Derrière la Prison / corridor Lycée Technique | Repère de secteur à localiser exactement sur la couche des routes | Dans le périmètre, point précis à fixer |
| LS-CF-018 | Carrefour entrée Lycée Technique | Ancien Sobraga / secteur Lycée Technique | Repère de secteur à localiser exactement sur la couche des routes | Dans le périmètre, point précis à fixer |
| LS-CF-019 | Rond-point Cité des Ailes | Charbonnages / limite nord de jeu | Mentionné dans le marché d'entretien Voie Express ; point exact à contrôler dans les polygones et sur OSM | Admissibilité à confirmer par point routier |
| LS-CF-020 | Échangeur Lycée d'État | Charbonnages / secteur nord | Mentionné comme intervention « sous le pont » dans le marché public ; point exact à contrôler dans les polygones | Admissibilité à confirmer par point routier |
| LS-CF-021 | Rond-point Carnaval | Derrière la Prison / corridor Bel-Air | Mentionné dans le lot Boulevard Triomphal ; point exact à contrôler dans les polygones | Admissibilité à confirmer par point routier |
| LS-CF-022 | Carrefour Hôtel de Ville | Vallée Sainte-Marie / centre | Mentionné dans le marché d'entretien du Boulevard Triomphal ; point exact à contrôler dans les polygones | Admissibilité à confirmer par point routier |
| LS-CF-023 | Pont de la RTG / carrefour d'accès | secteur Cité de la Démocratie / RTG | Way OSM 208495051 ; repère approx. 0.4203° N, 9.4532° E | OSM pont, dans le périmètre |
| LS-CF-024 | Pont d'Akébé / accès | Akébé | Way OSM 1358983759 ; repère approx. 0.39287° N, 9.45889° E | OSM pont, dans le périmètre |
| LS-CF-025 | Pont M'pirah / accès | secteur central-est | Way OSM 1328745502 ; repère approx. 0.38258° N, 9.44847° E | OSM pont, dans le périmètre |
| LS-CF-026 | Franchissement Gué-Gué / carrefours d'accès | Haut/Bas de Gué-Gué | Ways OSM 47290112 et 47290115 ; repère approx. 0.4362° N, 9.4174° E | OSM nommé, dans le périmètre |

**Règle de fusion :** un échangeur et ses intersections de surface ne deviennent pas automatiquement une seule fiche. Si les voies sous l'ouvrage, les bretelles et les carrefours de raccordement ont des géométries ou des identités distinctes, ils recevront des sous-identifiants, par exemple `LS-CF-008-A` (tablier), `LS-CF-008-B` (carrefour au sol), `LS-CF-008-C` (bretelle).

### Vérification de coordonnées à faire avant implantation

Les sites LS-CF-001 à LS-CF-007, LS-CF-014 et LS-CF-017 à LS-CF-022 sont admissibles au niveau du secteur, mais leurs points exacts de chaussée ne sont pas encore fixés dans ce référentiel. Pour éviter de décaler les assets, la prochaine opération SIG devra :
1. sélectionner les tronçons routiers OSM dans le secteur nommé ;
2. calculer les nœuds où trois branches ou plus se rencontrent, plus les nœuds d'accès aux échangeurs ;
3. faire correspondre ces nœuds aux noms utilisés localement ;
4. tester chaque point dans l'union des 72 polygones ;
5. enregistrer latitude, longitude, OSM node/way IDs et confiance de correspondance.

## 4. Ce que les sources scientifiques nous apprennent sur le relief de Libreville

Les publications topographiques décrivent Libreville comme une plaine littorale ondulée, et non comme une ville uniformément plate. Le paysage combine :
- une bande littorale généralement basse ;
- des collines et croupes arrondies ;
- des vallées à fond plat, parfois marécageuses ;
- des petits bassins versants et cours d'eau qui découpent les interfluves ;
- des pentes qui peuvent devenir fortes localement, même si le relief global reste de faible altitude.

Une publication scientifique sur l'environnement physique du Grand Libreville situe l'altitude entre le niveau marin et environ 126 m au Mont Bouët et décrit un gradient de pente de l'ordre de 2 à 10 % pour une partie du système de ruissellement. Elle souligne les débordements de cours d'eau et les inondations de vallées. Une étude sur Libreville-Est rappelle que les zones orientales sont plus élevées et que les altitudes diminuent vers le littoral, où certaines zones sont sous 10 m. Une autre synthèse décrit les collines et vallées à fond plat marécageux.

**Conséquence pour le jeu :** il ne faut pas poser les routes et les carrefours sur un plan horizontal unique. Les routes suivent des lignes de crête, descendent dans des vallons, franchissent des cours d'eau ou longent des zones basses. La pente doit se lire sur les approches du carrefour, pas seulement au centre du nœud.

Sources :
- Menié Ovono et al., étude topographique et hydrographique de Libreville, *Cahiers Nantais* : https://cahiers-nantais.fr/docannexe/file/1166/cn_2019_menie_ovono_pottier.pdf
- « Rainfall Dynamics and Landslides in Urban Areas of Gabon: The Case of Libreville-Est », *Journal of Geoscience and Environment Protection* (2024), DOI 10.4236/gep.2024.128013 : https://www.scirp.org/journal/paperinformation?paperid=135631
- Étude sur les îlots de chaleur et le contexte orographique de Libreville, avec référence à SRTM 30 m : https://www.memoireonline.com/05/25/14694/m_lots-de-chaleur-urbains-et-qualite-de-lair-dans-lagglomeration-de-Libreville2.html
- Atlas des risques CEEAC, fiche Libreville : https://www.gfdrr.org/sites/default/files/ATLAS%20RISQUES%20CEEAC_light.pdf

### Reliefs remarquables à connaître dans la carte globale

Les sources identifient notamment :
- Mont Bouët : environ 126 m ;
- Nkol-Ogoum / Nkol-Ngoum : environ 101 à 126 m selon les sources et le point nommé ;
- Bisségué : environ 104 m ;
- un réseau de vallées et de bas-fonds séparant ces reliefs.

Ces sommets sont des repères régionaux. Il ne faut pas attribuer automatiquement 100 ou 126 m à un carrefour portant un nom de quartier voisin. L'altitude du carrefour doit être extraite du raster DEM au point réel.

## 5. Première lecture du relief par groupes de carrefours

Cette lecture est volontairement qualitative. Elle donne des hypothèses de travail pour savoir quoi vérifier dans le DEM et les photos, pas des altitudes déjà mesurées.

| Groupe de sites | Secteurs de jeu | Lecture de relief à tester | Effet visuel / gameplay à rechercher |
|---|---|---|---|
| Affaires étrangères, Batterie 4, PK0, Jeanne Ebori | Vallée Sainte-Marie, Montagne Sainte, front de mer | Transition entre plateau urbain, pentes vers le littoral et petites dépressions | Descentes, dévers, murs de soutènement, vues dégagées ou masquées, drainage vers les points bas |
| STFO, Rio / La Peyrie | Sorbonne, Venez-Voir, RIO | Collines urbaines découpées par des vallées et drains ; ne pas supposer une pente identique entre les deux sites | Approches en montée/descente, caniveaux, zones où l'eau s'accumule, visibilité réduite au creux |
| Charbonnages, Cité de la Démocratie, Nzeng-Ayong | Charbonnages, Sotega, Cité de la Caisse | Secteur nord-est/est plus ondulé que le front littoral ; relief local à échantillonner | Rampes d'échangeur, remblais/déblais, talus, ravines, ruissellement le long des voies |
| PK5, Awendjé, IAI, Lalala | PK5, Awendjé, Lalala-Gauche/Droite | Alternance de croupes, vallées et zones basses ; les cours d'eau et points bas doivent être repérés | Ponts, buses, fossés, zones humides, chaussées avec dévers et pentes d'approche |
| Sogatol, Oloumi, Pont M'pirah | Zone industrielle d'Oloumi, Plaine Niger | Terrain bas et drainage à vérifier autour des zones industrielles et vallées | Eau stagnante, caniveaux, sols remaniés, raccordements de chaussées |
| Marins, Lycée Technique, Hôtel de Ville, Carnaval | Derrière la Prison, Ancien Sobraga, Vallée Sainte-Marie | Relief local non documenté précisément par les sources consultées | Vérifier les profils des rues et les pentes avant d'orienter le carrefour |

## 6. Mesure altimétrique à effectuer sur le DEM du projet

Le dépôt possède un rapport OSM et le projet a déjà identifié un raster SRTM d'environ 30 m (668 × 743 pixels) dans les ressources de travail antérieures. Toutefois, les fichiers SIG récupérés ici ne donnent pas les altitudes ponctuelles des carrefours. **Aucune altitude de carrefour n'est donc inventée dans cette version.**

La prochaine extraction devra être reproductible et produire `data/osm/intersections_in_gameplay.geojson` ainsi qu'un tableau CSV/JSON comprenant pour chaque site :
- latitude / longitude du point exact ;
- altitude DEM (m) ;
- altitude minimum / maximum dans un rayon de 30 m et 60 m ;
- pente moyenne et pente maximale dans les 30 m autour du centre ;
- différence d'altitude entre le centre et chaque approche (N, NE, E, SE, S, SW, W, NW) ;
- présence d'un cours d'eau, fossé, zone humide ou surface d'eau OSM à proximité ;
- distance au point bas local et à la ligne de crête locale, si le calcul raster le permet ;
- résolution et source du DEM ;
- avertissement d'incertitude : SRTM 30 m lisse les petits talus, remblais, ponts, fossés et chaussées.

**Méthode SIG recommandée dans QGIS :**
1. charger le DEM SRTM et les 72 polygones de quartiers ;
2. créer les points des intersections à partir des nœuds de routes OSM, puis corriger les noms à l'aide des sources locales ;
3. découper le DEM à l'union des 72 polygones ;
4. reprojeter dans une projection métrique locale adaptée à Libreville avant de calculer les pentes ;
5. exécuter « Échantillonner les valeurs raster » sur chaque point ;
6. calculer les profils des huit approches, pas seulement l'altitude du centre ;
7. exporter les valeurs et un profil en coupe pour chaque carrefour ;
8. contrôler visuellement les résultats sur hillshade et courbes de niveau.

Le DEM SRTM est adapté à la lecture du relief général, mais pas à la mesure précise du bombement d'une route, de la hauteur d'un trottoir ou de l'altitude d'un tablier de pont. Ces éléments devront venir de photos, plans ou mesures dédiées.

## 7. Fiche normalisée à remplir pour chaque carrefour avant Blender

Chaque site recevra une fiche distincte avec ces rubriques :

### Identité
- ID permanent ;
- nom principal et alias locaux ;
- arrondissement / quartier gameplay ;
- coordonnées WGS84 du centre et des branches ;
- IDs OSM des nœuds, routes, ponts et POI associés ;
- statut d'inclusion dans le périmètre.

### Géométrie routière
- nombre de branches et angles ;
- nombre de voies par branche ;
- sens de circulation et tourne-à-gauche/droite ;
- terre-pleins, îlots, giratoire, bretelles, voies latérales ;
- largeur de chaussée et rayon de courbure ;
- passages piétons et cheminements.

### Relief et eau
- altitude du centre ;
- profil altimétrique de chaque branche ;
- pente longitudinale et dévers ;
- colline, crête, versant, vallée ou bas-fond ;
- cours d'eau, caniveau, fossé, buse et exutoire ;
- zones inondables / flaques observées, avec source ;
- talus, murs de soutènement, remblais et déblais.

### Aspect réel
- matériau de chaussée ;
- réparations, fissures, nids-de-poule et marquages ;
- feux, panneaux, poteaux, lampadaires, glissières ;
- bâtiments d'angle, enseignes, arbres, statues et monuments ;
- commerces, kiosques, marchés et arrêts de transport ;
- taxis, clandos, piétons et stationnement.

### Références et niveau de confiance
- photo aérienne datée ;
- photos au sol de chaque approche ;
- vidéo publique et horodatage si possible ;
- article / plan / marché public ;
- détails confirmés, détails probables et détails inconnus ;
- état temporel choisi pour le jeu.

### Préparation 3D / Godot
- assets à créer ou réutiliser ;
- terrain / mesh de chaussée / trottoirs / drainage ;
- collisions ;
- LOD et distance d'affichage ;
- trafic, feux et phases par approche ;
- tests à faire en jeu.

## 8. Sources de localisation et d'identification des sites

- Données OpenStreetMap du dépôt : `data/osm/extended/bridges.geojson`, `roads.geojson`, `localities.geojson`, `environment.geojson` ; attribution © OpenStreetMap contributors, ODbL 1.0.
- Étude scientifique donnant des coordonnées de carrefours d'échantillonnage : Carrefour Démocratie (0°25′33″N, 9°27′24″E), Carrefour Awendjé (0°23′12″N, 9°28′26″E), Carrefour Sogatol (0°22′38″N, 9°28′19″E), Oloumi (0°22′26″N, 9°27′49″E), Nzeng Ayong (0°25′46″N, 9°29′06″E) : https://journalajahr.com/index.php/AJAHR/article/download/219/437/394
- Marché public de maintenance de la Voie Express, qui cite notamment Cité des Ailes, Lycée d'État, Charbonnages, Démocratie, Nzeng-Ayong, PK5, Awendjé, IAI, Lalala, Carnaval et Hôtel de Ville : https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf
- Inventaire des ponts du dépôt : `docs/INVENTAIRE_SIG_PONTS_EMPRISE_JOUABLE.md`.
- Contexte topographique et hydrographique : sources scientifiques listées en section 4.

## 9. Ordre de travail après validation SIG

1. **Verrouiller les points d'intersection** et tester leur inclusion exacte dans les 72 polygones.
2. **Échantillonner le DEM** pour tous les points et leurs approches.
3. Produire une carte QGIS de relief : hillshade, courbes de niveau, cours d'eau, carrefours et limites jouables.
4. Compléter les photos et vidéos site par site, sans extrapoler d'un quartier à un autre.
5. Commencer la modélisation avec un carrefour à la fois, en commençant par les sites dont la topologie, le relief et les références visuelles sont les mieux établis.
6. Intégrer dans Godot, lancer le jeu, puis corriger selon les observations de l'utilisateur.

**Règle de livraison :** un carrefour n'est déclaré « prêt à implémenter » que lorsque son point est confirmé dans le périmètre, ses branches sont identifiées, son profil de relief est mesuré et ses principaux détails visuels sont référencés.
