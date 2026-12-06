# Bibliothèque architecturale et matériaux PBR — LIBREVILLE STORIES

> Document de production. Inventaire fondé sur les fichiers déjà présents dans le dépôt et plan d'enrichissement. Une ressource n'est déclarée intégrée qu'après téléchargement, contrôle de licence, import Godot et validation visuelle.

## Objectif

Améliorer le réalisme des bâtiments de Libreville sans uniformiser l'architecture. Les bâtiments majeurs doivent conserver leur silhouette, leurs proportions, leurs ouvertures et leurs couleurs propres. Les empreintes OSM restent la référence d'implantation : enrichir le bâtiment existant, ne pas créer de doublons superposés.

Cible technique : Godot 4.3, glTF 2.0 / GLB, renderer Compatibility, performances contrôlées sur GPU modestes. Privilégier les textures 1K/2K, les matériaux partagés, les meshes instanciés et les collisions simplifiées.

## 1. Audit des ressources déjà présentes

Répertoire principal : `baie des rois/Assets_Textures_et_Arbres/`.

| Famille | Ressources déjà repérées | Utilisation |
|---|---|---|
| Enduit clair | `WhiteStucco/textures/white_stucco_02_*` (diffuse, normal, ARM) | Façades crépies et murs peints clairs |
| Béton | `ConcreteWall/textures/concrete_slab_wall_02_*` (diffuse, normal, ARM) | Murs, dalles, béton apparent |
| Verre | `Glass/Glass_plate_001.jpg` et fichier EPS | Référence visuelle seulement ; pas encore un matériau de vitrage temps réel validé |
| Métal galvanisé | `Metal/MetalGalvanizedSteelWorn001_*` | Tôles, grilles, portails, éléments exposés |
| Tôle profilée | `MetalSheet/textures/box_profile_metal_sheet_*` | Couvertures et bardages métalliques |
| Pierre | `StoneWall/textures/stone_wall_*` | Murs et parements en pierre |
| Travertin | `Travertine/TilesTravertine001_*` | Sols, marches et parvis si les références le justifient |
| Bois | `Wood/1K/Poliigon_WoodVeneerOak_7760_*` | Bois d'intérieur et éléments de menuiserie ; vérifier la licence de cette ressource avant redistribution |
| Textures préparées | `_Prepared_PBR/` et `_Prepared_PBR_v2/` | Variantes de couleur et surfaces prêtes à réaffecter |

**Limite de l'audit :** la présence d'une image ne garantit pas qu'elle soit correctement branchée dans un matériau Godot. Les cartes doivent être identifiées (albedo, normal, roughness, metallic, AO), et leur licence/provenance doit être conservée. Ne pas redistribuer les ressources Poliigon sans vérifier les conditions attachées à chaque fichier.

## 2. Bibliothèque cible

### A. Façades et maçonnerie
- Enduit fin blanc cassé, crème, sable, gris chaud.
- Enduit granuleux / crépi peint.
- Béton brut, béton coffré, béton peint.
- Peinture mate, satinée, décolorée et écaillée.
- Mur en parpaings enduits ou non enduits.
- Brique rouge / brique creuse, uniquement là où elle est visible.
- Parement pierre ou carrelage mural pour bâtiments qui en possèdent.

### B. Vitrages et menuiseries
- Vitrage clair, fumé gris, bronze, bleu/gris réfléchissant.
- Vitrage dépoli pour sanitaires, cages d'escalier et locaux techniques.
- Cadres aluminium naturel, blanc, noir et bronze.
- Fenêtres coulissantes, jalousies, persiennes, grilles de protection.
- Vitrines de commerces, portes vitrées, impostes et baies de halls.

Le verre doit être un matériau dédié (transparence, roughness, teinte, réflexion contrôlée), pas une simple image opaque posée sur une fenêtre. Sur le renderer Compatibility, limiter les surfaces transparentes superposées et privilégier un rendu économique. Ajouter des rideaux ou stores derrière certaines fenêtres pour éviter l'effet de bâtiment vide.

