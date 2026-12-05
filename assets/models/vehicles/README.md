# Catalogue des véhicules

## État actuel

L'ancienne flotte Vinish.Dev a été retirée : ses portières étaient fusionnées à la carrosserie et ne répondaient pas au besoin d'animation indépendante.

Le catalogue est volontairement vide pendant le remplacement. Aucun ancien GLB ne doit être réintroduit par un workflow automatique.

## Critères obligatoires pour la nouvelle flotte

- Portières avant et arrière en nœuds indépendants, avec pivots cohérents.
- Roues séparées, avec pivots exploitables pour rotation et braquage.
- Volant, sièges et intérieur présents pour les véhicules destinés au joueur.
- Éléments mobiles spécifiques séparés (capot, coffre, hayon, portes coulissantes, benne).
- Vérification réelle de l'arborescence de chaque GLB avant ajout au catalogue.
- Modèles légers distincts pour le trafic si nécessaire.

Les profils physiques restent séparés des meshes dans `data/vehicles/vehicle_profiles.json`.

## Intégration

Le nouveau catalogue sera rempli uniquement après téléchargement et audit des fichiers GLB. Ne pas référencer de chemin vers un modèle inexistant.
