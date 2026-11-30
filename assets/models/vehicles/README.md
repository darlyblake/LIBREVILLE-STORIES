# Catalogue des véhicules

Le système est conçu pour plusieurs catégories de véhicules, pas pour un modèle unique.

## Architecture

- `data/vehicles/vehicle_profiles.json` : paramètres physiques par catégorie (masse, vitesse, freinage, empattement, voie, rayon des roues, transmission et suspension).
- `data/vehicles/vehicle_catalog.json` : association entre chaque identifiant de véhicule, son profil physique, son GLB détaillé et son modèle léger de circulation.
- `game/scripts/vehicle_model.gd` : charge le modèle depuis le catalogue et applique son orientation/décalage sans modifier le GLB source.
- `game/scripts/vehicle_controller.gd` : conduite, roues, caméras, feux, pluie et interface de bord.
- `game/scenes/vehicle.tscn` : scène de référence générique, actuellement configurée avec la berline familiale.

## Deux niveaux de modèles

| Niveau | Utilisation | Modèles |
|---|---|---|
| Détaillé | Joueur, conduite rapprochée, cockpit | 6 voitures + 2 camions |
| Léger | Trafic, parkings et véhicules éloignés | 12 véhicules |

Les GLB détaillés disposent de roues séparées et d'intérieurs. Les modèles légers ont également quatre roues séparées, mais sont réservés à la circulation distante et ne remplacent pas les modèles de conduite rapprochée.

## Catégories prévues

- Berlines, citadines, compactes sportives et limousines
- SUV urbains et 4×4
- Pickups, fourgons et utilitaires
- Camions bennes, tracteurs routiers et bus
- Taxis gabonais, véhicules de police et véhicules de service

Les profils physiques restent indépendants des meshes. Une berline peut être propulsion, une citadine traction, un SUV intégral, et un véhicule utilitaire peut avoir un profil distinct. Les valeurs du JSON sont des bases de simulation à calibrer dans Godot, pas des caractéristiques constructeur certifiées.

## Roues et axes

Les modèles détaillés Vinish utilisent les nœuds `Wheel_FL`, `Wheel_FR`, `Wheel_RL` et `Wheel_RR`. Leur avant d'origine est orienté vers +Z ; le chargeur applique une rotation de PI pour les aligner sur le châssis du jeu qui avance vers -Z.

Le contrôleur identifie les roues visuelles séparément des `VehicleWheel3D` physiques. Les roues physiques assurent suspension/traction/direction ; les meshes du GLB sont animés visuellement. Les dimensions de voie, empattement et rayon sont définies par le profil.

## Portières

Aucun panneau de portière artificiel n'est ajouté lorsqu'un GLB ne fournit pas de pièce animable. L'entrée et la sortie restent disponibles ; l'animation de portière n'est activée que si le modèle possède de vrais nœuds de portière.

## Licences

Les modèles Vinish sont sous Creative Commons Attribution 4.0. Conserver les fichiers `CREDITS.txt` et l'attribution dans les crédits du jeu. Les modèles peuvent être recolorés ou adaptés en conservant l'attribution et en signalant les modifications.