### C. Métal et toiture
- Tôle galvanisée neuve, vieillie et oxydée.
- Tôle ondulée et bac acier.
- Acier peint (noir, blanc, gris, couleurs locales observées).
- Aluminium thermolaqué.
- Garde-corps, grilles, portails, rideaux métalliques.
- Visserie, charnières, gouttières et descentes pluviales.

### D. Bois, sols et finitions
- Bois peint, bois brut, bois verni et bois humide.
- Carrelage céramique, granito, terrazzo et dalles béton.
- Pierre/granit pour marches, seuils et parvis.
- PVC pour conduites, gaines et certains cadres.
- Peinture de sol et marquages de parking.

### E. Usure tropicale crédible
- Traces de ruissellement sous les rebords et climatiseurs.
- Humidité en pied de mur, mousses très localisées, poussière et salissures.
- Peinture passée au soleil, petites zones écaillées, métal piqué.
- Variations d'entretien : bâtiment récent, entretenu, ancien, dégradé.
- Végétation au pied des murs, seulement lorsque le site le justifie.

Ne pas ajouter uniformément de saleté ou de rouille à toute la ville. L'état doit varier selon l'âge, l'entretien et l'exposition du bâtiment.

## 3. Composants 3D réutilisables à fabriquer

Créer une bibliothèque de meshes modulaires, avec pivot, dimensions métriques et variantes :
1. Fenêtre simple, fenêtre coulissante, baie vitrée, jalousie, imposte.
2. Porte bois, porte métallique, porte vitrée, rideau métallique de boutique.
3. Cadres aluminium, appuis, linteaux, volets et grilles.
4. Balcon, garde-corps, coursive, escalier, rampe et auvent.
5. Climatiseur mural, support, tuyau d'évacuation et grille de ventilation.
6. Gouttière, descente d'eau, chéneau, acrotère et débord de toiture.
7. Tôle ondulée, bac acier, toiture béton et charpente apparente.
8. Portail, clôture, mur de limite, barrière et borne.
9. Enseigne, panneau administratif, numéro, boîte aux lettres et éclairage extérieur.
10. Compteur électrique, coffret, antenne, parabole et câblage visible.

Les composants partagés doivent être instanciés pour limiter le coût mémoire. Les façades ne doivent pas être construites en empilant des textures sur un simple cube : les ouvertures, tableaux, cadres, appuis, balcons et débords doivent avoir du relief réel.

## 4. Profils architecturaux à distinguer

Ces profils sont des familles de travail, pas des affirmations sur un bâtiment précis. Les détails exacts doivent venir de photos ou de références locales.

| Famille | Caractéristiques à observer et reproduire |
|---|---|
| Administrations et institutions | Entrée lisible, perron, auvent, signalétique, façades entretenues, vitrages et protections solaires selon le site |
| Immeubles de bureaux | Trame de fenêtres, dalles, balcons techniques, brise-soleil, climatisation, halls |
| Immeubles résidentiels | Balcons, linge/rideaux discrets, grilles, climatiseurs, variations de peinture et d'entretien |
| Commerces de rue | Rideaux métalliques, vitrines, enseignes, auvents, petites extensions |
| Maisons individuelles | Murs enduits ou parpaings, clôture, portail, toiture réelle, cour et annexes |
| Bâtiments artisanaux / entrepôts | Bardage, tôle, portes larges, structures métalliques et surfaces utilitaires |

## 5. Ressources gratuites et licences

### Poly Haven — CC0
- Catalogue textures : https://polyhaven.com/textures
- White Plaster 02 : https://polyhaven.com/a/white_plaster_02
- Concrete Wall 009 : https://polyhaven.com/a/concrete_wall_009
- Brushed Concrete : https://polyhaven.com/a/brushed_concrete
- Concrete Floor 01 : https://polyhaven.com/a/concrete_floor_01
- Metal Plate 02 : https://polyhaven.com/a/metal_plate_02
- Rusty Metal 05 : https://polyhaven.com/a/rusty_metal_05
- Corrugated Iron 03 : https://polyhaven.com/a/corrugated_iron_03
- Rough Wood : https://polyhaven.com/a/rough_wood
- Red Bricks 04 : https://polyhaven.com/a/red_bricks_04
- Licence : https://polyhaven.com/license

