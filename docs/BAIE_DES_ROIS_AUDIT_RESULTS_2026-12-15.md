# Baie des Rois — résultats de l'audit des ressources existantes
Date : 15 décembre 2026
Branche : `main`
Workflow : [Audit Baie des Rois existing assets](https://github.com/darlyblake/LIBREVILLE-STORIES/actions/runs/49626380315)

## Résultat technique

Audit Blender 4.3.2 en lecture seule du modèle `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb` et du répertoire `assets/models` / `assets/textures`.

| Mesure | Résultat |
|---|---:|
| Objets dans V01 | 513 |
| Objets mesh | 462 |
| Sommets | 1 161 949 |
| Polygones | 528 564 |
| Matériaux | 182 |
| Images intégrées uniques | 59 |
| Fichiers de textures externes | 121 |
| Modèles 3D répertoriés sous assets/models | 63 |

L'audit est strictement en lecture seule : il n'a modifié ni le GLB V01, ni les textures, ni les modèles.

## Ressources déjà présentes et à réutiliser

- **Kiosques** : groupes `Kiosque_1_Amphi`, `Kiosque_2`, `Kiosque_3`, `Kiosque_4_Mer`, plus `NW_Bras_Ouest_Kiosque_1` à `_4` et `NW_Kiosque_Courbe_Ouest`. Les cinq meshes NW font entre 1 148 et 1 398 sommets chacun.
- **Restaurants** : cinq meshes distincts déjà identifiés : `NW_Resto_La_Braise`, `NW_Resto_Le_Waze_du_BAGE`, `NW_Resto_Morelli_Paille`, `NW_Resto_Pavillon_Est`, `NW_Resto_Pergola_Blanc`. Ils ont déjà des matériaux différenciés (bois, métal, vitrage, tôle, paille, tissu).
- **Palmiers** : 117 meshes nommés `Cocotier_BDR_000` à `Cocotier_BDR_116`, sous le groupe `Cocotiers_Baie_des_Rois`, avec matériaux séparés pour tronc et palmes. Le modèle contient aussi les objets de cuvette et tuteurs.
- **Bancs** : `NW_Bancs_Beton_Blancs` et `BDR_basket_bancs`.
- **Éclairage** : ensembles de lampadaires déjà présents sur promenade, chenal, pont, parking nord et route est.
- **Jeux** : `NW_Aire_de_Jeux_Nord` et `NW_Aire_de_Jeux_Sud` sont deux meshes distincts déjà intégrés.
- **Pavillons** : composants de quatre pavillons K1 à K4, deux restaurants de type pavillon/pergola et `CLAUD_pavillon_arrondi_toit`.
- **Jardinières** : `CLAUD_jardinieres_terrasses` et `CLAUD_plantations_terrasses`.

## Deuxième passe — matériaux des objets prioritaires

La lecture des slots matériaux montre que les cinq kiosques NW réutilisent déjà des matériaux PBR de béton, bois, tôle et métal. Le même socle PBR est partagé par les restaurants. Les textures de ces familles sont majoritairement en 1024×1024, ce qui correspond à la cible 1K du projet.

Des matériaux sans image sont également présents pour les vitrages sombres, tissus blancs, paille et couleurs des équipements de jeux. Ce n'est pas automatiquement un défaut : ces matériaux peuvent être volontairement définis par couleur, transparence ou shader. Il faudra vérifier leur rendu et leurs paramètres avant de les remplacer. Deux images intégrées dépassent le format 1K (2000×1333) ; elles doivent être identifiées et évaluées avant optimisation, sans réduction automatique.

**Première cible de contrôle visuel** : vitrages `NW_Vitre_Sombre`, tissu `NW_Tissu_Blanc`, toit de paille `NW_Toit_Paille`, couleurs `NW_Jeux_Rouge/Jaune/Orange`, puis les UV et l'échelle de répétition des textures PBR. Les matériaux texturés ne doivent pas être remplacés par des versions génériques.

## Éléments non confirmés par la recherche de noms

Aucun objet ne correspond aux mots-clés simples `picnic_table` ou `fountain`. Cela **ne prouve pas leur absence** : ils peuvent être intégrés dans un mesh combiné, porter un nom différent ou être dans une autre source. Il faut une inspection visuelle et hiérarchique avant toute création.

## Priorités de travail — sans doublons

1. **Contrôle visuel des objets existants** : ouvrir V01 dans Blender et examiner les kiosques, restaurants, jeux, bancs, lampadaires, jardinières et pavillons, avec leurs matériaux et UV.
2. **Amélioration ciblée** : corriger les matériaux existants (bois, métal, vitrage, béton, tôle/paille), les UV, normales et détails visibles. Réutiliser la bibliothèque PBR existante et contrôler les résolutions avant toute conversion vers des textures 1K.
3. **Vérification de l'implantation** : conserver les transformations et positions du V01 ; aucune géométrie de route, bâtiment, bordure ou mobilier ne doit être déplacée sans référence fiable.
4. **Éléments potentiellement manquants** : rechercher visuellement tables de pique-nique et fontaine dans les meshes combinés et les sources Blender avant de décider s'il faut les modéliser.
5. **Intégration Godot** : importer les ressources validées, vérifier collisions, LOD/visibilité et performances avec le renderer Compatibility, puis tester dans la scène réelle.

## Limites de cet audit

La correspondance des catégories repose sur les noms d'objets et constitue une liste de candidats, pas une validation artistique. Les dimensions et comptages proviennent des données Blender exportées. Cet audit ne valide pas à lui seul la fidélité photographique, les UV, les collisions Godot, les coordonnées GPS ni l'apparence en jeu.

## Artefacts détaillés

Le workflow publie `inventory.json`, `objects.csv` et `materials.csv` dans l'artefact GitHub Actions `baie-des-rois-existing-assets-audit` (conservation jusqu'au 14 janvier 2027).
