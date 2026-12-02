# Référentiel des carrefours du périmètre jouable — LIBREVILLE STORIES

**Version :** 1.1 — contrôle de périmètre, relief et compléments documentaires, 1er décembre 2026  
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
| LS-CF-026 | Franchissement Gué-Gué / carrefours d'accès | Haut/Bas de Gué-Gué | Ways OSM 47290112 et 47290115 ; repère approx. 0.4362° N, 9.4174° E | **Hors périmètre actuel** : longitude à l'ouest de l'enveloppe des 72 secteurs (ouest 9.4229029° E) ; exclu de la phase jouable actuelle |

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


## 10. Complément de recherche documentaire — 1er décembre 2026

Cette section ajoute des informations vérifiables issues de la presse gabonaise et d'un dossier officiel de marché public. Elle ne remplace pas les contrôles de géométrie dans les 72 polygones. Les descriptions historiques ne doivent pas être utilisées comme état actuel sans comparaison avec des images récentes.

### 10.1 Sogatol – Ondimba – Baraka/London : matériaux, drainage et inondations

L'Agence Gabonaise de Presse rapporte que les axes **Carrefour Sogatol–Carrefour Ondimba** et **Carrefour Baraka–London** ont fait partie des voies réhabilitées et réceptionnées le 29 juillet 2022. L'article précise que les opérateurs économiques du premier axe subissaient régulièrement des inondations lors de fortes averses. Il décrit pour les travaux du secteur un béton bitumineux de 20 cm d'épaisseur et des caniveaux rehaussés de 70 cm pour améliorer l'évacuation et limiter les débordements.

**Interprétation pour la production 3D :**
- Sogatol–Ondimba doit être étudié comme un nœud routier situé dans un secteur économique sensible au ruissellement et aux inondations.
- Rechercher sur les photos récentes les caniveaux profonds/hauts, les avaloirs, les raccordements de chaussée, les traces de réparations et les points où l'eau peut s'accumuler.
- Le béton bitumineux de 20 cm est une donnée de chantier, pas une indication visuelle permettant de distinguer la chaussée à l'œil. Ne pas créer une chaussée en béton clair sur cette seule base.
- L'article ne permet pas d'affirmer que le carrefour lui-même a été entièrement refait avec un matériau uniforme, ni que l'état de 2022 est encore celui de 2026.

**Confiance :** élevée pour l'existence des travaux et le problème d'inondation rapporté sur l'axe Sogatol–Ondimba ; moyenne pour l'application exacte des détails techniques à chaque branche du carrefour ; faible pour l'état visuel actuel.

Source : AGP, « Des artères réhabilitées aux 4eme et 5eme arrondissements de Libreville », 29 juillet 2022, https://agpgabon.ga/des-arteres-rehabilitees-aux-4eme-et-5eme-arrondissements-de-libreville/

### 10.2 Carrefour Gigi : référence visuelle historique, hors périmètre actuel

Le magazine *L'Union* du 18–19 mai 2019 fournit une description et une photographie particulièrement précises du rond-point de Gigi : monument blanc en béton sur socle rectangulaire, stèle décorée de motifs géométriques, sculpture/masque, pavage au pied, fleurs et chaînes rouges autour du monument. Le même reportage situe autour du carrefour un bâtiment commercial CFC, un supermarché, une pharmacie, un marché de fruits et légumes et plusieurs lieux de restauration.

**Décision de périmètre :** le référentiel actuel classe Gigi hors de la zone jouable. Ces éléments sont archivés uniquement comme référence documentaire pour une éventuelle extension future. Aucun monument, commerce ou asset Gigi ne doit être ajouté à la scène actuelle sur cette base.

**Confiance :** élevée pour l'apparence décrite sur la photographie de 2019 ; faible pour la permanence de ces éléments en 2026.

Source : *L'Union*, supplément 24 Magazine, « Du CFC à “L'endroit”, laissez-vous guider à Gigi », édition du 18–19 mai 2019, https://www.lunion-archives.org/web.11/dmdocuments/N13022-18-19-05-2019-024.pdf

### 10.3 Cité des Ailes et points de vente informels : animation urbaine, pas preuve de topologie

Un article de 2019 sur l'opération municipale « Libérez les trottoirs » cite la Cité des Ailes, Charbonnages, Nzeng-Ayong, Awendjé et IAI parmi les lieux où des commerçants occupaient les trottoirs et espaces publics. Cette source confirme un enjeu d'usage de l'espace public à cette période, mais ne donne ni plan du carrefour, ni largeur de trottoir, ni nombre de vendeurs, ni preuve que les installations sont encore présentes.