Poly Haven ne fournit pas une texture de vitrage architectural dédiée adaptée à chaque type de fenêtre : le vitrage du jeu doit être construit comme matériau Godot, avec des paramètres de teinte et de transparence.

### ambientCG — CC0
- Catalogue : https://ambientcg.com/list
- Béton : https://ambientcg.com/list?category=Concrete
- Briques : https://ambientcg.com/list?category=Bricks
- Métal : https://ambientcg.com/list?category=Metal
- Bois : https://ambientcg.com/list?category=Wood
- Licence : https://ambientcg.com/license/

### Modèles 3D
- Blender (logiciel libre) : https://www.blender.org/download/
- OpenGameArt : https://opengameart.org/
- Kenney (assets gratuits, licence à vérifier par pack) : https://kenney.nl/assets
- Sketchfab filtre téléchargeable : https://sketchfab.com/features/free-3d-models (vérifier chaque licence individuellement)

Les photos de bâtiments réels sont des références d'étude. Ne pas les convertir en textures de jeu ni les redistribuer sans droits adaptés.

## 6. Pipeline de production des bâtiments

1. Lire la fiche du bâtiment, son identifiant OSM, son empreinte et sa position.
2. Rassembler plusieurs vues réelles : face, côtés, arrière si possible, toiture, entrée et environnement.
3. Relever nombre d'étages, proportions, ouvertures, toiture, matériaux et détails. Marquer clairement les mesures estimées.
4. Modéliser à l'échelle métrique dans Blender, en gardant les éléments architecturaux séparés.
5. Créer les matériaux PBR et UV ; partager les matériaux communs sans uniformiser les bâtiments.
6. Exporter en GLB, textures intégrées, collisions simplifiées et LOD si nécessaire.
7. Intégrer le modèle sur l'empreinte existante dans Godot, sans doublon OSM.
8. Contrôler orientation, échelle, collisions, éclairage jour/nuit, pluie, distance et performances.
9. Mettre à jour la fiche du bâtiment seulement après validation visuelle dans le jeu.

## 7. Ordre de traitement

1. Bibliothèque PBR commune et matériaux de vitrage.
2. Kit modulaire fenêtres / portes / balcons / climatiseurs / toitures / clôtures.
3. Cour constitutionnelle et Hôtel des Douanes, puis autres administrations déjà documentées.
4. Immeubles résidentiels et commerces.
5. Maisons et bâtiments secondaires des quartiers.
6. Contrôle en jeu et optimisation.

## 8. Règles de validation

- Garder les fichiers source et métadonnées de licence.
- Ne pas supposer qu'un asset est CC0 sans vérifier sa licence.
- Pas de texture photographique volée ou sans droits.
- Pas de matériau transparent coûteux partout.
- Pas de façades identiques simplement recolorées.
- Pas de modèle détaillé déclaré terminé tant qu'il n'est pas intégré et inspecté dans Godot.
- Pas de déplacement ni de redimensionnement arbitraire des empreintes OSM.

## 9. Première intégration technique — 6 décembre 2026

Les textures Poly Haven ont été téléchargées par GitHub Actions en résolution 2K. Les fichiers `asset.json` confirment notamment la licence CC0 et la résolution pour les matériaux contrôlés.

Fichiers ajoutés dans le projet :

