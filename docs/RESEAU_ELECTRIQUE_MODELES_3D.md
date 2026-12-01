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
- Le générateur de signalisation `traffic_signs.gd` étend son rayon de recherche à 9 km autour du joueur, augmente les plafonds de panneaux et ajoute trois sites prioritaires : rond-point Acaé, carrefour face au Palais présidentiel et feux d’Akébé. Chaque site est accroché au nœud d’intersection OSM le plus proche, avec une distance maximale de rapprochement ; si aucun nœud ne se trouve dans ce rayon, le script écrit un avertissement au lieu de placer le feu au hasard.
- Les feux générés reçoivent une console horizontale et un afficheur numérique rouge synchronisé avec le cycle de 18 secondes. Les feux restent pilotés par le cycle du script et la fonction de détection rouge pour les véhicules.
- Validation Godot en jeu non effectuée : le rapprochement OSM des trois sites, l'orientation des consoles, les collisions, la synchronisation des approches et les performances doivent être vérifiés dans le jeu. Le centre du Palais et le repère de l'hôpital d'Akébé servent de points de recherche, pas de relevés topographiques précis du mât.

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


## Sites de signalisation documentés (2026-12-01)

- **Rond-point Acaé / Place Jean-François Aveyra, Ozoungué** : inauguration et aménagement confirmés par la Présidence le 21 décembre 2024. Repère cartographique OSM utilisé pour rechercher l'intersection voisine : 0.34759, 9.47417. [Source officielle](https://presidence.ga/2024/12/21/le-chef-de-letat-procede-a-la-restitution-officielle-du-rond-point-dacae/) ; [repère cartographique](https://mapcarta.com/fr/N5115327802).
- **Carrefour face au Palais présidentiel** : le palais est cartographié sur le boulevard de l'Indépendance à 0.39237, 9.44235. Ce point sert uniquement à rechercher le nœud routier voisin. [Repère cartographique](https://mapcarta.com/fr/W168587922).
- **Feux tricolores d'Akébé** : les feux d'Akébé sont explicitement cités dans la presse et dans des itinéraires publics. Le repère du secteur hospitalier proche (0.38806, 9.45972) est utilisé comme zone de recherche, pas comme position certifiée du feu. [Source de presse](https://union.sonapresse.com/fr/node/18098) ; [repère cartographique](https://ga.geoview.info/libreville_hospital%2C11494873).
- **Autres lieux confirmés à compléter** : ancien ministère des Affaires étrangères, Batterie 4, Géant CK2 / PK 0 (AGP, 8 mai 2023), STFO, feux de La Peyrie, Poste d'Akébé et Carrefour Rio (sources presse et documents publics). Les coordonnées précises des nœuds restent à relever avant d'ajouter des ancrages fixes.


## Signalisation routière – extension du 1er décembre 2026

Le script `game/scripts/traffic_signs.gd` génère maintenant aussi des panneaux de limitation de vitesse à partir du tag OSM `maxspeed` lorsqu'il contient une valeur entière. Le panneau est un disque blanc cerclé de rouge avec la valeur en km/h ; le générateur est plafonné à 18 exemplaires par chargement. Aux carrefours en T identifiés par trois voies et une approche secondaire/tertiaire ou inférieure, il peut générer un panneau triangulaire « CEDEZ » ; les panneaux STOP existants restent utilisés sur les autres approches secondaires. Les passages piétons et panneaux piétons continuent d'être dérivés des objets OSM `crossing`.

**Limites connues :** les vitesses ne sont affichées que si les données GeoJSON contiennent `maxspeed` ; aucune vitesse arbitraire n'est inventée. Les panneaux STOP/cédez-le-passage restent une heuristique géométrique et ne remplacent pas un relevé officiel de priorité. Le test en jeu et la validation du parseur Godot restent à effectuer.


### Extension de signalisation — sens uniques et routes multilignes

Le commit `ea0be93` complète `game/scripts/traffic_signs.gd` :
- les panneaux bleus de sens unique sont générés lorsque la route OSM porte `oneway=yes`, `oneway=1`, `oneway=true` ou `oneway=-1` ; le sens `-1` inverse la direction issue de la géométrie ;
- les limitations `maxspeed` sont maintenant examinées pour chaque ligne d'un objet `MultiLineString`, et les valeurs numériques suffixées par `km/h` sont reconnues ;
- les plafonds sont de 20 panneaux de sens unique et 18 panneaux de limitation par chargement.

**Limites à contrôler en jeu :** le panneau de sens unique est une représentation générique de première passe, placée près du début géométrique de chaque ligne OSM. Les voies à sens unique peuvent être découpées en plusieurs objets ou segments ; il peut donc y avoir des doublons ou un panneau à déplacer après inspection. Les données OSM ne garantissent pas que chaque sens unique possède un panneau physique à cet endroit. Le système n'ajoute pas encore de panneau « sens interdit » à l'entrée opposée. La validation Godot en jeu n'a pas été effectuée.

- Le commit `e422ef9` ajoute aussi un panneau « sens interdit » à l'extrémité opposée des lignes OSM marquées `oneway`, en complément du panneau de sens unique à l'entrée. Cette déduction décrit le sens de circulation de la donnée OSM ; elle ne certifie pas que la signalisation physique est réellement implantée à cet endroit. Les lignes découpées, les géométries inversées ou les tags incomplets peuvent produire des panneaux à vérifier et à repositionner dans Godot.


### Panneaux d'avertissement — ralentisseurs et dispositifs de modération

Le commit `a9dc820` ajoute une première génération de panneaux triangulaires d'avertissement lorsque les objets routiers OSM portent le tag `traffic_calming` avec les valeurs `bump`, `hump`, `table`, `chicane`, `cushion` ou `yes`. Le générateur utilise un pictogramme distinct pour les ralentisseurs et les chicanes et limite l'ajout à 24 panneaux par chargement.

**Limite :** OSM représente souvent les ralentisseurs comme des nœuds ponctuels plutôt que comme des tags de voie. Le code actuel traite les tags présents sur les objets routiers linéaires ; il ne détecte donc pas encore tous les ralentisseurs cartographiés en tant que points. Il faudra étendre le parseur aux objets ponctuels et vérifier l'orientation et l'emplacement exacts en jeu. Aucun panneau n'est ajouté si les tags ne sont pas présents.


### Arrêts de bus issus des objets ponctuels OSM

Le commit `e228427` ajoute un panneau bleu « BUS » lorsqu'un objet ponctuel du GeoJSON porte `highway=bus_stop` ou `public_transport=platform/stop_position`. Le script recherche le segment routier le plus proche pour orienter et décaler le panneau, puis limite le résultat à 30 panneaux par chargement.

**Limites :** cette génération ne crée pas encore d'abri, de banc, de quai ou de ligne de bus. Elle ne peut fonctionner que si ces objets ponctuels sont effectivement présents dans `data/osm/extended/roads.geojson` ; si le fichier ne contient que les voies, aucun panneau d'arrêt ne sera créé. Les arrêts éloignés de plus de 14 m d'un segment routier exploitable sont ignorés. Il faudra confirmer la présence des données et les positions dans Godot.


### Interdiction de stationner et de s'arrêter — tags OSM

Le commit `234ed61` ajoute des panneaux d'interdiction lorsque les voies portent explicitement `parking:lane:both`, `parking:lane:left` ou `parking:lane:right` avec la valeur `no_parking` ou `no_stopping`. Un disque bleu barré est créé pour l'interdiction de stationner ; deux bandes rouges sont affichées pour l'interdiction de s'arrêter. Le générateur est limité à 24 panneaux par chargement.

**Limites :** le code place un panneau au milieu de chaque géométrie routière concernée, pas à chaque début de zone réglementée. Il ne traite pas encore les tags de restriction ponctuels, les horaires, les exceptions, les deux côtés de chaussée séparément ni les panneaux d'interdiction temporaires. L'absence de tag OSM ne signifie pas que le stationnement est autorisé ; elle signifie seulement que le générateur ne possède pas de donnée suffisante pour ajouter ce panneau. La vérification visuelle et réglementaire dans Godot reste nécessaire.


### Synchronisation des feux tricolores

Le commit `9dfa444` supprime les décalages arbitraires calculés à partir du nombre d'enfants de la scène. Toutes les têtes actuellement générées partagent désormais une séquence déterministe : rouge 6 secondes, vert 10 secondes, orange 2 secondes. Le compte à rebours et la fonction `is_red_for_vehicle()` utilisent le même calcul de phase ; l'orange est traité comme un arrêt pour le véhicule.

**Limite importante :** il s'agit d'une synchronisation globale de première sécurité, pas encore d'un véritable contrôleur par carrefour. Le générateur ne crée actuellement qu'une tête de feu par intersection sélectionnée ; il ne modélise pas les différentes voies/approches, les phases protégées de tourne-à-gauche, les feux piétons, ni les temps de dégagement. Le comportement doit être testé en jeu avant d'être considéré comme validé.
