# Réseau électrique — références de modèles 3D et intégration

## Direction artistique

Le réseau doit évoquer le Grand Libreville, et non une banlieue nord-américaine :
- privilégier les poteaux en béton et les équipements de distribution cohérents avec les installations d'Afrique centrale ;
- garder les modèles détaillés pour les transformateurs, isolateurs, coffrets, consoles et armoires ;
- les câbles seront des modèles 3D réutilisables ou des segments de câble importés, raccordés entre points d'ancrage ;
- ne pas remplacer les lampadaires gabonais déjà présents par des lampadaires génériques.

## Lampadaires décoratifs aux couleurs du drapeau

Le modèle existant reste :
`res://assets/models/baie_des_rois/lampadaire_baie_des_rois.glb`

Il est actuellement instancié par lots dans `world_map.gd`, selon la classe de route. La prochaine modification devra distinguer les grands axes (Nationale et Voie Express) des rues ordinaires :
- grands axes : modèle décoratif aux couleurs vert-jaune-bleu, de façon continue et régulière le long des tronçons concernés ;
- autres rues : lampadaires ordinaires selon leur catégorie ;
- conserver la géométrie du GLB et lui ajouter un habillage tricolore vertical adapté au mât ;
- éclairage nocturne piloté par l'horloge du monde et le système de coupures électriques ;
- éviter une OmniLight3D active pour chaque lampadaire sur toute la carte : n'activer les vraies sources lumineuses que dans les secteurs proches du joueur, avec un halo/emissif léger à distance.

## État d'implémentation (2026-12-01)

- Le GLB de lampadaire `assets/models/baie_des_rois/lampadaire_baie_des_rois.glb` est le support 3D utilisé ; ses couleurs tricolores n'étaient pas réellement créées par l'ancien code.
- Le script ajoute maintenant trois liserés longitudinaux vert, jaune et bleu, répartis autour du fût et courant sur plusieurs mètres de hauteur. Ce sont des panneaux 3D étroits (pas des anneaux horizontaux) fusionnés au lot MultiMesh pour limiter les appels de rendu. Leur dimension exacte devra être ajustée après contrôle visuel dans Godot face au GLB réel.
- `world_map.gd` réserve désormais ce modèle aux tronçons dont les tags OSM identifient explicitement la Voie Express, une route/nationale, ou RN1/N1 sur une route `trunk`/`primary`.
- L'espacement reste régulier (36 m sur `trunk`/`primary`), avec le décalage entre les deux côtés de la chaussée.
- Le script suit l'heure de `WorldClock` et n'active que quatre `OmniLight3D` proches du joueur au maximum, sans ombres, pour limiter le coût GPU.
- Les lampadaires ordinaires des rues secondaires, les poteaux, transformateurs, câbles et postes électriques importés ne sont pas encore intégrés. Les modèles listés ci-dessous restent des références tant que les fichiers GLB n'ont pas été ajoutés et contrôlés dans le dépôt.
- Le système de coupures par secteur n'est pas encore connecté à ces lumières ; l'activation nocturne actuelle ne simule donc pas encore les coupures SEEG.
- Validation Godot en jeu non effectuée : les placements, les tags OSM réels et le rendu nocturne doivent être vérifiés dans le jeu.

## Bibliothèque de modèles repérés

Les liens ci-dessous sont des références de téléchargement, pas encore des fichiers ajoutés au dépôt. Vérifier le fichier de licence fourni avec chaque téléchargement et conserver les crédits requis.

| Élément | Modèle / source | Licence et remarques |
|---|---|---|
| Poteaux, traverses, isolateurs, transformateurs et segments de câbles | [Poly Haven — Modular Electricity Poles](https://polyhaven.com/a/modular_electricity_poles) | CC0. Pack modulaire réaliste, mais principalement poteaux bois ; 201k triangles pour le pack complet, donc sélectionner les pièces utiles et créer des LOD. |
| Poteau électrique en béton et accessoires | [Vinish.Dev — Power Lines and Substations](https://vinish.dev/free-3d-models/power-lines-and-substations) | CC BY 4.0. La collection annonce un poteau utilitaire en béton, transformateur, isolateurs et équipements. Ajouter l'attribution dans les crédits du jeu. |
| Portée de trois conducteurs aériens | [Tevy — Overhead Power Line Span](https://tevy.dev/models/overhead-power-line-span) | CC0 1.0, GLB, 3 LOD. Segment de câble avec flèche réaliste, à raccorder entre poteaux compatibles. |
| Poste électrique clôturé | [Tevy — Electrical Substation](https://tevy.dev/models/substation) | CC0 1.0, GLB, 3 LOD. À utiliser comme référence pour les postes de distribution adaptés à l'échelle du quartier. |
| Transformateur de distribution sur poteau | [Innerscene — Pole-mounted Distribution Transformer](https://www.innerscene.com/tools/library/3d-parts/pole-mounted-distribution-transformer-7ef8a644) | CC0, GLB. Modèle détaillé avec traverses, isolateurs, fusible et conducteurs courts ; contrôler la taille du fichier avant intégration. |
| Poteau utilitaire léger avec transformateur | [Grab3D — Utility Pole](https://grab3d.com/models/city/utility-pole/) | CC0, GLB 2.5 MB. Modèle bois de style nord-américain : ne pas l'utiliser tel quel comme modèle principal à Libreville. |

## Plan d'intégration

1. Télécharger les GLB retenus et leurs licences/crédits dans `assets/models/infrastructure/electricity/`.
2. Contrôler chaque GLB dans Blender : dimensions réelles en mètres, orientation, origine au pied du poteau, matériaux et nombre de triangles.
3. Préparer au moins deux niveaux de détail pour les objets répétés. Ne pas charger le pack complet de 201k triangles pour chaque poteau.
4. Construire un réseau de points d'ancrage à partir des routes OSM et de leurs secteurs de streaming. Les poteaux doivent rester hors chaussée et hors emprise des bâtiments.
5. Générer les portées de câbles entre les ancrages voisins, avec flèche contrôlée et sans traverser les routes à des endroits incohérents.
6. Placer les transformateurs et armoires seulement sur des emplacements plausibles ; ne pas en placer à chaque poteau.
7. Relier les secteurs électriques au gestionnaire de coupures déjà décrit dans `docs/SEEG_COUPURES_ELECTRICITE_ET_VIE_DES_QUARTIERS.md`.
8. Brancher les lampadaires décoratifs sur l'horloge et l'état d'alimentation du secteur. Prévoir une activation locale des vraies lumières pour préserver les performances.

## Validation

- Les câbles relient effectivement deux poteaux et ne flottent pas.
- Les poteaux sont verticaux, à l'échelle et ne gênent ni les trottoirs ni la circulation.
- Les transformateurs sont montés à la bonne hauteur et possèdent une collision raisonnable si le joueur peut les approcher.
- Les lampadaires tricolores sont visibles le jour et s'allument la nuit sur les grands axes seulement.
- Une coupure de secteur éteint les lampes raccordées sans éteindre les secteurs voisins.
- Les objets électriques suivent le streaming spatial et ne restent pas chargés sur toute la carte.
