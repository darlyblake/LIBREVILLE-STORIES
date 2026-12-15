# Végétation tropicale — pipeline Godot 4.3

## Mise en place

- Les surfaces d'herbe reconnues par nom de matériau/maillage reçoivent des touffes 3D de cinq lames courbes.
- Les touffes restent dans les MultiMesh sectorisés du générateur existant.
- Le shader conserve le vent et la réaction au passage du joueur et du véhicule.
- Les arbres existants du GLB dont le MeshInstance3D porte un nom explicite (tree, arbre, palm, coconut, mango, palmier) sont remplacés à leur emplacement par deux familles procédurales : palmier à palmes segmentées et feuillu tropical à couronne irrégulière.
- Les emplacements, rotations et échelles de base des arbres détectés proviennent du GLB. Le système ne place pas d'arbres au hasard sur les routes.
- Les maillages d'origine sont masqués uniquement après détection d'un arbre correspondant. Si aucun arbre n'est reconnu, le système ne supprime rien et émet un avertissement.

## Performance et limites connues

- Les arbres sont regroupés par famille dans deux MultiMesh, avec un plafond de 1 800 arbres.
- Les ombres sont activées sur les arbres; le mode GI est désactivé pour réduire le coût.
- L'herbe conserve son plafond global actuel de 3 200 touffes pour préserver les GPU modestes.
- Cette première intégration fournit une géométrie procédurale légère, pas encore des modèles botaniques scannés avec textures d'écorce et atlas de feuilles. Les vrais GLB tropicaux sous licence vérifiée pourront remplacer ces prototypes sans changer le système de placement.
- Le GLB doit nommer ses objets d'arbres explicitement pour permettre leur remplacement automatique.
