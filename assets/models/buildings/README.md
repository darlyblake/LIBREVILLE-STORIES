# Bâtiments — état réel et production

## Ce qui existe actuellement

Le monde Godot dispose déjà d'une représentation procédurale de nombreux bâtiments à partir des géométries et attributs OSM :
- emprises au sol et volumes extrudés ;
- hauteurs estimées à partir de `height` ou `building:levels`, avec valeurs de repli lorsque les attributs manquent ;
- variations de teintes selon les catégories et attributs OSM ;
- matériaux génériques avec textures PBR pour certains murs et toitures ;
- détails de façade procéduraux (fenêtres, portes et éléments simples).

Cette couche donne du volume à la ville, mais **ne constitue pas une reproduction fidèle de chaque bâtiment réel**. Les façades, enseignes, balcons, toitures, dégradations, clôtures et détails architecturaux locaux ne sont pas relevés individuellement. Les couleurs et matières issues d'OSM restent indicatives.

## Modèles 3D distincts déjà présents dans le dépôt

- Repères architecturaux : cathédrale Sainte-Marie de Libreville, église Saint-Michel de Nkembo et mission protestante Baraka.
- Baie des Rois : kiosques, pavillons/restaurants, fontaine, bancs, aire de jeux, lampadaires, palmiers, massif tropical et tables de pique-nique.
- Environnement : deux modèles de rochers côtiers, végétation et mobilier urbain.

Ces assets ne signifient pas que tous les bâtiments de Libreville sont modélisés. Les éléments de la Baie des Rois sont du mobilier et des équipements de site, pas une bibliothèque complète d'immeubles urbains.

## Travail restant pour une vraie ville reconnaissable

1. Construire un inventaire géoréférencé des bâtiments remarquables et des fronts urbains, dans le périmètre jouable validé.
2. Réunir des références visuelles autorisées et datées pour les bâtiments qui doivent être fidèles.
3. Créer des familles architecturales gabonaises réutilisables pour les bâtiments secondaires, sans répéter une façade unique.
4. Modéliser individuellement les monuments, administrations, hôpitaux, écoles, hôtels et commerces prioritaires.
5. Produire des textures cohérentes (enduits, béton, tôle, verre, peinture vieillie, enseignes) et documenter la provenance/licence.
6. Intégrer les modèles dans Godot avec collisions simplifiées, LOD, niveaux de détail et streaming.

## Règles de production

- Ne jamais présenter une extrusion OSM comme un modèle réel photographiquement fidèle.
- Ne pas inventer les façades ou l'architecture d'un bâtiment nommé sans référence vérifiable.
- Garder les dimensions géographiques, les hauteurs et les emplacements séparés des choix artistiques.
- Respecter strictement le périmètre de jeu validé ; ne pas étendre automatiquement aux communes voisines.
- Conserver des budgets de polygones et de textures adaptés au renderer Compatibility, avec options graphiques réglables.

## Fichiers techniques concernés

- `game/scripts/world_map.gd` : génération et chargement des volumes de bâtiments.
- `game/scripts/world_map_building_style_utils.gd` : choix des couleurs, hauteurs et paramètres de détails.
- `game/scripts/facility_generator.gd` : génération de certains équipements et établissements.
- `docs/ART_DIRECTION_3D.md` : direction artistique et contraintes d'intégration.

Chaque modèle individuel doit être contrôlé dans Blender et dans Godot avant d'être déclaré terminé.