Le dossier municipal de prestation d'hygiène et de propreté (appel d'offres n°004-AOO/2024/PE/CL/SG/DGF) énumère les lieux d'intervention de la Voie Express : rond-point Cité des Ailes, échangeur du Lycée d'État sous le pont, échangeur Charbonnages sur le pont, échangeur Démocratie sous l'échangeur, échangeur Nzeng-Ayong sur le pont, PK5 sous le pont ; puis PK5, Awendjé sous le pont, IAI sur le pont, Lalala sous le pont et Pont Nomba. Le document distingue donc explicitement les espaces « sur le pont » et « sous le pont » pour plusieurs échangeurs. Il mentionne aussi le rond-point Carnaval, le carrefour Hôtel de Ville, la descente Multipress et l'avenue Jean-Paul-II.

**Utilisation correcte :**
- employer le marché public comme inventaire de lieux et comme indice sur les niveaux d'ouvrage (tablier/sous-pont), non comme relevé architectural ;
- conserver les sous-espaces des échangeurs séparés dans les fiches Blender/Godot lorsqu'ils ont des voies et circulations différentes ;
- pour Cité des Ailes, vérifier à nouveau l'inclusion du point routier dans les polygones avant tout travail ; son statut demeure « admissibilité à confirmer » dans le tableau ;
- ne pas déduire du seul article de 2019 que les étals sont encore présents.

Sources :
- Courrier des journalistes, « Libreville : Poursuite de l’opération “Libérez les trottoirs” », 1er juin 2019, https://courrierdesjournalistes.net/blog/libreville-poursuite-de-loperation-liberez-les-trottoirs/
- Commune de Libreville, appel d'offres n°004-AOO/2024/PE/CL/SG/DGF, dossier de prestation d'hygiène et de propreté, notamment description des lots, p. 23 du PDF, https://www.lejmp.ga/public/file_dossier/676143ae94db7.pdf

### 10.4 Carrefour Carnaval, Hôtel de Ville, Multipress et Jean-Paul-II : repères documentés, aspect non documenté

Le dossier municipal de 2024 confirme la présence de ces noms dans les circuits d'intervention :
- Rond-point du Carnaval, associé dans la liste à l'échangeur des Charbonnages, au marché d'Ambowé, à la Cité BGFI, à l'école publique des Charbonnages, à une station OLA, au Petit Marché de Bel Air, à la pharmacie Bel Air et au terminus des clandos de Bel Air Transfo.
- Carrefour Hôtel de Ville, mentionné sur le circuit du Boulevard Triomphal avec la ruelle derrière le Sénat et le siège de la BEAC.
- Descente Multipress et avenue Jean-Paul-II, mentionnées dans le même lot du Boulevard Triomphal, entre l'entrée de la Cité de la Démocratie et les feux des Affaires étrangères.

Ces associations sont utiles pour rechercher les bons bâtiments, activités et flux autour des sites. Elles ne prouvent pas que tous ces POI sont visibles depuis le carrefour, ni qu'ils se trouvent à quelques mètres du point central. Les implantations doivent être vérifiées avec les routes/POI OSM et des vues aériennes.

**À obtenir avant modélisation :** photos des quatre approches, vues de l'ouvrage s'il existe, position des commerces/arrêts, marquages au sol, état de la chaussée et pentes.

### 10.5 Réseaux sociaux et vidéos publiques : limites de la recherche

La recherche publique indexée a fait remonter des contenus relayés par des sites tiers et des reportages vidéo, mais l'accès automatisé à TikTok est bloqué et les publications Facebook ne sont pas toutes indexées. Une publication relayée par un annuaire ou un miroir n'est pas équivalente à une source officielle ni à une observation directe.

Pour éviter les erreurs :
1. ne pas déclarer qu'un carrefour a été « vérifié sur TikTok/Facebook » si le post original n'a pas été ouvert et géolocalisé ;
2. enregistrer l'URL du post original, le compte, la date de publication, la date de tournage si connue et les indices permettant d'identifier le lieu ;
3. relever séparément les vues depuis chaque approche et les changements entre dates ;
4. si l'origine d'une vidéo est incertaine, la classer comme indice à confirmer, jamais comme preuve définitive ;
5. les images génériques de recherche ne doivent pas être associées à un carrefour précis sans repère visuel reconnaissable.

