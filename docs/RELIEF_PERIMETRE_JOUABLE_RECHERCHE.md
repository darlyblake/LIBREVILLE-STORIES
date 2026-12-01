# Dossier de recherche — relief du périmètre jouable

**Périmètre de référence :** les 72 polygones de `data/osm/neighbourhoods.geojson`.  
**État :** inventaire altimétrique des 72 secteurs exécuté ; hillshade et courbes de niveau générés et contrôlés dans l'artefact du workflow. La lecture géographique détaillée des crêtes, versants et fonds de vallées reste à faire avant toute validation finale du terrain.  
**Règle :** aucune altitude régionale ni aucun relief extérieur ne doit être attribué à un secteur jouable sans vérification spatiale dans son polygone.

## 1. Ce que les sources établissent sur Libreville

Les sources décrivent un relief de plaine littorale ondulée, composé de collines, de crêtes allongées et de vallées à fond plat, parfois marécageuses. Une ligne de crête majeure est décrite suivant une orientation générale sud-est / nord-ouest. Cette morphologie interdit de représenter la carte comme une surface plane ou comme une pente uniforme vers la côte.

- Le mémoire de master de Zolo-M’Bou Dergy-Strede (Université Omar Bongo, 2022–2023) décrit la plaine littorale, les vallées marécageuses, les collines et les longues croupes/interfluves. Il rapporte, en citant des travaux antérieurs, des altitudes allant du niveau côtier à environ 126 m dans l’agglomération élargie. Il présente aussi une carte des pentes issue d’un SRTM 30 m.
- Backita Moussounda et al. (2024), dans *Rainfall Dynamics and Landslides in Urban Areas of Gabon: The Case of Libreville-Est*, décrit les collines de l'est de Libreville et le rôle du Mont Nkol-Ogoum (126 m) dans son secteur d'étude. Cette étude concerne Libreville-Est : elle ne prouve pas que chaque relief décrit se trouve dans les 72 secteurs de notre carte.
- L’Atlas des risques de la CEEAC (2021), fiche Libreville, décrit une alternance de collines et de vallons à fond plat, souvent marécageux, avec le Mont Bouët indiqué à 126 m. Cette description est un contexte urbain général, pas une mesure de chaque secteur du jeu.

## 2. Application stricte aux 72 secteurs

Le GeoJSON contient notamment un secteur nommé **Mont Bouet**, ainsi que Sibang, Nzeng Ayong, Terre-Nouvelle, Cité de la Caisse et Cité des Ambassadeurs dans le 6e arrondissement de gameplay. Le secteur Mont Bouet est donc un candidat prioritaire pour vérifier la crête et les altitudes élevées dans notre périmètre.

En revanche, **Nkol-Ogoum** et **Bisségué** ne figurent pas parmi les 72 noms de secteurs du GeoJSON actuel. Leurs altitudes publiées (126 m et environ 104 m dans les références consultées) ne doivent donc pas être reportées dans le jeu comme des sommets validés. Ils ne pourront être retenus que si l'intersection exacte avec un polygone jouable est démontrée et si la limite de gameplay est effectivement destinée à les inclure.

La liste des 72 secteurs et leurs polygones, et non les noms d'arrondissements administratifs, demeure l'autorité géographique du projet.

## 3. Inventaire numérique ajouté au dépôt

Le script `tools/terrain/analyze_playable_relief.py` produit un rapport par polygone à partir du DEM SRTM1 déjà présent :

- min, P10, P25, médiane, P75, P90, P95 et maximum d'altitude ;
- percentiles de pente calculés sur la grille ;
- coordonnées du centre de la cellule la plus élevée ;
- nombre de cellules DEM valides et signalement des secteurs sans couverture.

Le découpage est fait sur les centres de pixels à l'intérieur des polygones (`all_touched=false`). Le résultat est écrit dans :

- `data/analysis/relief_jouable/relief_secteurs.json`
- `data/analysis/relief_jouable/relief_secteurs.csv`

