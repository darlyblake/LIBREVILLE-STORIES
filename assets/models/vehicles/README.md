# Catalogue des véhicules

Le système est conçu pour plusieurs catégories de véhicules, pas pour un modèle unique.

## Architecture

- `data/vehicles/vehicle_profiles.json` : paramètres physiques par catégorie (masse, vitesse, freinage, empattement, voie, rayon des roues, transmission et suspension).
- `data/vehicles/vehicle_catalog.json` : association entre chaque identifiant de véhicule, son profil physique, son GLB détaillé et son modèle léger de circulation.
- `game/scripts/vehicle_model.gd` : charge le modèle depuis le catalogue et applique son orientation/décalage sans modifier le GLB source.
- `game/scripts/vehicle_factory.gd` : crée un véhicule conduisible détaillé ou un visuel léger de circulation.
- `game/scripts/vehicle_controller.gd` : génère les roues physiques et la collision à partir du GLB ; gère conduite, caméras, feux, pluie et tableau de bord.
- `game/scenes/vehicle.tscn` : scène générique de châssis, actuellement configurée avec la berline familiale.

## Deux niveaux de modèles

| Niveau | Utilisation | Modèles |
|---|---|---|
| Détaillé | Joueur, conduite rapprochée, cockpit | 7 voitures + 1 pickup + 2 camions |
| Léger | Trafic, parkings et véhicules éloignés | 12 véhicules |

Les GLB détaillés disposent de roues séparées et d'intérieurs. Les modèles légers sont réservés à la circulation distante et aux véhicules non conduisibles pour le moment.

## Catégories prévues

- Berlines, citadines, compactes sportives et limousines
- SUV urbains et 4×4
- Pickups, fourgons et utilitaires
- Camions bennes, tracteurs routiers et bus
- Taxis gabonais, véhicules de police et véhicules de service

Les profils physiques restent indépendants des meshes. Une berline peut être propulsion, une citadine traction, un SUV intégral, et un véhicule utilitaire peut avoir un profil distinct. Les positions des roues, l'empattement, les voies et le rayon moyen des pneus sont recalculés depuis le GLB lorsqu'il est chargé. Les valeurs JSON complètent les caractéristiques de conduite.

## Roues et axes

Les modèles détaillés utilisent des nœuds de roues séparés. Le contrôleur crée une roue physique `VehicleWheel3D` par roue visuelle détectée ; il ne dépend donc pas d'un châssis limité à quatre roues. Cela permet de gérer les voitures, pickups et camions multi-essieux avec le même principe.

Les modèles Vinish sont orientés vers +Z à l'origine ; le chargeur applique une rotation de PI pour les aligner sur le châssis du jeu qui avance vers -Z.

## Portières

Aucun panneau de portière artificiel n'est ajouté lorsqu'un GLB ne fournit pas de pièce animable. L'entrée et la sortie restent disponibles ; l'animation de portière n'est activée que si le modèle possède de vrais nœuds de portière.

## Licences

Les modèles Vinish sont sous Creative Commons Attribution 4.0. Conserver les fichiers `CREDITS.txt` et l'attribution dans les crédits du jeu. Les modèles peuvent être recolorés ou adaptés en conservant l'attribution et en signalant les modifications.