### 10.6 Ordre de recherche recommandé après ce complément

1. Terminer le contrôle d'inclusion et le géocodage exact de LS-CF-019 à LS-CF-022 (Cité des Ailes, Lycée d'État, Carnaval, Hôtel de Ville).
2. Décomposer les échangeurs confirmés en tablier, sous-pont, bretelles et carrefours de surface.
3. Compléter les fiches Sogatol et Oloumi avec un relevé du drainage et des zones basses.
4. Chercher des vues datées des sites dans les médias locaux et les comptes sociaux publics, sans extrapoler les détails non visibles.
5. Ne déclarer aucun site prêt pour Blender avant d'avoir son point exact, ses branches, son profil altimétrique et au moins une référence visuelle récente.


## 0. Repères de limites de carte pour l'équipe

Le document de lecture directionnelle destiné à l'équipe et à l'utilisateur est désormais : [`docs/LIMITES_CARTE_JOUABLE_LIBREVILLE.md`](LIMITES_CARTE_JOUABLE_LIBREVILLE.md). Il confirme que l'échangeur de l'Aéroport et le Pont Nomba sont tous deux hors des 72 polygones actuels. Le repère du franchissement de Gué-Gué (LS-CF-026, 9.4174° E) est également à l'ouest de l'enveloppe calculée des secteurs et doit être exclu de la phase actuelle ; ne pas confondre la proximité visuelle du quartier avec l'inclusion géométrique du point. Au sud, les cellules les plus méridionales sont SMAG et Institut des Sports ; au nord, Bas de Gué-Gué, Charbonnages et Cité de la Démocratie. Ne pas traiter ACAE comme une limite administrative certaine : il est cité parmi les quartiers du 5e arrondissement dans les sources publiques et le contour administratif est défini par des éléments géographiques, notamment la rivière Lowé et un marigot. Toute extension vers Owendo ou Akanda doit être décidée comme un changement explicite de périmètre, puis recalculée dans le SIG.


## 5.1 Première correspondance avec l'inventaire SIG automatique (01/12/2026)

Le premier traitement automatique a examiné 4 228 tronçons routiers motorisés et 72 polygones de gameplay. Après regroupement des intersections géométriques situées à 12 m ou moins, il reste **2 664 candidats** (3 527 intersections brutes avant regroupement). Ce total comprend aussi des jonctions de rues locales et des cas topologiques à contrôler : ce n'est pas le nombre de grands carrefours nommés de Libreville.

La table ci-dessous associe les repères approximatifs du référentiel aux candidats les plus proches. La distance est calculée entre le repère indicatif existant et le point SIG ; elle ne prouve pas à elle seule que le candidat est le bon carrefour. Pour les échangeurs, plusieurs candidats proches peuvent correspondre à des bretelles, des accès au sol ou à des jonctions distinctes.