- `game/scripts/building_material_library.gd` : fabrique commune pour enduit, béton, béton vieilli, métal, tôle, brique, bois et verre. Elle charge les cartes diffuse, normale, roughness, AO et metallic disponibles.
- `game/shaders/architectural_glass.gdshader` : vitrage avec teinte, transparence et liseré de Fresnel simulé, sans prétendre calculer une réflexion physique de l'environnement.
- `game/scripts/building_material_preview.gd` et `game/scenes/building_material_preview.tscn` : scène isolée de prévisualisation de cinq matériaux.

### Ouvrir l'aperçu

Dans Godot, ouvrir la scène :

`res://game/scenes/building_material_preview.tscn`

Cette scène est un outil de contrôle et n'est pas définie comme scène principale du jeu. Elle ne modifie donc pas le démarrage normal.

**État de validation :** les fichiers et leurs chemins sont présents dans `main`. L'exécution dans l'éditeur Godot et le contrôle visuel sur la machine cible restent à effectuer ; aucune validation graphique n'est revendiquée à ce stade.

### Règles d'affectation

- Enduit clair : `BuildingMaterialLibrary.make_plaster()`.
- Béton : `BuildingMaterialLibrary.make_concrete()`.
- Béton vieilli : `BuildingMaterialLibrary.make_weathered_concrete()`.
- Métal : `BuildingMaterialLibrary.make_metal()`.
- Tôle : `BuildingMaterialLibrary.make_roof_sheet()`.
- Verre : `BuildingMaterialLibrary.make_glass()`.

Les matériaux sont des ressources partagées : ne pas créer une copie indépendante pour chaque fenêtre ou chaque façade. Pour les bâtiments administratifs, choisir les teintes et les matériaux après comparaison avec les références photographiques propres à chaque site.


## 10. Kit de détails de façade réutilisables

Le script `game/scripts/building_facade_kit.gd` fournit des composants procéduraux indépendants à ajouter aux scènes de bâtiments déjà présentes :

- `make_window()` : vitrage, cadre, meneaux verticaux et appui ;
- `make_door()` : panneau, dormant et poignée ;
- `make_balcony()` : dalle, garde-corps frontal et retours latéraux ;
- `make_ac_unit()` : caisson, grille frontale, ailettes et support ;
- `make_railing()` : lisse haute/basse et barreaux.

Exemple d'utilisation depuis un script de bâtiment :
```gdscript
var window := BuildingFacadeKit.make_window(1.4, 1.5, 0.06)
window.position = Vector3(2.0, 3.2, 0.15)
add_child(window)

var ac := BuildingFacadeKit.make_ac_unit()
ac.position = Vector3(2.7, 2.8, 0.35)
add_child(ac)
```

Les pièces sont orientées dans le plan XY, avec leur profondeur sur Z. Leur pivot est au centre de la pièce, sauf les éléments de balcon qui prennent le niveau de la dalle comme référence. Les dimensions et positions d'exemple sont indicatives : elles doivent être relevées sur les photos et adaptées à l'échelle du bâtiment.

**Règle d'intégration :** ne pas instancier ces détails automatiquement sur toutes les empreintes OSM. Les utiliser seulement sur les bâtiments dont les façades sont documentées, en les attachant au bâtiment existant. Éviter les fenêtres procédurales sur les façades déjà détaillées dans un GLB.

**État de validation :** le script est ajouté au dépôt ; l'import Godot 4.3 et le contrôle visuel restent à confirmer par le workflow et l'ouverture de la scène dans l'éditeur.


### Compléments pour les façades tropicales et commerciales

Le kit contient également trois pièces spécialisées :

- `make_security_grille()` : grille métallique de protection devant une fenêtre ;
- `make_louver_shutter()` : volet persienné à lames inclinées ;
- `make_shop_sign()` : enseigne personnalisable pour les commerces, ateliers et boutiques.

Ces éléments ne doivent pas être posés uniformément sur tous les bâtiments. Les grilles, volets, enseignes, climatiseurs et balcons doivent varier selon les photographies, l'usage du bâtiment et le quartier. Pour les maisons et petits commerces, privilégier des combinaisons réalistes et irrégulières plutôt qu'une façade répétée à l'identique.
