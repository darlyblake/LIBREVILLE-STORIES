# Baie des Rois V01 — audit des dépendances de mobilier et landmarks

Date de contrôle : 6 décembre 2026  
Branche contrôlée : `main`  
GLB de référence : `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb`

## 1. Périmètre et intégrité de V01

Le GLB V01 est toujours présent dans le dépôt :
- Taille : 63 819 016 octets.
- Git blob : `93146b80aa02c7e7124951101e2b8e93bc7896cd`.
- Fichier d'import Godot associé : `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb.import`.

Aucune géométrie, scène, texture ou configuration d'import de V01 n'a été modifiée pendant cet audit. Le contenu binaire du GLB n'a pas encore pu être extrait dans cet environnement ; aucun décompte d'objets, de surfaces ou de matériaux internes n'est donc avancé.

## 2. Dépendances déclarées par le script de la Baie

Le script `game/scripts/baie_des_rois.gd` appelle dans son `_ready()` :
1. `_build_bay_water()` ;
2. `_build_pavilions()` ;
3. `_build_baie_street_props()` ;
4. puis l'alignement des objets ajoutés sur le terrain.

Les fonctions `_build_promenade()`, `_build_lawns()`, `_build_amphitheater()`, `_build_palm_rows()`, `_build_sand_zones()` et `_build_coastal_edge()` sont définies dans le script, mais ne sont pas appelées par ce `_ready()`. Elles ne doivent donc pas être considérées comme des éléments actifs de cette séquence de chargement.

### 2.1 Kiosques

`_build_pavilions()` exige deux scènes :
- `res://assets/models/baie_des_rois/kiosque_baie_des_rois.glb`
- `res://assets/models/baie_des_rois/kiosque_baie_des_rois_type_b.glb`

Les générateurs existent :
- `tools/blender/create_baie_des_rois_kiosk.py`
- `tools/blender/create_baie_des_rois_kiosk_type_b.py`

Ils exportent précisément vers le répertoire `assets/models/baie_des_rois/`. Or, au contrôle de l'arbre Git de `main`, aucun fichier ni répertoire `assets/models/baie_des_rois/` n'est présent. Les deux GLB générés ne sont donc pas livrés dans le dépôt à cette révision.

Conséquence dans le code : si `_build_pavilions()` est exécuté dans la scène, le contrôle `ResourceLoader.exists()` échoue, un `push_error` est émis et aucun kiosque n'est instancié. Le code prévoit 8 kiosques au total (4 positions par rangée, deux rangées), avec un exemplaire Type A et sept Type B.

### 2.2 Mobilier de promenade

`game/scripts/baie_des_rois_props_placement.gd` déclare les ressources suivantes :
- palmier principal : `res://assets/models/vegetation/palm_trees.glb` ;
- palmier de secours : `res://assets/models/baie_des_rois/palmier_baie_des_rois.glb` ;
- banc : `res://assets/models/baie_des_rois/banc_baie_des_rois.glb` ;
- lampadaire : `res://assets/models/baie_des_rois/lampadaire_baie_des_rois.glb`.

Aucun de ces quatre chemins exacts n'est présent dans l'arbre Git contrôlé. Le script avertit lorsqu'un modèle est absent et ne place que les familles dont le chargement a réussi. S'il ne charge aucune des trois familles, il s'arrête après une erreur.

Le placement paramétrique prévoit, si toutes les ressources existent :
- 6 palmiers (3 par rangée) ;
- 8 lampadaires (4 par rangée) ;
- 4 bancs (2 par rangée).

Ces quantités sont des intentions du script, pas un constat de présence dans la scène exécutée.

## 3. Landmarks FGIS et COMILOG

Le générateur `tools/blender/create_baie_des_rois_landmarks.py` exporte :
- `assets/models/baie_des_rois/fgis_baie_des_rois.glb` ;
- `assets/models/baie_des_rois/comilog_concept_baie_des_rois.glb`.

Ces deux fichiers ne sont pas présents dans l'arbre Git contrôlé. Le script de génération est bien versionné, mais cela ne signifie pas que les modèles exportés existent ou sont intégrés dans le jeu.

Rappel de statut :
- FGIS : bâtiment livré, reconstruction à comparer aux références photographiques et à l'emprise réelle avant insertion.
- COMILOG : concept architectural documenté ; ne pas l'intégrer comme bâtiment construit sans preuve récente.

## 4. Décisions de production

1. Conserver le GLB V01 intact comme base de comparaison.
2. Ne pas lancer les générateurs Blender ni déposer leurs sorties directement dans la scène active avant validation visuelle des modèles et de leurs emplacements.
3. Produire d'abord les ressources manquantes dans une branche ou un lot de travail V02, puis les tester dans Godot.
4. Vérifier les emprises et les orientations des kiosques, bancs, lampadaires et palmiers sur les photographies et le plan de promenade ; les offsets actuels sont explicitement décrits dans le code comme devant être vérifiés dans Godot.
5. N'ajouter FGIS et COMILOG qu'après rapprochement des volumes du GLB V01 et des photographies, afin d'éviter tout doublon.

## 5. Prochaine étape technique

Le blocage prioritaire n'est pas encore l'amélioration des façades du GLB : c'est l'absence dans le dépôt des ressources GLB que les scripts de kiosques, de mobilier et de landmarks attendent. La prochaine étape sûre consiste à rendre ces dépendances disponibles dans un lot V02, à contrôler leurs exports, puis à comparer leur implantation au GLB V01. L'inventaire interne du GLB V01 (objets, matériaux assignés, vitrages, balcons et brise-soleil) reste en attente d'un accès binaire exploitable.