Le workflow `.github/workflows/analyze-playable-relief.yml` automatise ce calcul et conserve les rapports comme artefact. L'exécution du 1er décembre 2026 (run 7) s'est terminée avec succès. Le générateur `tools/terrain/build_playable_relief_visuals.py` produit aussi le hillshade `data/analysis/relief_jouable/hillshade_72_secteurs.png` et les courbes `data/analysis/relief_jouable/courbes_niveau_5m.geojson` (891 segments, 27 niveaux de 5 m). Les courbes sont découpées par intersection avec l'union des 72 polygones.

## 4. Limites techniques à respecter

1. Le SRTM1 du dépôt est un modèle d'environ 30 m. Il est utile pour la forme générale des collines et vallées, mais pas pour les profils exacts de chaussée, petits talus, fossés, remblais, murs, ravins étroits ou ouvrages.
2. Le Copernicus GLO-30 comparé au SRTM présente un écart absolu moyen d'environ 3,06 m sur la grille commune. Copernicus GLO-30 est un **DSM** (surface incluant bâtiments et végétation), et non un DTM nu-sol. Il ne faut ni moyenner les deux modèles ni interpréter chaque écart comme une erreur.
3. Les valeurs d'altitude négatives ou proches du niveau marin doivent être contrôlées avec la côte et les masques terrestres. Le SRTM ne fournit pas de bathymétrie.
4. Les pentes calculées sur 30 m sont des pentes de terrain généralisées. Elles ne remplacent pas une vérification locale plus fine.
5. Les polygones sont des limites de gameplay dérivées d'OSM, pas des limites administratives officielles.

## 5. Ordre de travail conservé

1. [x] Exécuter et contrôler le rapport d'altitude des 72 polygones ; les 72 secteurs ont des pixels SRTM valides.
2. [x] Générer le hillshade et les courbes de niveau ; contrôler le PNG (668 × 743, masque transparent hors zones couvertes) et le GeoJSON (891 LineStrings, 27 niveaux, pas de 5 m).
3. [ ] Examiner dans QGIS les secteurs ayant les plus grands écarts d'altitude et les pentes les plus fortes ; superposer les limites des secteurs et les routes pour identifier les crêtes, versants, replats et fonds de vallées.
4. [ ] Comparer les modèles de terrain disponibles sans les fusionner aveuglément ; documenter les différences et leur cause probable.
5. [ ] Corriger/compléter le relief jouable et valider la continuité des transitions entre secteurs.
6. **Seulement après validation du relief**, reprendre la vérification des carrefours et mesurer les altitudes au centre et sur les approches.

Aucun travail sur les carrefours ne doit être présenté comme terminé pendant que les étapes 1 à 4 restent ouvertes.

## 6. Sources documentaires

- Backita Moussounda, J. L., Bivegue-Bivegue, A. G. L. B., Mboumbou Makanga, F. L. & Maloba Makanga, J. D. (2024). *Rainfall Dynamics and Landslides in Urban Areas of Gabon: The Case of Libreville-Est (Gabon).* Journal of Geoscience and Environment Protection, 12, 239–264. DOI: https://doi.org/10.4236/gep.2024.128013
- Zolo-M’Bou Dergy-Strede (2022–2023). *Îlots de chaleur urbains et qualité de l’air dans l’agglomération de Libreville.* Mémoire de master recherche, Université Omar Bongo, Département des Sciences Géographiques, Environnementales et Marines. https://wikimemoires.net/2025/07/ilots-de-chaleur-urbains-a-libreville-etude-approfondie/
- CEEAC / GFDRR (2021). *Atlas des risques de la CEEAC*, fiche 100 « Libreville ». https://www.gfdrr.org/sites/default/files/ATLAS%20RISQUES%20CEEAC_light.pdf
- Copernicus Data Space Ecosystem. *Copernicus DEM — Global and European Digital Elevation Model* (description officielle du DSM GLO-30/GLO-90). https://dataspace.copernicus.eu/explore-data/data-collections/copernicus-contributing-missions/collections-description/COP-DEM