| Site | Candidat(s) SIG proche(s) | Écart au repère | Lecture provisoire |
|---|---|---:|---|
| Charbonnages | `LS-CF-AUTO-ED01A92B`, `LS-CF-AUTO-14C8259D`, `LS-CF-AUTO-D6D70752` | 12 m, 13 m, 16 m | Trois points proches du POI « Échangeur des Charbonnages » ; à distinguer sur imagerie en bretelles / raccordements / voies au sol |
| Affaires étrangères / Bord de mer | `LS-CF-AUTO-3303B3E3`, `LS-CF-AUTO-175F3B4B`, `LS-CF-AUTO-08E59545`, `LS-CF-AUTO-1D599F16`, `LS-CF-AUTO-CA33391F` | Groupe vers 0.40360–0.40432° N / 9.43495–9.43605° E | POI du ministère et boulevard Triomphal présents ; les candidats peuvent être des accès, jonctions ou branches distinctes. Ne pas les fusionner sans lecture aérienne |
| Cité de la Démocratie | `LS-CF-AUTO-71D30F2D`, `LS-CF-AUTO-FD53D7CC`, `LS-CF-AUTO-F1C78486` | 18 m, 29 m, 43 m | Groupe de candidats proches du repère ; géométrie exacte de l'échangeur à vérifier |
| Nzeng-Ayong | `LS-CF-AUTO-1ECA0DD6`, `LS-CF-AUTO-3E4E080A`, `LS-CF-AUTO-754E6A3D` | 8 m, 29 m, 30 m | Plusieurs raccordements proches ; ne pas fusionner le rond-point vers la mairie et l'échangeur |
| PK5 | `LS-CF-AUTO-BC4497DA`, `LS-CF-AUTO-C770CF81` | 34 m, 44 m | POI « Échangeur PK5 » et axes nommés ; correspondance plausible, à confirmer visuellement |
| Awendjé | `LS-CF-AUTO-1DAA7744`, `LS-CF-AUTO-6A4227DC` | 12 m, 27 m | Candidats portant le nom OSM « Rond-point Awendjé » ; un troisième candidat plus éloigné porte aussi ce nom |
| IAI | `LS-CF-AUTO-A8E759DF`, `LS-CF-AUTO-15EAA9CD` | 4 m, 19 m | Proximité forte du repère et de l'avenue Cyriaque Nkoghe Abiaghe ; vérifier les branches de l'échangeur |
| STFO | `LS-CF-AUTO-BA029950`, `LS-CF-AUTO-03DE887F` | Points à 0.40542° N / 9.45899° E et 0.40566° N / 9.45959° E | Les deux candidats portent le POI « STFO » et la rue Théodore Kwaou ; conserver comme deux intersections candidates distinctes jusqu'au contrôle des branches et de la signalisation |
| Sogatol | `LS-CF-AUTO-95D583F8`, `LS-CF-AUTO-90A08B32`, `LS-CF-AUTO-0B6933E4` | 43 m, 47 m, 60 m | Groupe autour de l'avenue Nelson Mandela / boulevard des Bantu ; confirmer les îlots et les flux IAI–FOPI–Oloumi |
| Batterie IV / Batterie 4 | `LS-CF-AUTO-E34D9339` | Candidat à proximité du POI « Batterie 4 » ; coordonnées 0.4192461° N / 9.4282877° E | Correspondance de secteur forte par le POI et l'avenue Valentin Mihindou Mi Nzamba ; vérifier si le point est le carrefour principal ou une jonction d'accès |
| Lalala / échangeur | `LS-CF-AUTO-41AC67B6`, `LS-CF-AUTO-980EE3C7`, `LS-CF-AUTO-E6EEBE3E` | 17 m, 37 m, 40 m | POI « Lalala Echangeur » et caméra ; plusieurs éléments du nœud peuvent être séparés |
| Oloumi | Aucun candidat à moins de 100 m du repère provisoire | — | Le point de référence initial est probablement trop approximatif ou le nœud principal est ailleurs ; ne pas affecter d'ID automatique à ce stade |
| Rond-point Carnaval (LS-CF-021) | `LS-CF-AUTO-7ECF5746`, `LS-CF-AUTO-D5541F7A`, `LS-CF-AUTO-3B50CA16`, `LS-CF-AUTO-9E349578`, `LS-CF-AUTO-08F7F12E` | Groupe compact vers 0.43756–0.43786° N / 9.44109–9.44146° E | Les candidats portent les POI « Carnaval » et « Sipagel-Charbonnages » ; plusieurs branches sont associées à « Rond-point Charbonnages ». Correspondance locale probable, mais le rond-point, ses bretelles et les intersections voisines doivent être séparés sur vue aérienne avant attribution d'un ID final |
| Rio / RIO | `LS-CF-AUTO-77628BCC`, `LS-CF-AUTO-AE62CAF0`, `LS-CF-AUTO-5C597C2F`, `LS-CF-AUTO-8BF20576`, `LS-CF-AUTO-474AB502`, `LS-CF-AUTO-67902F9D` | Groupe de points vers 0.40559–0.40594° N / 9.46401–9.46492° E | POI « RIO », « Monument de la Tolérance » et abribus ; Boulevard Monseigneur Jean-Rémi Bessieux présent sur plusieurs branches. Candidats plausibles pour le secteur RIO, mais ne prouvent pas le carrefour précis des feux de La Peyrie. Garder Rio et La Peyrie comme sous-sites à distinguer |

**Fichiers générés :**
- `data/analysis/carrefours_jouables/report.json`
- `data/analysis/carrefours_jouables/intersections_candidates.csv`
- `data/analysis/carrefours_jouables/intersections_candidates.geojson`

**Règle de validation :** les identifiants `LS-CF-AUTO-…` restent des identifiants techniques de candidats. Ils ne remplacent pas les identifiants stables `LS-CF-001` à `LS-CF-026`. La fusion entre les deux référentiels ne sera faite qu'après contrôle de la vue aérienne, des branches et des éventuels niveaux dénivelés dans QGIS.
