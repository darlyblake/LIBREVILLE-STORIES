# Inventaire réel — Baie des Rois V01

Date de l'inspection : 7 décembre 2026  
Dépôt : `darlyblake/LIBREVILLE-STORIES`  
Branche : `main`  
Source inspectée : `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb`  
SHA-256 de la source : `6bbca8fe2f56f23e8956ae967ce3099fce6a0bd223dae355e28814c55189b140`  
Taille : 63 819 016 octets  
Blender : 4.3.2  
Workflow : `audit-baie-v01.yml`, run `47775168712` — succès  
Artefact : `baie-des-rois-v01-inventory` (145 885 octets)

## 1. Résultat global

L'import réel du GLB dans Blender a réussi. L'inventaire contient :

| Mesure | Résultat |
|---|---:|
| Objets | 513 |
| Objets maillage | 462 |
| Objets non-maillage (principalement Empty) | 51 |
| Sommets | 1 161 949 |
| Arêtes | 1 366 132 |
| Polygones | 528 564 |
| Slots de matériaux | 699 |
| Noms de matériaux distincts | 180 |
| Images distinctes référencées | 59 |
| Références de nœuds image | 1 610 |
| Références image non empaquetées | 0 |

Les images référencées par les matériaux sont empaquetées dans le GLB : l'inventaire ne révèle donc pas de dépendance de texture externe manquante. Cela ne garantit pas que chaque texture soit affectée au bon objet ni que son rendu soit correct dans Godot.

L'emprise des maillages dans les coordonnées locales du GLB est d'environ 1 400 × 1 300 m, pour une hauteur maximale d'environ 131,9 m. Ces dimensions sont celles du fichier importé, pas une validation de géoréférencement réel.

## 2. Bâtiments et structures effectivement présents

### Bâtiment courbe « CLAUD » (nom interne du groupe)

Le groupe contient 24 maillages et couvre environ 60 × 43 m, pour une hauteur de façade d'environ 21 m. Il est nettement plus détaillé qu'un simple volume :

- volumes d'étages arrondis et bandeaux horizontaux ;
- dalles de terrasses courbes, acrotères et jardinières ;
- vitrages d'étages, montants et vitrines au rez-de-chaussée ;
- lames verticales en bois ;
- entrée vitrée double, piliers en retrait et encadrements ;
- pavillon arrondi sur terrasse, tables, chaises et parasols.

Les matériaux utilisent notamment des textures de stuc, bois, métal et feuillage. Les matériaux nommés « vitrages » ont des valeurs Principled relevées avec roughness 0,05, metallic 0,55, alpha 1 et transmission 0. Cela peut produire un vitrage teinté/réfléchissant, mais ce relevé ne prouve pas une transparence physiquement correcte : l'apparence devra être vérifiée visuellement dans Blender et Godot.

Le nom « CLAUD » est conservé comme identifiant technique ; il ne suffit pas à confirmer l'identité réelle du bâtiment photographié.

### Complexe au nord de la Baie

Le groupe `Complexe_Baie_des_Rois_Nord` contient cinq maillages :
- murs béton ;
- dalles et balcons ;
- baies/fenêtres ;
- poteaux de chantier ;
- filets de chantier.

L'emprise principale est d'environ 83 × 67 m et la hauteur d'environ 30 m. Les noms et matériaux de chantier indiquent une représentation provisoire/en travaux, pas une façade finale terminée.

### Groupe nord-ouest — bâtiments nommés dans le GLB

Trois maillages notables sont présents :
- `NW_Complexe_King_Bay_Center` : environ 93 × 84 × 39 m ;
- `NW_Immeuble_Courbe_Rives` : environ 103 × 61 × 30 m ;
- `NW_Siege_COMILOG_Chantier` : environ 45 × 57 × 36 m.

Ces maillages existent bien dans la V01, contrairement à ce qu'une lecture limitée aux anciens exports séparés pouvait laisser penser. Leurs noms internes ne prouvent toutefois pas leur identité architecturale réelle. Les matériaux incluent béton de chantier, métal, vitrages sombres, palissades et éléments de grue : il faut comparer ces volumes aux photographies avant de les considérer comme des bâtiments terminés ou confirmés.

### Immeubles à l'est

