# Modèles féminins non riggés — LIBREVILLE STORIES

## negroabla.glb

- Statut : **en attente de rigging**.
- Le GLB contient 12 meshes et 24 nœuds.
- Aucun objet `skin` / squelette glTF n'est déclaré.
- Aucune animation n'est intégrée.
- Les matériaux sont des matériaux de repli ; aucune image/texture n'est embarquée dans le GLB.

Ce modèle est conservé comme source visuelle, mais n'est pas placé dans le catalogue actif des PNJ : le système de foule a besoin d'un squelette pour les animations humanoïdes. Ne pas le déplacer dans `assets/models/characters/` avant d'avoir ajouté un rig valide et testé l'import Godot.

Étapes avant activation :
1. Ouvrir le modèle dans Blender et vérifier la géométrie.
2. Ajouter un armature humanoïde et faire le skinning.
3. Ajouter/retargeter idle, walk et run.
4. Vérifier les textures et matériaux (l'archive de textures doit être fournie séparément si nécessaire).
5. Tester l'import et l'instanciation dans Godot 4.3.
