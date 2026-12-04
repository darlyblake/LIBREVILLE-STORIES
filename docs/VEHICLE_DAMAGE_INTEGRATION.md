# Intégration des dégâts — tous les véhicules

La scène commune `game/scenes/vehicle.tscn` porte désormais le gestionnaire de dégâts, la zone de contact, les états visuels et le système de réparation. `VehicleFactory.create_drivable_vehicle()` instancie cette scène : les véhicules conduisibles qui passent par cette fabrique héritent donc du même système.

## Détection des portières

Le gestionnaire ne suppose plus quatre portes. Il parcourt le modèle réellement chargé et crée un composant pour chaque nœud séparé dont le nom contient `door` ou `porte`. Le nombre affiché dans le journal est le nombre de composants de porte distincts détectés dans le GLB.

Exemples de conventions à utiliser dans Blender :

- Berline 4 portes : `Door_FL`, `Door_FR`, `Door_RL`, `Door_RR`.
- Coupé 2 portes : `Door_FL`, `Door_FR`.
- Hatchback 3 portes : `Door_FL`, `Door_FR`, `Door_Hatch` (le hayon doit être traité séparément si son ouverture est verticale).
- Pickup double cabine : les quatre portes de cabine, sans compter le hayon de benne.
- Camion cabine 2 portes : `Door_FL`, `Door_FR`.

Chaque portière doit être une pièce de géométrie indépendante, avec son propre pivot de charnière préparé dans Blender. Un nom de porte sur un mesh de carrosserie monobloc ne suffit pas : le système ne peut pas découper proprement la géométrie d'un GLB automatiquement.

## Composants

Le registre commun conserve les composants mécaniques (moteur, transmission, direction, suspension, pneus, refroidissement), les zones de carrosserie, les feux, puis ajoute dynamiquement les portières et vitrages réellement nommés dans le modèle. Les collisions latérales sont attribuées à la portière la plus proche du point d'impact lorsqu'une porte séparée est détectée.

## Limites à valider dans Godot

- La zone de contact Area3D remonte les contacts et la vitesse relative ; elle doit être testée contre les couches physiques réellement utilisées par la carte.
- Les dégâts de portière/vitre détachent ou masquent les pièces lorsque leur état est détruit. La déformation progressive de tôle (bosses) exige des variantes de maillage préparées dans Blender ; elle n'est pas simulée par un changement artificiel d'échelle.
- L'effet des dégâts sur la puissance moteur, la direction, la tenue de route et la température doit encore être raccordé au calcul physique du contrôleur.
- Les modèles GLB actuels doivent être inspectés un par un : si leurs portières sont fusionnées à la carrosserie ou mal nommées, il faut les séparer/renommer dans Blender avant de pouvoir animer et endommager chaque porte individuellement.
- Aucune validation Godot 4.3 n'a été exécutée dans cet environnement. Lancer le projet et le test de collision dans Godot avant fusion vers `main`.