Deux ensembles sont présents :
- `Immeuble_Est_1` : béton clair, vitrages bleutés et brise-soleil bronze ;
- `Immeuble_Est_2` : bandeaux béton clair, vitrages teal et meneaux métalliques.

Leurs hauteurs relevées sont respectivement d'environ 26 m et 29 m. Les matériaux sont déjà séparés par fonction, ce qui facilite une amélioration ciblée des façades.

### Tours et FGIS : distinction essentielle

Les groupes `Tour_1` et `Tour_2` contiennent des structures nommées explicitement « placement_hypothetique » et « structure_provisoire », avec noyaux, coffrages et grues indicatives. Les structures atteignent environ 109 m et 96 m. Elles doivent rester identifiées comme volumes hypothétiques/provisoires ; ne pas les présenter comme des tours achevées.

Le groupe `Batiment_FGIS_OSM_1126664274` contient neuf objets de type Empty, mais aucun maillage descendant et aucune géométrie de bâtiment. **Le bâtiment FGIS n'est donc pas modélisé dans cette V01** : seuls des repères/objets vides sont présents. Il ne faut pas compter ces Empty comme un bâtiment construit ni les confondre avec un modèle FGIS séparé.

## 3. Points de performance à examiner

Les dix maillages les plus lourds totalisent environ 207 404 polygones, soit 39,2 % du total. Les principaux contributeurs sont :

| Objet | Polygones |
|---|---:|
| Potelets_garde_corps_approx | 44 856 |
| NW_Enrochement_Cote | 37 380 |
| BDR_Cloture_Grilles_Metal | 32 196 |
| CLAUD_plantations_terrasses | 26 400 |
| Potelets_barriere_approx | 20 916 |
| NW_Garde_Fous_Mer | 10 992 |
| Tour_1_placement_hypothetique_structure_provisoire | 10 920 |
| Tour_2_placement_hypothetique_structure_provisoire | 9 624 |

Les potelets, garde-corps et enrochements sont les premiers candidats à examiner pour instancing, LOD ou simplification contrôlée. Ne pas appliquer de décimation aveugle : ces éléments définissent les silhouettes de la promenade et du littoral. Les plantations de terrasses doivent aussi être examinées pour déterminer si elles sont réellement nécessaires à pleine densité à toutes les distances.

Le nombre ci-dessus est un nombre de polygones Blender, pas un nombre de triangles rendu. Le script actuel ne calcule pas encore les triangles évalués après triangulation.

## 4. Plan de travail V02 — sans toucher à V01

1. Produire des captures Blender/Godot de chaque groupe de bâtiment avec noms d'objets et orientation visibles.
2. Comparer CLAUD, les bâtiments nord-ouest et les immeubles est aux références photographiques ; ne pas déduire leur identité uniquement de leurs noms.
3. Vérifier en priorité les vitrages : transparence, teinte, réflexion, épaisseur, menuiseries et intérieur visible.
4. Vérifier les bandeaux, balcons, garde-corps, brise-soleil, bois, soubassements et toitures.
5. Séparer clairement les objets terminés, les volumes en chantier et les volumes hypothétiques.
6. Mesurer le coût des potelets, barrières, enrochements et plantations ; proposer des LOD/instances avant toute réduction.
7. Créer une copie de travail V02 et y appliquer les corrections validées uniquement. Conserver le GLB V01 et son SHA-256 comme référence immuable.

## 5. Limites de cet inventaire

Cet audit prouve l'import et décrit les objets, dimensions, polygones, matériaux et références d'images. Il ne constitue pas encore :
- une validation visuelle de chaque façade ;
- une identification certaine des bâtiments par comparaison photo ;
- une vérification des UV, normales, transparences et reflets en jeu ;
- une validation du géoréférencement ou de la position réelle de chaque bâtiment ;
- une mesure du coût GPU réel dans Godot.

## 6. Fichiers de preuve

L'artefact GitHub `baie-des-rois-v01-inventory` contient :
- `inventory.json` — inventaire complet ;
- `objects.csv` — objets, dimensions, parents et statistiques ;
- `materials.csv` — slots, valeurs Principled et nœuds image ;
- `source_sha256.txt` — empreinte du GLB source.

Aucune modification du GLB V01 n'a été effectuée par ce workflow.
