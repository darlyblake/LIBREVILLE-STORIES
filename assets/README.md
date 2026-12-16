# Organisation des assets

- `models/` : modèles 3D, rangés par domaine et usage.
- `textures/` : textures PBR et images de référence nécessaires au rendu.
- `vegetation/source/` : fichiers sources Blender de végétation.
- `animation_sources/` : sources et bibliothèques d'animation conservées pour le rigging et les mouvements.

Les matériaux Godot intégrés aux scènes restent dans les ressources qui les utilisent. Les shaders de jeu sont versionnés avec le code Godot sous `game/shaders/` lorsqu'ils sont autonomes ; les scripts de mouvement restent sous `game/scripts/`.
