# Audit technique — carte V01 de la Baie des Rois

Date de contrôle : 6 décembre 2026  
Branche examinée : `main`

## 1. Périmètre et précaution

La carte `baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb` est la référence V01. Elle doit rester intacte. Les versions suivantes devront être produites séparément, sans écraser ce fichier.

L'inspection binaire et visuelle complète du GLB n'a pas encore pu être réalisée depuis l'environnement de travail : la récupération encodée du fichier dépasse la limite de taille du connecteur GitHub. Aucun nombre de triangles, aucune liste de matériaux, aucune dimension réelle et aucune orientation interne ne sont donc déclarés ici.

## 2. Chargement observé dans le code

Fichier : `game/scripts/zone_world_root.gd`

- La scène V01 est chargée par un `preload` direct du GLB.
- L'instance est nommée `BaieDesRois_V01`.
- Le script calcule une boîte englobante à partir des `MeshInstance3D`, puis translate la racine pour centrer l'emprise X/Z sur `MAP_WORLD_ANCHOR = Vector3(-1790, 0, -570)`.
- Cette opération ne change pas l'échelle du modèle et ne réalise pas de recalage géographique précis : le centre de l'emprise est simplement aligné sur le repère historique du jeu.
- Les collisions sont fusionnées dans une géométrie trimesh unique. Les noms contenant notamment `tree`, `palm`, `foliage`, `grass`, `water` ou `ocean` sont exclus de la collision.
- Le monde est déclaré prêt après une frame physique.

## 3. Points à mesurer dans le GLB avant optimisation

| Contrôle | Pourquoi |
|---|---|
| Dimensions X/Y/Z et centre de l'emprise | Vérifier l'échelle réelle et le centrage |
| Orientation des axes et sens du front de mer | Éviter une rotation ou un alignement erroné |
| Nombre de nœuds, maillages et primitives | Estimer le coût de scène |
| Triangles par maillage et total | Mesurer le coût GPU et collision |
| Matériaux et textures réellement embarqués | Repérer les matériaux manquants, doublons et textures lourdes |
| UV et résolution des textures | Détecter les étirements et les ressources excessives |
| Maillages de végétation, eau et mobilier | Éviter qu'ils entrent dans les collisions |
| Géométrie du sol, routes et bâtiments | Vérifier les trous, intersections et surfaces superposées |

## 4. Risques visibles dans le code, à confirmer sur le modèle

1. **Collision potentiellement coûteuse :** le script fusionne tous les maillages triangulés non exclus par leur nom. Si le GLB contient beaucoup de détails décoratifs ou de géométrie intérieure, la collision globale peut devenir lourde.
2. **Filtrage dépendant des noms :** un arbre ou un élément d'eau mal nommé peut être inclus dans la collision. À l'inverse, un élément solide dont le nom contient un mot exclu pourrait être ignoré.
3. **Recalage non géographique :** l'alignement du centre de la boîte englobante sur le repère du jeu n'est pas une validation des coordonnées, de l'orientation ni de la position de chaque bâtiment.
4. **Coexistence des scripts :** `game/scripts/baie_des_rois.gd` contient une construction distincte de kiosques, eau et mobilier. Le script `zone_world_root.gd` examiné ne l'instancie pas directement. Il faut vérifier son point d'entrée réel avant d'activer ces éléments, pour éviter les doublons avec le contenu déjà présent dans V01.

## 5. Décision de production

- Ne pas modifier le GLB V01.
- Ne pas ajouter les prototypes FGIS ou COMILOG dans le monde tant que leur emplacement et les volumes déjà présents n'ont pas été vérifiés.
- Ne pas inventer de coordonnées GPS à partir du seul repère de centrage.
- Réaliser d'abord l'inventaire géométrique et matériel du GLB, puis une scène de test isolée.
- Créer une V02 séparée uniquement après cet audit : optimisation des maillages, matériaux partagés, textures adaptées et collisions simplifiées.
- N'intégrer la V02 au monde qu'après comparaison visuelle avec V01 et contrôle dans Godot.

## 6. État réel

**Fait :** lecture statique du chargeur V01 et de la logique de collision.  
**Non fait :** inspection des maillages internes du GLB, mesures, comptage des triangles, contrôle des textures, ouverture dans Blender 5.x ou Godot, test de performances et validation visuelle.

Le générateur FGIS/COMILOG reste un outil de prototype séparé. Son exécution et ses exports GLB ne sont pas considérés comme réalisés tant que les fichiers produits n'ont pas été vérifiés.
